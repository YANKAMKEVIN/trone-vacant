"""Assemble des rendus en planche légendée (PIL). Usage : planche.py sortie.png titre lignes...

Chaque ligne : « légende=img1,img2,img3 ».
"""
import sys

from PIL import Image, ImageDraw, ImageFont


def police(taille):
    for chemin in ("/System/Library/Fonts/Supplemental/Arial.ttf",
                   "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        try:
            return ImageFont.truetype(chemin, taille)
        except OSError:
            continue
    return ImageFont.load_default()


def assembler(sortie, titre, lignes, case=420, marge=36):
    cols = max(len(imgs) for _, imgs in lignes)
    larg = marge + cols * case + 160
    haut = 70 + len(lignes) * (case + 8)
    fond = Image.new("RGB", (larg, haut), (40, 38, 36))
    d = ImageDraw.Draw(fond)
    d.text((16, 18), titre, fill=(240, 230, 210), font=police(30))
    for i, (leg, imgs) in enumerate(lignes):
        y = 70 + i * (case + 8)
        d.text((12, y + case // 2 - 12), leg, fill=(240, 230, 210), font=police(22))
        for j, chemin in enumerate(imgs):
            im = Image.open(chemin).convert("RGB").resize((case, case))
            fond.paste(im, (160 + j * case, y))
    fond.save(sortie)


if __name__ == "__main__":
    lignes = []
    for arg in sys.argv[3:]:
        leg, imgs = arg.split("=", 1)
        lignes.append((leg, imgs.split(",")))
    assembler(sys.argv[1], sys.argv[2], lignes)
