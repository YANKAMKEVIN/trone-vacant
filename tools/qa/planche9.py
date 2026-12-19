#!/usr/bin/env python3
"""Planches de contact 3x3 (une par neuf lieux). Usage : planche9.py <dossier>"""
import sys, glob, os
from PIL import Image, ImageDraw
d = sys.argv[1]
out = os.path.join(d, "planches9")
os.makedirs(out, exist_ok=True)
files = sorted(glob.glob(os.path.join(d, "*.png")))
W, H = 560, 258
for k in range(0, len(files), 9):
    sheet = Image.new("RGB", (W * 3, H * 3), "black")
    for i, f in enumerate(files[k:k + 9]):
        im = Image.open(f).convert("RGB").resize((W, H))
        ImageDraw.Draw(im).text((6, 4), os.path.basename(f)[:-4], fill=(255, 255, 0))
        sheet.paste(im, ((i % 3) * W, (i // 3) * H))
    sheet.save(os.path.join(out, "l%02d.png" % (k // 9)))
print(len(files))
