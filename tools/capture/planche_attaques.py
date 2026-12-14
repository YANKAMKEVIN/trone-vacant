#!/usr/bin/env python3
"""Planches des attaques de Kamé et d'Alma, à partir des captures de capture_attaques.gd.

Chaque attaque : le coup en grand (image 2), l'élan et la suite en petit (images 1 et 3), son
nom, sa famille et sa description (data/battle/techniques.json). Trois planches : Kamé (par
arme), Alma (bâton et voies), attaques liées des jumeaux.
Usage : python3 tools/capture/planche_attaques.py [dossier]   (défaut build/captures/attaques)
Sortie : <dossier>/planche_kame.png, planche_alma.png, planche_liees.png.
"""
import json
import sys
import textwrap
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
FONTS = ROOT / "assets" / "fonts"
COLS = 4
MAIN = (640, 360)
SMALL = (316, 178)
PAD = 24
TEXT_H = 112
NUIT = (18, 23, 46)
PIERRE = (46, 21, 18)
OR = (226, 194, 122)
IVOIRE = (244, 238, 221)
IVOIRE_DOUX = (185, 179, 163)
LAITON = (201, 164, 92)
FAMILLES = {"frapper": "Frappe", "technique": "Technique", "voie": "Voie", "liee": "Attaque liée"}
ARMES = {"lance": "lance", "sabre": "sabre", "masse": "masse", "baton": "bâton"}
ELEMENTS = {"foudre": "foudre", "feu": "feu", "eau": "eau", "vent": "vent", "terre": "terre",
    "soin": "soin", "vision": "vision", "rempart": "rempart", "voile": "voile", "lien": "lien",
    "appel": "appel", "souffle_du_roi": "souffle du roi"}


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / name), size)


def subtitle(move: dict, tech: dict) -> str:
    parts = [FAMILLES.get(move["categorie"], move["categorie"])]
    if move.get("arme"):
        parts.append(ARMES.get(move["arme"], move["arme"]))
    element = move.get("element") or tech.get("element", "")
    if element and element not in parts:
        parts.append(ELEMENTS.get(element, element))
    if move["categorie"] == "liee":
        parts.append("Kamé + Alma")
    else:
        parts.append("Kamé" if move["lanceur"] == "kame" else "Alma")
    return " · ".join(parts)


def title_of(move: dict) -> str:
    if move["categorie"] == "frapper" and move.get("arme"):
        return "Frapper (%s)" % ARMES.get(move["arme"], move["arme"])
    return move["nom"]


def tile(folder: Path, move: dict, tech: dict) -> Image.Image:
    w = MAIN[0]
    h = MAIN[1] + 8 + SMALL[1] + TEXT_H
    img = Image.new("RGB", (w, h), PIERRE)
    shots = [folder / ("%s_%d.png" % (move["id"], n)) for n in (1, 2, 3)]
    if shots[1].exists():
        img.paste(Image.open(shots[1]).convert("RGB").resize(MAIN, Image.LANCZOS), (0, 0))
    for i, n in enumerate((0, 2)):
        if shots[n].exists():
            img.paste(Image.open(shots[n]).convert("RGB").resize(SMALL, Image.LANCZOS),
                (i * (w - SMALL[0]), MAIN[1] + 8))
    d = ImageDraw.Draw(img)
    for i, label in enumerate(("élan", "suite")):
        x = i * (w - SMALL[0]) + 8
        d.text((x, MAIN[1] + 12), label, font=font("BarlowSemiCondensed-Medium.ttf", 20), fill=IVOIRE)
    d.text((10, 8), "coup", font=font("BarlowSemiCondensed-Medium.ttf", 20), fill=IVOIRE)
    y = MAIN[1] + 8 + SMALL[1] + 8
    d.text((8, y), title_of(move), font=font("Marcellus-Regular.ttf", 34), fill=OR)
    d.text((8, y + 42), subtitle(move, tech), font=font("BarlowSemiCondensed-Bold.ttf", 22), fill=LAITON)
    small = font("BarlowSemiCondensed-Medium.ttf", 21)
    desc = tech.get("description", "")
    width = 200
    while width > 20 and d.textlength(textwrap.shorten(desc, width, placeholder="…"), font=small) > w - 16:
        width -= 4
    d.text((8, y + 70), textwrap.shorten(desc, width, placeholder="…"), font=small, fill=IVOIRE_DOUX)
    return img


def sheet(folder: Path, title: str, moves: list, techs: dict, out: Path) -> None:
    tiles = [tile(folder, m, techs.get(m["id"], {})) for m in moves]
    tw, th = tiles[0].size
    rows = (len(tiles) + COLS - 1) // COLS
    head = 110
    cols = min(COLS, len(tiles))
    img = Image.new("RGB", (PAD + cols * (tw + PAD), head + rows * (th + PAD) + PAD), NUIT)
    d = ImageDraw.Draw(img)
    d.text((PAD, 24), title, font=font("Marcellus-Regular.ttf", 56), fill=OR)
    d.text((PAD + 4, 86 - 4), "Le Trône vacant · captures natives · %d attaques · vitesse ×%s"
        % (len(moves), moves[0].get("vitesse", "non renseignée")), font=font("BarlowSemiCondensed-Medium.ttf", 24), fill=IVOIRE_DOUX)
    for i, t in enumerate(tiles):
        img.paste(t, (PAD + (i % COLS) * (tw + PAD), head + (i // COLS) * (th + PAD)))
    img.save(out)
    print("Planche :", out)


def main() -> None:
    folder = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "build" / "captures" / "attaques"
    moves = json.loads((folder / "attaques.json").read_text(encoding="utf-8"))
    techs = json.loads((ROOT / "data" / "battle" / "techniques.json").read_text(encoding="utf-8"))
    groups = {
        "kame": ("Kamé : frappes et techniques", [m for m in moves if m["categorie"] != "liee" and m["lanceur"] == "kame"]),
        "alma": ("Alma : bâton et voies", [m for m in moves if m["categorie"] != "liee" and m["lanceur"] != "kame"]),
        "liees": ("Kamé et Alma : attaques liées", [m for m in moves if m["categorie"] == "liee"]),
    }
    for key, (title, group) in groups.items():
        if group:
            sheet(folder, title, group, techs, folder / ("planche_%s.png" % key))


if __name__ == "__main__":
    main()
