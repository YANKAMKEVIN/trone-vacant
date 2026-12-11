"""Animations procédurales du squelette en chaîne (`chaine_*` de chaine_rig.py).

Os de la queue (chaine_0, la racine, côté +z) à la tête (côté −z, l'avant dans Godot) ; rotation de repos nulle, donc la rotation animée
est la rotation locale. Chaque clip boucle. Angles en degrés, valeurs [D] :
- serpent : onde latérale de 7° par os (repos 0,25 Hz, marche 0,8 Hz, course 1,4 Hz) ; attaque
  1,1 s : le corps se ramasse, le tiers avant se dresse (28°), frappe en avant (+0,3 longueur),
  revient ;
- poisson : battement plus fort vers la queue (14° → 3°) ; attaque : coup de queue et élan ;
- objet : balancement de 1,5° en 3 s (repos seul).
"""
from __future__ import annotations

import numpy as np

from quadrupede_anim import FPS, quat

WAVE = {"serpent": {"repos": 0.25, "marche": 0.8, "course": 1.4},
        "poisson": {"repos": 0.4, "marche": 1.2, "course": 2.0}}


def _times(seconds: float) -> np.ndarray:
    return np.linspace(0.0, seconds, int(round(seconds * FPS)) + 1)


def _wave(style: str, count: int, freq: float, seconds: float, gain: float = 1.0) -> dict:
    t = _times(seconds)
    tracks = {}
    for i in range(count):
        if style == "serpent":
            amp = 7.0
        else:
            amp = 14.0 - 11.0 * i / max(count - 1, 1)
        angle = gain * amp * np.sin(2 * np.pi * freq * t - 0.9 * i)
        tracks[(f"chaine_{i}", "rotation")] = quat((0, 1, 0), angle)
    return {"t": t, "tracks": tracks}


def _attack(style: str, count: int, length: float, root: np.ndarray) -> dict:
    t = _times(1.1)
    phase = np.interp(t, [0.0, 0.4, 0.55, 0.75, 1.1], [0.0, 1.0, 1.0, 0.4, 0.0])  # ramassé → dressé
    strike = np.interp(t, [0.0, 0.4, 0.52, 0.75, 1.1], [0.0, -0.05, 0.3, 0.15, 0.0])  # élan avant
    tracks = {("chaine_0", "translation"): root + np.outer(strike * length, [0, 0, -1])}  # vers la tête
    front = max(1, count // 3)
    for i in range(count):
        if style == "serpent" and i >= count - front:
            lift = np.interp(t, [0.0, 0.4, 0.5, 0.75, 1.1], [0.0, 28.0, -10.0, -4.0, 0.0]) / front  # os tournés vers −z : angle + = la tête monte
            tracks[(f"chaine_{i}", "rotation")] = quat((1, 0, 0), lift * (1 + 0.5 * (i - count + front)))
        else:
            flick = (16.0 if style == "poisson" and i < count // 2 else 5.0) * np.sin(2 * np.pi * t / 1.1 * 2)
            tracks[(f"chaine_{i}", "rotation")] = quat((0, 1, 0), flick * phase)
    return {"t": t, "tracks": tracks}


def clips(style: str, count: int, length: float, root: np.ndarray) -> dict:
    """Clips `{nom: (temps, {(os, chemin): valeurs})}` pour `quadrupede_rig.write`."""
    if style == "objet":
        t = _times(3.0)
        sway = quat((1, 0, 0), 1.5 * np.sin(2 * np.pi * t / 3.0))
        return {"repos": (t, {("chaine_0", "rotation"): sway})}
    out = {}
    for name, freq in WAVE[style].items():
        clip = _wave(style, count, freq, 1.0 / freq)
        out[name] = (clip["t"], clip["tracks"])
    clip = _attack(style, count, length, root)
    out["attaque"] = (clip["t"], clip["tracks"])
    return out
