"""Makes the small copy of every lesson and dish photo, for lists.

Run after adding a photo:  python3 tool/thumbs.py
Needs Pillow. Only photos without an up-to-date small copy are touched.
"""
from pathlib import Path
from PIL import Image, ImageOps

root = Path(__file__).resolve().parent.parent / "assets"
out = root / "thumbs"
out.mkdir(exist_ok=True)
made = 0
for photo in sorted((root / "photos").glob("*.jpg")):
    small = out / f"{photo.stem}.webp"
    if small.exists() and small.stat().st_mtime >= photo.stat().st_mtime:
        continue
    im = Image.open(photo).convert("RGB")
    im.thumbnail((360, 360), Image.LANCZOS)
    im.save(small, quality=66, method=6)
    made += 1
print(made, "made,", sum(p.stat().st_size for p in out.iterdir()) // 1024, "KB in all")
