#!/usr/bin/env python3
"""Bruitages des techniques de combat (lame, foudre, feu, magie…), synthétisés ici sans aucune
source extérieure, avec une graine fixe : reproductibles, ils appartiennent entièrement au projet
(registre des droits : « synthèse maison »). Voir docs/tech/combat_rendu.md.

Usage : tools/audio/synthese_combat.py [dossier de sortie, défaut assets/audio/sons]
Prérequis : numpy et ffmpeg (libvorbis).
"""
from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importer import RATE, normalize, write_ogg  # noqa: E402
from combat_reel import SONS as REELS  # noqa: E402
from synthese import ROOT, band, reverb  # noqa: E402


def _t(dur: float) -> np.ndarray:
    return np.arange(int(dur * RATE)) / RATE


def _env(t: np.ndarray, attack: float, decay: float) -> np.ndarray:
    """Montée linéaire puis décroissance exponentielle (constante [decay] s)."""
    return np.minimum(t / max(attack, 1e-4), 1.0) * np.exp(-np.maximum(t - attack, 0) / decay)


def _partials(t: np.ndarray, freqs, decays, rng, detune: float = 0.0) -> np.ndarray:
    out = np.zeros_like(t)
    for f, d in zip(freqs, decays):
        f2 = f * (1 + detune * rng.standard_normal())
        out += np.sin(2 * np.pi * f2 * t + rng.uniform(0, 6.28)) * np.exp(-t / d)
    return out


def _sweep(n: int, lo0: float, lo1: float, width: float, rng, steps: int = 12) -> np.ndarray:
    """Bruit dont la bande glisse de lo0 à lo1 Hz (par tranches fondues)."""
    out = np.zeros(n)
    edges = np.linspace(0, n, steps + 1).astype(int)
    for k in range(steps):
        f = lo0 + (lo1 - lo0) * k / max(steps - 1, 1)
        seg = band(n, f, f * width, rng)
        w = np.zeros(n)
        a, b = edges[k], edges[k + 1]
        pad = (b - a) // 2
        w[max(a - pad, 0):min(b + pad, n)] = np.hanning(min(b + pad, n) - max(a - pad, 0))
        out += seg * w
    return out


def lame(seed: int) -> np.ndarray:
    """Acier : souffle bref puis tintement métallique."""
    rng = np.random.default_rng(seed)
    t = _t(0.9)
    swish = _sweep(len(t), 1800, 5200, 1.8, rng) * _env(t, 0.06, 0.05)
    ring = _partials(t, [2310, 3170, 4790, 6120], [0.35, 0.25, 0.18, 0.12], rng, 0.01)
    ring *= np.minimum(t / 0.004, 1) * 0.35
    return reverb((swish * 0.8 + ring)[:, None], rng, 0.6, 0.14)


def terre(seed: int) -> np.ndarray:
    """Choc sourd : la note tombe de 90 à 38 Hz, gravats."""
    rng = np.random.default_rng(seed)
    t = _t(1.2)
    f = 38 + 52 * np.exp(-t / 0.08)
    thud = np.sin(2 * np.pi * np.cumsum(f) / RATE) * _env(t, 0.004, 0.32)
    rubble = band(len(t), 120, 900, rng) * _env(t, 0.01, 0.18) * 0.6
    crack = band(len(t), 1500, 6000, rng) * _env(t, 0.001, 0.025) * 0.5
    return reverb((thud + rubble + crack)[:, None], rng, 0.8, 0.12)


def tir(seed: int) -> np.ndarray:
    """Corde qui claque (Karplus-Strong) puis trait qui file."""
    rng = np.random.default_rng(seed)
    n = int(0.7 * RATE)
    period = int(RATE / 196)
    buf = rng.uniform(-1, 1, period)
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % period]
        buf[i % period] = 0.497 * (buf[i % period] + buf[(i + 1) % period])
    t = _t(0.7)
    whoosh = _sweep(n, 900, 2600, 1.7, rng) * np.sin(np.pi * np.clip((t - 0.03) / 0.3, 0, 1)) ** 2
    return reverb((out * np.exp(-t / 0.12) * 0.8 + whoosh * 0.6)[:, None], rng, 0.4, 0.1)


