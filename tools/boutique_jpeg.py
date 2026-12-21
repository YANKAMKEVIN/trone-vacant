#!/usr/bin/env python3
"""PNG de build/captures/boutique/<lang>/ -> JPEG (qualité ~88, < 400 Ko) dans docs/boutique/captures/<lang>/."""
import sys
from pathlib import Path
from PIL import Image

src = Path("build/captures/boutique")
dst = Path("docs/boutique/captures")
for png in sorted(src.glob("*/*.png")):
    out = dst / png.parent.name / (png.stem + ".jpg")
    out.parent.mkdir(parents=True, exist_ok=True)
    img = Image.open(png).convert("RGB")
    if img.size != (1920, 1080):
        img = img.resize((1920, 1080), Image.LANCZOS)
    for q in (88, 84, 80, 76, 72):
        img.save(out, "JPEG", quality=q, optimize=True, progressive=True)
        if out.stat().st_size < 400_000:
            break
    print(out, out.stat().st_size // 1024, "Ko", f"q{q}")
