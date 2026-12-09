#!/usr/bin/env python3
"""Élans d'arme (souffle qui monte et retombe), synthétisés ici sans aucune source extérieure :
KH Music Pro n'a pas de source de bruit, et les élans générés par Higgsfield n'étaient pas nets.
Le feu et les pas viennent de Higgsfield (`higgsfield.py`).

Tout est calculé à partir de bruit filtré, avec une graine fixe : le résultat est reproductible
et appartient entièrement au projet (registre des droits : « synthèse maison »).

Usage : tools/audio/synthese.py [dossier de sortie, défaut assets/audio/sons]
Prérequis : numpy et ffmpeg (libvorbis).
"""
from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importer import RATE, normalize, write_ogg  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def band(n: int, lo: float, hi: float, rng, slope: float = 0.0) -> np.ndarray:
    """Bruit périodique limité à [lo, hi] Hz (filtre dans le domaine fréquentiel)."""
    spec = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / RATE)
    gain = ((f >= lo) & (f <= hi)).astype(float)
    edge = 0.25
    gain += np.exp(-((np.log(np.maximum(f, 1) / lo)) / edge) ** 2) * (f < lo)
    gain += np.exp(-((np.log(np.maximum(f, 1) / hi)) / edge) ** 2) * (f > hi)
    if slope:
        gain *= (np.maximum(f, 20) / 1000.0) ** slope
    y = np.fft.irfft(spec * gain, n)
    return y / (np.max(np.abs(y)) + 1e-12)


def reverb(x: np.ndarray, rng, seconds: float = 0.7, level: float = 0.18) -> np.ndarray:
    """Queue de salle de pierre : bruit qui décroît, convolué (mono)."""
    n = int(seconds * RATE)
    ir = rng.standard_normal(n) * np.exp(-np.arange(n) / RATE / (seconds / 6.9)) * level
    ir[0] = 1.0
    y = np.convolve(x[:, 0], ir)[: len(x) + n]
    return y[:, None]


def elan(seed: int, dur: float) -> np.ndarray:
    """Élan d'une arme : souffle dont la hauteur monte puis retombe."""
    rng = np.random.default_rng(seed)
    n = int(dur * RATE)
    t = np.arange(n) / RATE
    env = np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 2.5
    out = np.zeros(n)
    centers = 500 + 1600 * env
    for k, (lo, hi) in enumerate([(300, 700), (600, 1300), (1200, 2600), (2400, 5000)]):
        layer = band(n, lo, hi, rng)
        mid = (lo + hi) / 2
        out += layer * np.exp(-((np.log(centers / mid)) / 0.45) ** 2)
    return reverb((out * env)[:, None], rng, 0.5, 0.12)


def main(argv: list[str]) -> int:
    out = argv[1] if len(argv) > 1 else os.path.join(ROOT, "assets", "audio", "sons")
    for i, d in enumerate((0.32, 0.4, 0.5)):
        y, lufs, _ = normalize(elan(200 + i, d), -22.0)
        write_ogg(y, os.path.join(out, "combat", f"elan_{i + 1}.ogg"), quality=4)
    print("combat/elan_1..3.ogg")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
