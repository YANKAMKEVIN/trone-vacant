#!/usr/bin/env python3
"""Monte les planches de marche des personnages des chapitres 8 et 9 depuis brut/persos89/<id>.png
(5 colonnes × 3 rangées, fond blanc) : recette, montage, nettoyage, webp ≤ 395 Ko, entrée de figures.json."""
import json, os, subprocess, sys
from PIL import Image
H = {"akwa":1.2,"ekwalla":1.9,"etonde":1.6,"kassoum":1.7,"ma_ekobo":1.55,"pa_eboa":1.55,"sahko":1.5,"sika":1.62,"yande":1.65,"zoa":1.85,
     "abena":1.5,"nafi":1.5,"ancien":1.55,"coumba":1.65,"enfant_ekok":1.1,"gardien_racines":1.8,"guerisseuse":1.6,"jeune_rebelle":1.7,
     "mere_akwa":1.6,"mere_ekok":1.6,"ndeye":1.65,"ndjock":1.7,"pecheur":1.7,"piroguier":1.75,"villageois":1.7}
ids = sys.argv[1:] or list(H)
fg = json.load(open("data/deux_d/figures.json"))["figures"]
for p in ids:
    if p in fg and os.path.exists(f"assets/deux_d/figures/{p}.webp") and "--tout" not in ids and False: continue
    rec = {"source": f"brut/persos89/{p}.png", "colonnes": 5, "rangees": 3, "bas": [[0, i] for i in range(5)],
           "gauche": [[1, i] for i in range(5)], "droite": "miroir", "haut": [[2, i] for i in range(5)]}
    json.dump(rec, open(f"tools/assets/planches_2d/{p}.json", "w"), indent=1)
    f = f"assets/deux_d/figures/{p}.webp"
    subprocess.run(["python3", "tools/assets/monter_planche.py", f"tools/assets/planches_2d/{p}.json", f], check=True, capture_output=True)
    subprocess.run(["python3", "tools/assets/nettoyer_planche.py", f, "--trous"], check=True, capture_output=True)
    im = Image.open(f).convert("RGBA")
    for q in range(90, 40, -5):
        im.save(f, quality=q, method=6)
        if os.path.getsize(f) <= 395 * 1024: break
    print(p, os.path.getsize(f) // 1024, "Ko", flush=True)
