#!/usr/bin/env python3
"""Recompresse des webp sous 395 Ko (budget : une image ≤ 400 Ko). Usage : recompresse.py fichier.webp ..."""
import os, sys
from PIL import Image
for f in sys.argv[1:]:
    im = Image.open(f).convert("RGB")
    for q in range(80, 30, -4):
        im.save(f, quality=q, method=6)
        if os.path.getsize(f) <= 395 * 1024: break
    print(f, os.path.getsize(f) // 1024, "Ko q", q)
