"""Vérifie le comparatif de combat 2D ; --images exige les PNG et un film sans audio."""
from __future__ import annotations

import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
FOLDER = ROOT / "build/captures/reference_2d"
CASES = {"avant", "apres", "riposte", "parade", "rapide", "nuit", "groupe"}


def check_catalog(rows: list[dict]) -> None:
    expected = {(m, s, p) for m in ("jour", "nuit") for s in ("gauche", "droite")
                for p in ("garde", "elan", "frappe", "parade", "touche", "victoire")}
    assert len(rows) == 24 and {(r["moment"], r["cote"], r["pose"]) for r in rows} == expected
    for row in rows:
        x, y, w, h = row["rect"]
        sw, sh = row["ecran"]
        assert w > 0 and h > 0 and x >= 8 and y >= 8 and x + w <= sw - 8 and y + h <= sh - 8, row


def main() -> None:
    images = "--images" in sys.argv
    rows = json.loads((FOLDER / "reference.json").read_text())
    assert len(rows) == len(CASES) and {r["cas"] for r in rows} == CASES
    for row in rows:
        assert row["ok"] and row["contacts"], row["cas"]
        assert row["rendu"] == images
        menu = row.get("menu", {})
        if row["cas"] in {"avant", "apres", "rapide", "groupe"}:
            assert menu and menu["ancrage"] == 1.0, row["cas"]
            assert menu["x"] >= menu["ecran"] * 0.7 and menu["droite"] <= menu["ecran"]
            assert all(b["x"] >= 0 and b["droite"] <= menu["x"] for b in menu["corps"]), menu
        if row["cas"] != "avant":
            assert all(c["derive_m"] < 0.01 for c in row["contacts"]), row["cas"]
            assert abs(row["contacts"][0]["t"] - row["annonce"]) < 0.1, row["cas"]
        if images:
            for phase in ("garde", "impact", "retour"):
                assert (FOLDER / f"{row['cas']}_{phase}.png").is_file()
    if images:
        check_catalog(json.loads((FOLDER / "poses.json").read_text()))
        for moment in ("jour", "nuit"):
            for side in ("gauche", "droite"):
                for pose in ("garde", "elan", "frappe", "parade", "touche", "victoire"):
                    assert (FOLDER / f"poses_{moment}_{side}_{pose}.png").is_file()
        for name in ("menu_manette.png", "menu_anglais.png"):
            assert (FOLDER / name).is_file(), name
        probe = json.loads(subprocess.check_output([
            "ffprobe", "-v", "error", "-show_streams", "-of", "json",
            str(FOLDER / "comparatif.mp4"),
        ]))
        assert [s["codec_type"] for s in probe["streams"]] == ["video"]
    print("Combat 2D de référence : 7 cas réussis ; images :", images)


if __name__ == "__main__":
    main()
