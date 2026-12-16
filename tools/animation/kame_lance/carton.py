"""Carton de titre 1920×640 (ou 1920×<hauteur>) pour les vidéos comparatives (Pillow)."""
import sys

from PIL import Image, ImageDraw

from planche import police

h = int(sys.argv[3]) if len(sys.argv) > 3 else 640
im = Image.new("RGB", (1920, h), (40, 38, 36))
d = ImageDraw.Draw(im)
d.text((80, h // 2 - 30), sys.argv[1], fill=(240, 230, 210), font=police(48))
im.save(sys.argv[2])
