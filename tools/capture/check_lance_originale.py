"""Trois clips originaux sur Kamé enfant, contacts cohérents et MP4 sans audio."""
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
FOLDER = ROOT / "build/captures/lance_originaux"
def visible_frame(pixels: bytes) -> bool:
    """Rejette une image noire ponctuée de poussières ; ne juge pas la qualité artistique."""
    return bool(pixels) and sum(value > 16 for value in pixels) / len(pixels) > 0.02


def check_image(path: Path) -> None:
    assert path.is_file(), path
    pixels = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", str(path), "-vf", "scale=64:32",
        "-frames:v", "1", "-f", "rawvideo", "-pix_fmt", "gray", "-",
    ])
    assert visible_frame(pixels), f"Capture presque noire, non exploitable : {path}"


def main() -> None:
    rows = json.loads((FOLDER / "mouvements.json").read_text())
    assert {r["technique"] for r in rows} == {"frapper_lance", "percee", "balayage"}
    assert len(rows) == 3
    assert len({r["clip_original"] for r in rows}) == 3
    assert all(r["meme_corps"] for r in rows)
    assert len({r["corps_id"] for r in rows}) == 1, "Les techniques doivent s'enchaîner sur le même Kamé"
    for r in rows:
        assert r["figure"] == "kame" and r["rendu"]
        assert r["clip_original"].startswith("combat_originaux/")
        check_image(FOLDER / f"{r['technique']}_raccord.png")
        assert r["contacts_s"] and abs(r["contacts_s"][0] - r["impact_s"]) < 0.1
        for n in range(3):
            check_image(FOLDER / f"{r['technique']}_{n}.png")
        phases = ["avance_1", "avance_2", "retrait_1", "retrait_2"]
        assert [f["phase"] for f in r["trajet"]] == phases, r
        for phase in phases:
            check_image(FOLDER / f"{r['technique']}_{phase}.png")
    probe = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", str(FOLDER / "comparatif.mp4")]))
    assert [s["codec_type"] for s in probe["streams"]] == ["video"]
    print("Lance Blender : trois gestes, avance/retrait visibles, contacts validés et film muet")


if __name__ == "__main__":
    main()
