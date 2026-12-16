"""Carton de titre 1920×640 pour la vidéo comparative (Pillow)."""
import sys

from PIL import Image, ImageDraw

from planche import police

im = Image.new("RGB", (1920, 640), (40, 38, 36))
d = ImageDraw.Draw(im)
d.text((80, 290), sys.argv[1], fill=(240, 230, 210), font=police(48))
im.save(sys.argv[2])
