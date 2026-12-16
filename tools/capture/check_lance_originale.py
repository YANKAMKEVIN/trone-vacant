"""Trois clips originaux sur Kamé enfant, contacts cohérents et MP4 sans audio."""
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
FOLDER = ROOT / "build/captures/lance_originaux"
rows = json.loads((FOLDER / "mouvements.json").read_text())
assert {r["technique"] for r in rows} == {"frapper_lance", "percee", "balayage"}
assert len(rows) == 3
assert len({r["clip_original"] for r in rows}) == 3
for r in rows:
    assert r["figure"] == "kame" and r["rendu"]
    assert r["clip_original"].startswith("combat_originaux/")
    assert r["contacts_s"] and abs(r["contacts_s"][0] - r["impact_s"]) < 0.1
    for n in range(3):
        assert (FOLDER / f"{r['technique']}_{n}.png").is_file()
probe = json.loads(subprocess.check_output([
    "ffprobe", "-v", "error", "-show_streams", "-of", "json", str(FOLDER / "comparatif.mp4")]))
assert [s["codec_type"] for s in probe["streams"]] == ["video"]
print("Lance Blender : trois gestes natifs, contacts validés et film muet")
