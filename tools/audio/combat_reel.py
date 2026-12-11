#!/usr/bin/env python3
"""Bruitages réels du combat (lot A4) tirés des prises Higgsfield (`art/audio/higgsfield/combat/`,
modèle Mirelo SFX) : une fenêtre par son, prise sur l'attaque la plus nette autour de l'instant
noté, puis une enveloppe (montée courte, extinction exponentielle) et un volume commun.

Mirelo rend des prises pleines (un fond qui dure) plutôt qu'un coup isolé : la fenêtre et
l'extinction en tirent un coup net. Toutes les valeurs de `SONS` sont [D], réglées à la mesure
(énergie, attaque) faute d'écoute ; à reprendre à l'oreille sur le S21.

Usage : tools/audio/combat_reel.py [dossier de sortie, défaut assets/audio/sons/combat]
"""
from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importer import RATE, normalize, read_wav, write_ogg  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art", "audio", "higgsfield", "combat")
FRAME = 220  # 5 ms
# Sortie → (prise, instant cherché en s, durée en s, montée en s, volume visé en LUFS).
SONS: dict[str, tuple[str, float, float, float, float]] = {
    "coup_1": ("coup", 0.0, 0.45, 0.004, -20.0),
    "coup_2": ("coup", 0.7, 0.4, 0.004, -20.0),
    "coup_3": ("coup", 1.05, 0.42, 0.004, -20.0),
    "coup_critique": ("coup_critique", 0.0, 0.7, 0.004, -17.0),
    "garde": ("garde", 0.0, 0.5, 0.004, -21.0),
    "ko": ("ko", 0.05, 0.8, 0.01, -20.0),
    "elan_1": ("elan", 0.55, 0.32, 0.06, -23.0),
    "elan_2": ("elan", 0.0, 0.3, 0.01, -23.0),
    "elan_3": ("lame_b", 0.4, 0.3, 0.04, -23.0),
    "lame": ("lame", 0.8, 0.45, 0.01, -20.0),
    "terre": ("terre", 0.15, 0.75, 0.004, -18.0),
    "tir": ("tir", 0.0, 0.6, 0.004, -21.0),
    "griffe": ("griffe", 0.44, 0.4, 0.01, -20.0),
    "charge": ("charge", 0.78, 0.45, 0.01, -20.0),
    "feu": ("feu_b", 0.0, 0.6, 0.01, -20.0),
    "vent": ("vent", 0.3, 0.6, 0.12, -22.0),
    "eau": ("eau_b", 0.0, 0.5, 0.01, -21.0),
    "magie": ("magie_b", 0.0, 0.6, 0.02, -22.0),
    "bouclier": ("bouclier_b", 0.4, 0.6, 0.15, -21.0),
    "foudre": ("foudre_b", 0.2, 0.6, 0.004, -18.0),
    "tambour": ("tambour", 1.55, 0.45, 0.004, -19.0),
    "parade": ("parade_b", 0.5, 0.4, 0.003, -18.0),
    "parade_parfaite": ("parade_parfaite", 0.0, 0.55, 0.003, -16.0),
    "esquive": ("esquive_b", 0.02, 0.4, 0.02, -22.0),
    "saut": ("saut", 0.0, 0.45, 0.01, -22.0),
    "onde": ("onde", 0.0, 0.8, 0.02, -18.0),
}


def attack_near(x: np.ndarray, at_s: float, span_s: float = 0.12) -> int:
    """Début de l'attaque la plus nette (plus forte montée d'énergie) à ±span_s de at_s."""
    n = len(x) // FRAME
    e = 10 * np.log10((x[: n * FRAME].reshape(n, FRAME) ** 2).mean(1) + 1e-12)
    lo = max(1, int((at_s - span_s) * RATE / FRAME))
    hi = min(n - 1, int((at_s + span_s) * RATE / FRAME) + 1)
    if hi <= lo:
        return int(at_s * RATE)
    rise = e[lo:hi] - e[lo - 1:hi - 1]
    return max(0, (lo + int(np.argmax(rise)) - 1) * FRAME)


def shape(seg: np.ndarray, attack_s: float) -> np.ndarray:
    """Montée de attack_s, puis extinction exponentielle jusqu'à -45 dB au bout."""
    n = len(seg)
    t = np.arange(n) / RATE
    rise = np.clip(t / max(attack_s, 1e-4), 0.0, 1.0)
    fall = 10 ** (-45.0 * np.clip((t - attack_s) / max(t[-1] - attack_s, 1e-3), 0, 1) ** 1.5 / 20)
    return seg * (rise * fall)[:, None]


def build(name: str) -> tuple[np.ndarray, float]:
    src, at, length, attack, lufs = SONS[name]
    x = read_wav(os.path.join(SRC, src + ".mp3"))
    start = attack_near(x.mean(axis=1), at) if attack < 0.03 else int(at * RATE)
    seg = x[start:start + int(length * RATE)].copy()
    if len(seg) < int(length * RATE):
        seg = np.vstack([seg, np.zeros((int(length * RATE) - len(seg), seg.shape[1]), seg.dtype)])
    shaped = shape(seg, attack)
    y, measured, _ = normalize(shaped, lufs)
    if measured < lufs - 2.0:
        # Crête trop pointue pour le volume visé : écrêtage doux (tanh) de la seule attaque.
        drive = 10 ** ((lufs - measured) / 20)
        y, measured, _ = normalize(np.tanh(y * drive) / np.tanh(drive), lufs)
    return y, measured


def main(argv: list[str]) -> int:
    out = argv[1] if len(argv) > 1 else os.path.join(ROOT, "assets", "audio", "sons", "combat")
    for name in SONS:
        y, lufs = build(name)
        write_ogg(y, os.path.join(out, name + ".ogg"), quality=4)
        print(f"{name}.ogg : {len(y) / RATE:.2f} s, {lufs:.1f} LUFS")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
