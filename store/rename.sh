#!/bin/sh
# Gives the app its final name and ID, everywhere at once:
#
#   sh store/rename.sh "New Name" com.yourcompany.newname
#
# Do this before connecting Firebase and before the first upload to Play. The
# ID can never change after that. Needs Flutter, and Python 3 with Pillow.
#
# It changes the name in the app, the website, the policies, the store listing
# and its pictures. It leaves alone what nobody sees, such as folder names and
# the web address. Nothing is committed, so `git checkout .` undoes it.
set -e
cd "$(dirname "$0")/.."
stop() { echo "$1 Nothing was changed."; exit 1; }
[ $# = 2 ] || stop 'Use it like this: sh store/rename.sh "New Name" com.yourcompany.newname.'
[ -z "$(git status --porcelain)" ] || stop "There are changes that are not committed. Commit them first."
[ ! -e server/project.json ] || stop "Firebase is already connected under the old ID."
python3 -c "import PIL" 2>/dev/null || stop "Pillow is missing. Run: pip3 install pillow."

NAME="$1" ID="$2" python3 - <<'PY'
import os, re, subprocess, sys
from PIL import Image, ImageDraw, ImageFont
was, was_id = 'Bridgr', 'com.bridgr.bridgr'
name, new_id = os.environ['NAME'], os.environ['ID']
def stop(why): sys.exit(why + ' Nothing was changed.')
if not re.fullmatch(r'[A-Z][A-Za-z0-9]*( [A-Za-z0-9]+)*', name) or len(name) > 14:
    stop('The name can have up to 14 English letters, numbers and spaces, and starts with a capital.')
if not re.fullmatch(r'[a-z][a-z0-9]*(\.[a-z][a-z0-9]*){2,}', new_id):
    stop('The ID needs three parts in small letters, like com.yourcompany.newname.')
gradle = 'android/app/build.gradle.kts'
if f'applicationId = "{was_id}"' not in open(gradle).read():
    stop('The app was renamed before. Go back to the version called Bridgr first.')

n = 0
for f in subprocess.check_output(['git', 'ls-files', '-z'], text=True).split('\0'):
    if not f or f == 'store/rename.sh' or not os.path.isfile(f): continue
    try: old = open(f, encoding='utf-8', newline='').read()
    except UnicodeDecodeError: continue
    # The inner package name stays: nobody sees it, and it may not hold
    # words like "in", which an ID may.
    new = '\n'.join(
        line if line.startswith(f'package {was_id}') or f'namespace = "{was_id}"' in line
        else re.sub(rf'\b{was}\b', name, line.replace(was_id, new_id))
        for line in old.split('\n'))
    if new != old:
        open(f, 'w', encoding='utf-8', newline='').write(new); n += 1

art = 'store/feature-1024x500.png'
im = Image.open(art).convert('RGB'); d = ImageDraw.Draw(im)
d.rectangle((490, 150, 1023, 286), fill=im.getpixel((5, 5)))
size = 112
def font(s): return ImageFont.truetype('assets/fonts/AnekLatin-700.ttf', s)
while d.textlength(name, font=font(size)) > 480: size -= 2
d.text((502, 262), name, font=font(size), fill='white', anchor='ls')
im.save(art, optimize=True)
print(f'Changed {n} files.')
PY

dart format lib test >/dev/null
flutter analyze --no-pub
echo "Remaking the store pictures. This takes a minute."
sh store/pictures.sh >/dev/null
echo
echo "The app is now called $1, with the ID $2."
echo "Look at store/feature-1024x500.png and store/screens, then run:"
echo "  flutter test"
echo "  git add -A && git commit -m \"Rename the app\" && git push"
