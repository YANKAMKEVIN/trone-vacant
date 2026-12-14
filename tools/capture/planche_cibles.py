#!/usr/bin/env python3
"""Planche « image cible contre rendu actuel » et galerie des lieux.

Pour chaque lieu de docs/design/reference/correspondance.json, met côte à côte l'image cible et
la capture du jeu (build/captures/lieu_<id>.png, produite par tools/capture/capture_lieux.gd),
avec l'écart de luminosité moyenne et de saturation moyenne (un rendu qui s'éloigne de sa cible
se voit d'abord là). Résultat : build/planche_cibles/<id>.png et index.html (la galerie).
Un lieu sans capture ou sans image cible est signalé, jamais ignoré en silence.

Usage : python3 tools/capture/planche_cibles.py [--strict]
  --strict : code de sortie 1 si une capture manque.
"""
import html
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageStat

ROOT = Path(__file__).resolve().parents[2]
REFS = ROOT / "docs" / "design" / "reference"
CAPTURES = ROOT / "build" / "captures"
OUT = ROOT / "build" / "planche_cibles"
CELL_H = 540


def fit(image: Image.Image) -> Image.Image:
    ratio = CELL_H / image.height
    return image.convert("RGB").resize((round(image.width * ratio), CELL_H), Image.LANCZOS)


def stats(image: Image.Image) -> tuple[float, float]:
    """Luminosité moyenne et saturation moyenne, de 0 à 1."""
    small = image.convert("RGB").resize((96, 54))
    luma = ImageStat.Stat(small.convert("L")).mean[0] / 255.0
    sat = ImageStat.Stat(small.convert("HSV")).mean[1] / 255.0
    return luma, sat


def compare(place: str, entry: str | dict) -> dict:
    spec = entry if isinstance(entry, dict) else {"cible": entry}
    target_file = spec["cible"]
    # Un chemin « assets/... » part de la racine du dépôt (fond peint 2D) ; sinon, de docs/design/reference.
    target_path = ROOT / target_file if target_file.startswith("assets/") else REFS / target_file
    capture_path = CAPTURES / f"{spec.get('capture', 'lieu_' + place)}.png"
    row = {"lieu": place, "cible": target_file, "capture": capture_path.exists(),
           "cible_ok": target_path.exists()}
    if not (capture_path.exists() and target_path.exists()):
        return row
    target = fit(Image.open(target_path))
    capture = fit(Image.open(capture_path))
    sheet = Image.new("RGB", (target.width + capture.width + 12, CELL_H + 28), (24, 22, 20))
    sheet.paste(target, (0, 28))
    sheet.paste(capture, (target.width + 12, 28))
    draw = ImageDraw.Draw(sheet)
    draw.text((8, 8), f"{place} : image cible", fill=(230, 220, 200))
    draw.text((target.width + 20, 8), "rendu actuel", fill=(230, 220, 200))
    OUT.mkdir(parents=True, exist_ok=True)
    sheet.save(OUT / f"{place}.png")
    (t_luma, t_sat), (c_luma, c_sat) = stats(target), stats(capture)
    row.update({"ecart_luminosite": round(c_luma - t_luma, 3),
                "ecart_saturation": round(c_sat - t_sat, 3), "planche": f"{place}.png"})
    return row


def gallery(rows: list[dict]) -> str:
    cards = []
    for row in rows:
        if "planche" in row:
            cards.append(
                f"<figure><img src='{html.escape(row['planche'])}' loading='lazy'>"
                f"<figcaption>{html.escape(row['lieu'])} · luminosité {row['ecart_luminosite']:+.2f}"
                f" · saturation {row['ecart_saturation']:+.2f}</figcaption></figure>")
        else:
            why = "capture manquante" if row["cible_ok"] else "image cible introuvable"
            cards.append(f"<figure class='manque'><figcaption>{html.escape(row['lieu'])} : {why}"
                         "</figcaption></figure>")
    return ("<!doctype html><meta charset='utf-8'><title>Image cible contre rendu</title>"
            "<style>body{background:#181614;color:#e6dcc8;font:14px sans-serif;margin:16px}"
            "figure{margin:0 0 20px}img{max-width:100%}.manque{color:#c98}</style>"
            "<h1>Image cible contre rendu actuel</h1>" + "".join(cards))


def main() -> int:
    spec = json.loads((REFS / "correspondance.json").read_text(encoding="utf-8"))
    rows = [compare(place, file) for place, file in spec["lieux"].items()]
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "index.html").write_text(gallery(rows), encoding="utf-8")
    (OUT / "ecarts.json").write_text(json.dumps(rows, indent=2, ensure_ascii=False), encoding="utf-8")
    missing = [r["lieu"] for r in rows if "planche" not in r]
    for row in rows:
        print(row["lieu"], row.get("ecart_luminosite", "-"), row.get("ecart_saturation", "-"))
    if missing:
        print("Sans planche :", ", ".join(missing))
    return 1 if missing and "--strict" in sys.argv else 0


if __name__ == "__main__":
    sys.exit(main())
