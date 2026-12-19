#!/usr/bin/env python3
"""Planches de contact : 4 captures (2x2) par image. Usage : planche.py <dossier> [sortie]"""
import sys, glob, os
from PIL import Image, ImageDraw
d = sys.argv[1]
out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(d, "planches")
os.makedirs(out, exist_ok=True)
files = sorted(glob.glob(os.path.join(d, "*.png")))
W, H = 800, 369
for k in range(0, len(files), 4):
    sheet = Image.new("RGB", (W * 2, H * 2), "black")
    for i, f in enumerate(files[k:k + 4]):
        im = Image.open(f).convert("RGB").resize((W, H))
        ImageDraw.Draw(im).text((6, 4), os.path.basename(f), fill=(255, 255, 0))
        sheet.paste(im, ((i % 2) * W, (i // 2) * H))
    sheet.save(os.path.join(out, "p%02d.png" % (k // 4)))
print(len(files), "captures")
