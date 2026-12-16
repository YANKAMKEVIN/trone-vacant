"""Neuf images natives du niveau haut ; une sortie zéro ne suffit pas."""
import json
from pathlib import Path
from check_lance_originale import check_image

FOLDER = Path(__file__).resolve().parents[2] / "build/captures/dialogue_frames"
rows = json.loads((FOLDER / "manifest.json").read_text())
expected = {f"{who}_{kind}.png" for who in ("sekou", "tidiane", "tidiane_adulte")
            for kind in ("rapproche", "gros_plan", "epaule")}
assert len(rows) == 9 and {r["image"] for r in rows} == expected
for row in rows:
    assert row["graphismes"] == "haut" and row["audio"] == "Dummy"
    assert row["plan"] in ("rapproche", "gros_plan")
    check_image(FOLDER / row["image"])
print("Neuf cadrages 3D exploitables ; revue visuelle encore requise")
