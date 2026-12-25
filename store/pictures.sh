#!/bin/sh
# Remakes the listing pictures from the real screens, in every size the two
# stores ask for, without see-through pixels (both stores refuse those).
# Needs Flutter, and Python 3 with Pillow.
set -e
cd "$(dirname "$0")/.."
export ONLY=today,todaykid,tools,learn,care,records,journey,memories
shoot() { OUT="$PWD/store/screens/$1" SIZE=$2 SCALE=$3 flutter test --no-pub test/gallery.dart >/dev/null; }
# One after another: they share a build folder.
shoot iphone-6.9 430x932 3
shoot android-phone 360x640 3
shoot ipad-13 1032x1376 2
python3 - <<'PY'
import glob
from PIL import Image
for f in glob.glob('store/screens/*/*.png'):
    im = Image.open(f).convert('RGB'); im.save(f, optimize=True); print(f, *im.size)
PY
