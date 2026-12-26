#!/usr/bin/env python3
"""Rameau de pin peint par calcul (aucune image tierce, aucun crédit) : une tige et des aiguilles en
éventail, sur fond transparent, pour les nappes de feuillage de `game/world/pine_mesh.gd`.
Tige en bas au centre de l'image, aiguilles vers le haut. Même graine, même image.

Usage : python3 tools/assets/aiguilles_pin.py   → assets/decor/monts/textures/aiguilles_pin.png
"""
import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets/decor/monts/textures/aiguilles_pin.png")
SIZE = 512
OVER = 4  # suréchantillonnage : bords doux
DARK, MID, TIP = (34, 58, 40), (74, 104, 58), (150, 164, 92)


def mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def main():
    rng = random.Random(41)
    n = SIZE * OVER
    img = Image.new("RGBA", (n, n), MID + (0,))
    draw = ImageDraw.Draw(img)
    foot, head = (0.5 * n, 0.99 * n), (0.5 * n, 0.5 * n)
    draw.line([foot, head], fill=(84, 60, 44, 255), width=round(0.016 * n))
    needles = []
    for i in range(230):
        along = rng.random() ** 0.8
        # Les aiguilles du bout partent droit, celles du bas s'écartent.
        spread = 86 - 38 * along
        needles.append((along, math.radians(rng.uniform(-spread, spread)), rng.uniform(0.3, 0.46), rng.random()))
    needles.sort(key=lambda k: k[3])  # sombres derrière, claires devant
    for along, angle, length, light in needles:
        x = foot[0] + (head[0] - foot[0]) * along
        y = foot[1] - 0.03 * n + (head[1] - foot[1]) * along * 0.94
        bend = rng.uniform(-0.25, 0.25)
        steps, points = 7, [(x, y)]
        for k in range(steps):
            a = angle + bend * k / steps
            points.append((points[-1][0] + math.sin(a) * length * n / steps,
                           points[-1][1] - math.cos(a) * length * n / steps))
        for k in range(steps):
            t = (k + 1) / steps
            tone = mix(mix(DARK, MID, light), mix(MID, TIP, light), t)
            width = round(n * 0.0088 * (1.0 - 0.6 * t))
            draw.line([points[k], points[k + 1]], fill=tone + (255,), width=max(width, 3))
    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    # Couleur prolongée sous le transparent : pas de liseré clair au bord des aiguilles.
    solid = Image.new("RGB", (SIZE, SIZE), mix(DARK, MID, 0.6))
    solid.paste(img.convert("RGB"), mask=img.getchannel("A"))
    blurred = solid.filter(ImageFilter.GaussianBlur(5))
    colour = Image.composite(img.convert("RGB"), blurred, img.getchannel("A").point(lambda a: 255 if a > 100 else 0))
    colour.putalpha(img.getchannel("A"))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    colour.save(OUT, optimize=True)
    print(OUT, os.path.getsize(OUT) // 1024, "Ko")


if __name__ == "__main__":
    main()
