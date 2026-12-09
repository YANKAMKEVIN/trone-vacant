#!/usr/bin/env python3
"""Bruitages que KH Music Pro ne sait pas faire (bruits réels), synthétisés ici sans aucune
source extérieure : feu des braseros (boucle sans couture), pas sur le marbre, élans d'arme.

Tout est calculé à partir de bruit filtré, avec une graine fixe : le résultat est reproductible
et appartient entièrement au projet (registre des droits : « synthèse maison »).
Le feu est filtré dans le domaine fréquentiel, donc périodique : la boucle n'a pas de couture.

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


def burst(rng, dur: float, lo: float, hi: float, decay: float) -> np.ndarray:
    n = max(8, int(dur * RATE))
    t = np.arange(n) / RATE
    return band(n, lo, hi, rng) * np.exp(-t / decay)


def feu(seconds: float = 8.0, seed: int = 21) -> np.ndarray:
    rng = np.random.default_rng(seed)
    n = int(seconds * RATE)
    t = np.arange(n) / RATE
    out = np.zeros((n, 2))
    # Grondement et souffle, modulés lentement (périodes qui divisent la boucle).
    mod = 0.75 + 0.25 * np.sin(2 * np.pi * t * 3 / seconds + 0.7) * np.sin(2 * np.pi * t * 5 / seconds)
    for ch in range(2):
        rumble = band(n, 40, 180, rng) * 0.35
        hiss = band(n, 1800, 7000, rng, slope=-0.6) * 0.05
        lap = band(n, 200, 900, rng) * 0.12 * (0.6 + 0.4 * np.sin(2 * np.pi * t * 7 / seconds + ch))
        out[:, ch] = (rumble + lap) * mod + hiss
    # Craquements : impulsions courtes, et quelques claquements plus graves.
    for _ in range(int(seconds * 11)):
        at = rng.integers(0, n)
        g = np.exp(rng.normal(-1.6, 0.7))
        lo = rng.uniform(1200, 4000)
        b = burst(rng, 0.03, lo, lo * rng.uniform(1.5, 2.5), rng.uniform(0.002, 0.008)) * g
        pan = rng.uniform(0.25, 0.75)
        idx = (at + np.arange(len(b))) % n
        out[idx, 0] += b * (1 - pan)
        out[idx, 1] += b * pan
    for _ in range(int(seconds * 1.2)):
        at = rng.integers(0, n)
        b = burst(rng, 0.08, 250, 900, 0.025) * rng.uniform(0.25, 0.6)
        idx = (at + np.arange(len(b))) % n
        out[idx] += b[:, None] * 0.7
    return out


def reverb(x: np.ndarray, rng, seconds: float = 0.7, level: float = 0.18) -> np.ndarray:
    """Queue de salle de pierre : bruit qui décroît, convolué (mono)."""
    n = int(seconds * RATE)
    ir = rng.standard_normal(n) * np.exp(-np.arange(n) / RATE / (seconds / 6.9)) * level
    ir[0] = 1.0
    y = np.convolve(x[:, 0], ir)[: len(x) + n]
    return y[:, None]


def pas(seed: int) -> np.ndarray:
    """Un pas de semelle de cuir sur le marbre : talon, plante, léger frottement, salle autour."""
    rng = np.random.default_rng(seed)
    n = int(0.25 * RATE)
    t = np.arange(n) / RATE
    x = np.zeros(n)
    heel_f = rng.uniform(85, 120)
    x += np.sin(2 * np.pi * heel_f * t) * np.exp(-t / 0.018) * 0.6
    click = burst(rng, 0.03, rng.uniform(1500, 2200), rng.uniform(4500, 6500), 0.004)
    x[: len(click)] += click * 0.55
    toe_at = int(rng.uniform(0.055, 0.085) * RATE)
    toe = burst(rng, 0.04, 900, 4000, 0.006) * rng.uniform(0.25, 0.4)
    x[toe_at: toe_at + len(toe)] += toe[: n - toe_at]
    scrape = burst(rng, 0.06, 3000, 9000, 0.02) * 0.06
    x[toe_at: toe_at + len(scrape)] += scrape[: n - toe_at]
    return reverb(x[:, None], rng)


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
    y, lufs, _ = normalize(feu(), -24.0)
    write_ogg(y, os.path.join(out, "monde", "brasero.ogg"), quality=4)
    print(f"monde/brasero.ogg : boucle de 8 s, {lufs:.1f} LUFS")
    for i in range(6):
        y, lufs, _ = normalize(pas(100 + i), -26.0)
        write_ogg(y, os.path.join(out, "monde", f"pas_marbre_{i + 1}.ogg"), quality=4)
    print("monde/pas_marbre_1..6.ogg")
    for i, d in enumerate((0.32, 0.4, 0.5)):
        y, lufs, _ = normalize(elan(200 + i, d), -22.0)
        write_ogg(y, os.path.join(out, "combat", f"elan_{i + 1}.ogg"), quality=4)
    print("combat/elan_1..3.ogg")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