def griffe(seed: int) -> np.ndarray:
    """Déchirure : bruit médium haché très vite."""
    rng = np.random.default_rng(seed)
    t = _t(0.45)
    am = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * (38 + 40 * t) * t))
    rip = band(len(t), 700, 3500, rng) * am * _env(t, 0.01, 0.09)
    return reverb(rip[:, None], rng, 0.4, 0.1)


def charge(seed: int) -> np.ndarray:
    """Ruée : grondement grave qui enfle et des sabots."""
    rng = np.random.default_rng(seed)
    t = _t(0.9)
    rumble = band(len(t), 40, 260, rng) * np.sin(np.pi * np.clip(t / 0.85, 0, 1)) ** 1.5
    steps = np.zeros_like(t)
    for k, at in enumerate(np.linspace(0.08, 0.62, 5)):
        tt = np.maximum(t - at, 0)
        steps += np.sin(2 * np.pi * 70 * tt) * np.exp(-tt / 0.05) * (t >= at) * (0.5 + 0.1 * k)
    return reverb((rumble * 0.8 + steps)[:, None], rng, 0.5, 0.1)


def feu(seed: int) -> np.ndarray:
    """Flamme qui s'embrase : souffle qui enfle, crépitements."""
    rng = np.random.default_rng(seed)
    t = _t(1.1)
    roar = _sweep(len(t), 180, 700, 2.4, rng) * np.sin(np.pi * np.clip(t / 1.05, 0, 1)) ** 0.8
    crackle = np.zeros_like(t)
    for at in rng.uniform(0.05, 0.95, 26):
        i = int(at * RATE)
        crackle[i:i + 200] += rng.uniform(0.3, 1.0) * np.exp(-np.arange(min(200, len(t) - i)) / 30)
    crackle = np.convolve(crackle, band(256, 2000, 7000, rng), "same")
    return reverb((roar + crackle * 0.4)[:, None], rng, 0.6, 0.12)


def vent(seed: int) -> np.ndarray:
    """Rafale : bande de bruit qui monte et redescend."""
    rng = np.random.default_rng(seed)
    t = _t(0.9)
    gust = _sweep(len(t), 400, 1600, 1.6, rng, 8) * np.sin(np.pi * np.clip(t / 0.88, 0, 1)) ** 2
    return reverb(gust[:, None], rng, 0.5, 0.12)


def eau(seed: int) -> np.ndarray:
    """Éclaboussure : choc d'eau puis gouttes."""
    rng = np.random.default_rng(seed)
    t = _t(0.9)
    splash = band(len(t), 500, 6000, rng) * _env(t, 0.005, 0.12)
    drops = np.zeros_like(t)
    for at in rng.uniform(0.12, 0.8, 9):
        tt = np.maximum(t - at, 0)
        f = rng.uniform(900, 2200) * (1 + 0.8 * np.exp(-tt / 0.01))
        drops += np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-tt / 0.03) * (t >= at) * 0.25
    return reverb((splash + drops)[:, None], rng, 0.6, 0.12)


def magie(seed: int) -> np.ndarray:
    """Appel d'une voie : notes claires (pentatonique de ré) qui scintillent en montant."""
    rng = np.random.default_rng(seed)
    t = _t(1.3)
    out = np.zeros_like(t)
    notes = [587.3, 659.3, 880.0, 987.8, 1174.7, 1318.5]
    for k, f in enumerate(notes):
        at = 0.06 * k
        tt = np.maximum(t - at, 0)
        tone = np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * 2 * f * tt)
        out += tone * _env(tt, 0.02, 0.45) * (t >= at) * (1 - 0.08 * k)
    shimmer = band(len(t), 5000, 11000, rng) * _env(t, 0.3, 0.4) * 0.15
    return reverb((out * (1 + 0.2 * np.sin(2 * np.pi * 7 * t)) + shimmer)[:, None], rng, 1.0, 0.2)


def vision(seed: int) -> np.ndarray:
    """Le regard qui perce : un verre qui tinte, très haut."""
    rng = np.random.default_rng(seed)
    t = _t(1.0)
    glass = _partials(t, [1760, 2637, 3520, 5274], [0.5, 0.35, 0.25, 0.15], rng, 0.003)
    glass *= np.minimum(t / 0.002, 1)
    return reverb(glass[:, None], rng, 1.0, 0.2)


