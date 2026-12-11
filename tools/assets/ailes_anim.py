"""Animations procédurales du squelette ailé (`aile_*` de ailes_rig.py).

Os : `aile_racine` (centre du corps, racine), `aile_tete` (vers −z, l'avant dans Godot),
`aile_queue` (vers +z), et trois os par aile, de l'épaule au bout : `aile_g_0..2` (x < 0),
`aile_d_0..2` (x > 0). Rotation de repos nulle : la rotation animée est la rotation locale.
Chaque clip boucle. Angles en degrés, valeurs [D] :
- repos : vol sur place, battement de 32° à l'épaule (1,1 Hz), le bout suit avec un retard,
  le corps monte quand les ailes descendent ;
- marche, course : même battement, 1,5 et 2,1 Hz ;
- attaque (1,1 s) : ailes levées haut, piqué en avant (+0,35 envergure) tête basse, grand coup
  d'ailes, retour.
"""
from __future__ import annotations

import numpy as np

from quadrupede_anim import FPS, quat

FLAP = {"repos": 1.1, "marche": 1.5, "course": 2.1}
SIDES = (("g", -1.0), ("d", 1.0))  # aile gauche (x < 0) : angle négatif autour de z = bout qui monte, donc angle = côté × épaule


def _times(seconds: float) -> np.ndarray:
    return np.linspace(0.0, seconds, int(round(seconds * FPS)) + 1)


def _wings(shoulder) -> dict:
    """Pistes des six os d'aile. `shoulder(retard)` = angle d'épaule en degrés (+ = ailes
    levées) ; l'avant-bras et le bout suivent avec 0,06 et 0,12 s de retard."""
    tracks = {}
    for side, sign in SIDES:
        for i, (gain, delay) in enumerate(((1.0, 0.0), (0.45, 0.06), (0.25, 0.12))):
            tracks[(f"aile_{side}_{i}", "rotation")] = quat((0, 0, 1), sign * gain * shoulder(delay))
    return tracks


def _flap(freq: float, root: np.ndarray, span: float) -> dict:
    t = _times(2.0 / freq)  # deux battements : la boucle se referme
    phase = 2 * np.pi * freq * t
    tracks = _wings(lambda d: 32.0 * np.sin(phase - 2 * np.pi * freq * d) + 6.0)
    bob = -0.03 * span * np.sin(phase)  # le corps monte quand les ailes descendent
    tracks[("aile_racine", "translation")] = root + np.outer(bob, [0, 1, 0])
    tracks[("aile_tete", "rotation")] = quat((1, 0, 0), 4.0 * np.sin(phase + 1.0))
    tracks[("aile_queue", "rotation")] = quat((1, 0, 0), -5.0 * np.sin(phase))
    return {"t": t, "tracks": tracks}


def _attack(root: np.ndarray, span: float) -> dict:
    t = _times(1.1)
    keys = [0.0, 0.35, 0.5, 0.62, 0.8, 1.1]
    wing_keys = [6.0, 55.0, -35.0, -20.0, 20.0, 6.0]
    dive = np.interp(t, keys, [0.0, -0.05, 0.35, 0.3, 0.12, 0.0])  # vers l'avant (−z), en envergures
    drop = np.interp(t, keys, [0.0, 0.08, -0.12, -0.1, -0.03, 0.0])  # en envergures
    tilt = np.interp(t, keys, [0.0, 10.0, -25.0, -20.0, -6.0, 0.0])  # − : tête qui pique
    tracks = _wings(lambda d: np.interp(np.clip(t - d, 0.0, None), keys, wing_keys))
    tracks[("aile_racine", "translation")] = root + span * (np.outer(dive, [0, 0, -1]) + np.outer(drop, [0, 1, 0]))
    tracks[("aile_racine", "rotation")] = quat((1, 0, 0), tilt)
    tracks[("aile_tete", "rotation")] = quat((1, 0, 0), 0.6 * tilt)
    tracks[("aile_queue", "rotation")] = quat((1, 0, 0), -0.5 * tilt)
    return {"t": t, "tracks": tracks}


def clips(root: np.ndarray, span: float) -> dict:
    """Clips `{nom: (temps, {(os, chemin): valeurs})}` pour `quadrupede_rig.write`."""
    out = {}
    for name, freq in FLAP.items():
        c = _flap(freq, root, span)
        out[name] = (c["t"], c["tracks"])
    c = _attack(root, span)
    out["attaque"] = (c["t"], c["tracks"])
    return out
