#!/usr/bin/env python3
"""Un habitant de plus en une commande, sans génération : tenue, modèle et charte des peaux, d'après un corps déjà animé.

    python3 tools/assets/nouvelle_tenue.py <id> <corps> <taille m> <cible de peau> <étoffe=couleur>… [--garder-tete]

Écrit tenues.json, modeles.json, peau.json, la texture (`tenue.py`) et son réglage d'import. Rejouer la commande remplace l'habitant."""
import glob
import json
import os
import re
import subprocess
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
DATA = os.path.join(ROOT, "data/personnages")
CLOTH = os.path.join(ROOT, "assets/personnages/variantes")


def insert(path, name, value, anchor):
    """Une ligne par entrée, posée devant [param anchor] : le reste du fichier ne bouge pas."""
    text = open(path, encoding="utf-8").read()
    text = re.sub(rf'^ *"{name}": \{{.*\}},\n', "", text, flags=re.M)
    at = re.search(rf'^( *)"{anchor}": ', text, re.M)
    text = text[:at.start()] + f'{at.group(1)}"{name}": {json.dumps(value, ensure_ascii=False)},\n' + text[at.start():]
    json.loads(text)
    open(path, "w", encoding="utf-8").write(text)


def main():
    keep = "--garder-tete" in sys.argv
    name, body, tall, target, *cloths = [a for a in sys.argv[1:] if not a.startswith("--")]
    tones = json.load(open(f"{DATA}/peau.json", encoding="utf-8"))["teintes"]
    if target not in tones:
        raise SystemExit(f"teinte de peau inconnue : {target} ({', '.join(tones)})")
    insert(f"{DATA}/tenues.json", name, {"corps": body, **({"tete": "garder"} if keep else {}), "etoffes": dict(c.split("=") for c in cloths)}, "pileuse")
    models = json.load(open(f"{DATA}/modeles.json", encoding="utf-8"))
    insert(f"{DATA}/modeles.json", name, {**models[body], "taille": float(tall), "corps": body, "tenue": f"res://assets/personnages/variantes/{name}.jpg"}, "deserteur_a")

    def find(node):
        if isinstance(node, dict):
            if "jeune_kelenga" in node:
                return node
            for value in node.values():
                got = find(value)
                if got:
                    return got
        return None
    insert(f"{DATA}/peau.json", name, {**find(json.load(open(f"{DATA}/peau.json", encoding="utf-8")))[body], "cible": target}, "jeune_kelenga")
    subprocess.run([sys.executable, os.path.join(ROOT, "tools/assets/tenue.py"), name], check=True)
    # Compressée pour la carte graphique dès le premier import (tools/check_budget.py).
    params = next(t[t.index("[params]"):] for t in (open(p).read() for p in sorted(glob.glob(f"{CLOTH}/*.jpg.import"))) if "compress/mode=2" in t)
    path = f"{CLOTH}/{name}.jpg.import"
    if not os.path.exists(path):
        open(path, "w").write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\n' + f'source_file="res://assets/personnages/variantes/{name}.jpg"\n\n' + params)


if __name__ == "__main__":
    main()