def bouclier(seed: int) -> np.ndarray:
    """Bouclier qui se lève : bourdon grave qui enfle et carillon."""
    rng = np.random.default_rng(seed)
    t = _t(1.1)
    hum = (np.sin(2 * np.pi * 110 * t) + 0.5 * np.sin(2 * np.pi * 165 * t)) * _env(t, 0.12, 0.4)
    chime = _partials(t, [1318.5, 1975.5], [0.4, 0.3], rng) * np.minimum(t / 0.003, 1) * 0.35
    return reverb((hum * 0.7 + chime)[:, None], rng, 0.8, 0.16)


def voile(seed: int) -> np.ndarray:
    """Voile : souffle doux qui descend, comme un tissu."""
    rng = np.random.default_rng(seed)
    t = _t(1.1)
    air = _sweep(len(t), 3200, 600, 1.8, rng, 10) * np.sin(np.pi * np.clip(t / 1.05, 0, 1)) ** 1.5
    return reverb(air[:, None], rng, 1.0, 0.22)


def lien(seed: int) -> np.ndarray:
    """Chaîne qui se serre : maillons qui tintent coup sur coup."""
    rng = np.random.default_rng(seed)
    t = _t(0.9)
    out = np.zeros_like(t)
    for k, at in enumerate(np.cumsum(rng.uniform(0.035, 0.07, 9))):
        tt = np.maximum(t - at, 0)
        link = _partials(tt, rng.uniform(2200, 4200, 3), [0.05, 0.04, 0.03], rng) * (t >= at)
        out += link * (0.6 + 0.05 * k)
    return reverb(out[:, None], rng, 0.6, 0.14)


def foudre(seed: int) -> np.ndarray:
    """Foudre : claquement sec puis roulement grave."""
    rng = np.random.default_rng(seed)
    t = _t(1.6)
    crack = band(len(t), 1200, 12000, rng) * _env(t, 0.0005, 0.03)
    sizzle = band(len(t), 3000, 9000, rng) * _env(t, 0.002, 0.12) * \
        (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 60 * t))) * 0.4
    rumble = band(len(t), 30, 180, rng) * _env(t, 0.05, 0.55) * 0.9
    return reverb((crack + sizzle + rumble)[:, None], rng, 1.0, 0.15)


def tambour(seed: int) -> np.ndarray:
    """Tambour de guerre : peau grave dont la note tombe, avec son bord."""
    rng = np.random.default_rng(seed)
    t = _t(1.0)
    f = 72 + 40 * np.exp(-t / 0.04)
    skin = np.sin(2 * np.pi * np.cumsum(f) / RATE) * _env(t, 0.002, 0.3)
    slap = band(len(t), 300, 2500, rng) * _env(t, 0.001, 0.03) * 0.5
    return reverb((skin + slap)[:, None], rng, 0.9, 0.16)


SOUNDS = {
    "lame": (lame, -20.0), "terre": (terre, -18.0), "tir": (tir, -21.0), "griffe": (griffe, -20.0),
    "charge": (charge, -20.0), "feu": (feu, -20.0), "vent": (vent, -22.0), "eau": (eau, -21.0),
    "magie": (magie, -23.0), "vision": (vision, -23.0), "bouclier": (bouclier, -21.0),
    "voile": (voile, -23.0), "lien": (lien, -21.0), "foudre": (foudre, -18.0),
    "tambour": (tambour, -19.0),
}


def main(argv: list[str]) -> int:
    out = argv[1] if len(argv) > 1 else os.path.join(ROOT, "assets", "audio", "sons")
    for i, (name, (make, target)) in enumerate(SOUNDS.items()):
        if name in REELS:
            continue  # remplacé par un bruitage réel (combat_reel.py, lot A4)
        y = make(400 + i)
        y = y / (np.max(np.abs(y)) + 1e-9)
        y, lufs, peak = normalize(y, target)
        write_ogg(y, os.path.join(out, "combat", f"{name}.ogg"), quality=4)
        print(f"combat/{name}.ogg  {len(y) / RATE:.2f} s  {lufs:.1f} LUFS  crête {peak:.1f}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
