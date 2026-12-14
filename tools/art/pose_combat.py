"""Pose un fond de combat peint : python3 tools/art/pose_combat.py <lieu> <image brute> <ambiance.json>
Recadre au format 2048 x 869, écrit assets/deux_d/combat/<lieu>.webp, ajoute `fond_combat` à la carte
et l'ambiance <lieu>_combat.json (fichier JSON donné en 3e argument)."""
import json, os, sys
from PIL import Image

RACINE = os.path.join(os.path.dirname(__file__), "..", "..")


def main():
    lieu, brut, amb = sys.argv[1:4]
    im = Image.open(brut).convert("RGB")
    w, h = im.size
    nh = int(w / (2048 / 869))
    y0 = max(0, (h - nh) // 2)
    im = im.crop((0, y0, w, y0 + min(nh, h))).resize((2048, 869), Image.LANCZOS)
    dest = os.path.join(RACINE, "assets/deux_d/combat", lieu + ".webp")
    im.save(dest, quality=82)
    carte_p = os.path.join(RACINE, "data/deux_d/lieux", lieu + ".json")
    carte = json.load(open(carte_p, encoding="utf-8"))
    carte["fond_combat"] = {"image": "res://assets/deux_d/combat/%s.webp" % lieu, "camera": [0.0, 0.8, 10.0],
                            "regard": [0.0, 1.2, 0.0], "champ": 25.0, "decalage": 0.5}
    json.dump(carte, open(carte_p, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    ambiance = json.load(open(amb, encoding="utf-8"))
    json.dump(ambiance, open(os.path.join(RACINE, "data/deux_d/ambiances", lieu + "_combat.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    print(lieu, os.path.getsize(dest) // 1024, "Ko")


main()
