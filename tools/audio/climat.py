#!/usr/bin/env python3
"""Ambiances du climat tirées des prises Higgsfield (`art/audio/higgsfield/climat/*.mp3`,
Mirelo SFX) : boucles sans couture (la fin fondue à puissance constante dans le début) et sons
ponctuels coupés net, au volume cible, en OGG (`data/climat/sons.json` dit lesquels).

Usage : tools/audio/climat.py [dossier de sortie, défaut assets/audio/ambiance]
"""
from __future__ import annotations

import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importer import RATE, normalize, read_wav, trim_tail, write_ogg  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art", "audio", "higgsfield", "climat")
LOOP_LUFS = -24.0  # [D] le volume de chaque couche se règle ensuite dans sons.json
SHOT_LUFS = -24.0
FADE_S = 2.0


def seamless(x: np.ndarray, fade_s: float = FADE_S) -> np.ndarray:
    """Boucle : les `fade_s` dernières secondes fondues (sinus / cosinus) dans les premières."""
    f = int(fade_s * RATE)
    n = len(x) - f
    t = np.linspace(0, np.pi / 2, f)[:, None]
    loop = x[:n].copy()
    loop[:f] = x[:f] * np.sin(t) + x[n:n + f] * np.cos(t)
    return loop


def main(argv: list[str]) -> int:
    out = argv[1] if len(argv) > 1 else os.path.join(ROOT, "assets", "audio", "ambiance")
    with open(os.path.join(ROOT, "data", "climat", "sons.json"), encoding="utf-8") as f:
        sounds = json.load(f)
    missing = 0
    for group, loop in (("boucles", True), ("ponctuels", False)):
        for sid, spec in sounds[group].items():
            if spec.get("synthese"):
                continue  # faite par synthese_manquants.py, pas par une prise Higgsfield
            src = os.path.join(SRC, sid + ".mp3")
            if not os.path.exists(src):
                print(f"absent : {src}", file=sys.stderr)
                missing += 1
                continue
            x = read_wav(src)
            if loop:
                y, lufs, _ = normalize(seamless(x), LOOP_LUFS)
                path = os.path.join(out, sid + ".ogg")
                write_ogg(y, path, quality=3)
            else:
                y, lufs, _ = normalize(trim_tail(x, 0.2).mean(axis=1, keepdims=True), SHOT_LUFS)
                path = os.path.join(out, "ponctuels", sid + ".ogg")
                write_ogg(y, path, quality=4)
            kb = os.path.getsize(path) // 1024
            print(f"{os.path.relpath(path, out)} : {len(y) / RATE:.1f} s, {lufs:.1f} LUFS, {kb} Ko")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
