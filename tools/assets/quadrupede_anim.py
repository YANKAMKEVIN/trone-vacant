"""Animations procédurales des bêtes à quatre pattes (squelette `bete_*` de quadrupede_rig.py).

Chaque clip boucle : repos (souffle, tête qui regarde, queue), marche (pas en quatre temps),
course (trot, pattes en diagonale), attaque (ramassé, bond, morsure, retour). Les os ont une
rotation de repos nulle : une rotation animée est donc la rotation locale. Angles en degrés,
axes du monde (x : de gauche à droite, y : en haut, z : vers le museau). Valeurs [D].
"""
from __future__ import annotations

import numpy as np

FPS = 30
LEGS = ("avg", "avd", "arg", "ard")


def quat(axis: tuple[float, float, float], deg: np.ndarray) -> np.ndarray:
    a = np.asarray(axis, dtype=np.float64)
    a = a / np.linalg.norm(a)
    half = np.radians(deg) / 2
    return np.column_stack([a[0] * np.sin(half), a[1] * np.sin(half), a[2] * np.sin(half), np.cos(half)])


def combine(*qs: np.ndarray) -> np.ndarray:
    """Produit de quaternions (xyzw), appliqués de droite à gauche."""
    out = qs[0]
    for q in qs[1:]:
        x1, y1, z1, w1 = out.T
        x2, y2, z2, w2 = q.T
        out = np.column_stack([w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
                               w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
                               w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2,
                               w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2])
    return out


def pitch(deg):  # tangage : angle positif = la pointe de l'os part vers l'arrière (−z) si elle pend
    return quat((1, 0, 0), deg)


def yaw(deg):
    return quat((0, 1, 0), deg)


def roll(deg):
    return quat((0, 0, 1), deg)


def _gait(t: np.ndarray, period: float, phases: dict, swing: float, lift: float) -> dict:
    tracks = {}
    for leg in LEGS:
        p = 2 * np.pi * (t / period + phases[leg])
        forward = np.cos(p) > 0  # la patte revient vers l'avant (en l'air)
        upper = -swing * np.sin(p)
        bend = lift * np.clip(np.cos(p), 0, None)
        lower = bend  # le pied se replie vers l'arrière en l'air, devant comme derrière
        foot = -(upper + lower) * 0.7 + 10 * forward * np.clip(np.cos(p), 0, None)
        tracks[(f"bete_{leg}_haut", "rotation")] = pitch(upper)
        tracks[(f"bete_{leg}_bas", "rotation")] = pitch(lower)
        tracks[(f"bete_{leg}_pied", "rotation")] = pitch(foot)
    return tracks


def _body(t, period, local, h, bob, sway, head, tail) -> dict:
    p = 2 * np.pi * t / period
    hips = np.tile(local["bete_bassin"], (len(t), 1))
    hips[:, 1] += -bob * h * (0.5 - 0.5 * np.cos(2 * p))
    return {("bete_bassin", "translation"): hips,
            ("bete_bassin", "rotation"): roll(sway * np.sin(p)),
            ("bete_poitrine", "rotation"): roll(-sway * np.sin(p)),
            ("bete_cou", "rotation"): pitch(head * np.sin(2 * p)),
            ("bete_tete", "rotation"): pitch(-0.6 * head * np.sin(2 * p)),
            **{(f"bete_queue{i}", "rotation"): yaw(tail * np.sin(p - 0.6 * i)) for i in range(1, 5)}}


def _times(period: float) -> np.ndarray:
    n = int(round(period * FPS))
    return np.arange(n + 1) / FPS * (period / (n / FPS))


def clips(local: dict, h: float) -> dict:
    out = {}
    # repos : 4 s, souffle deux fois, la tête regarde d'un côté puis de l'autre
    t = _times(4.0)
    p = 2 * np.pi * t / 4.0
    hips = np.tile(local["bete_bassin"], (len(t), 1))
    hips[:, 1] += 0.006 * h * np.sin(2 * p)
    out["repos"] = (t, {
        ("bete_bassin", "translation"): hips,
        ("bete_dos2", "rotation"): pitch(1.2 * np.sin(2 * p)),
        ("bete_poitrine", "rotation"): pitch(-1.5 * np.sin(2 * p)),
        ("bete_cou", "rotation"): combine(yaw(12 * np.sin(p)), pitch(3 * np.sin(2 * p + 1))),
        ("bete_tete", "rotation"): yaw(8 * np.sin(p - 0.5)),
        **{(f"bete_queue{i}", "rotation"): combine(yaw(9 * np.sin(p - 0.7 * i)), pitch(np.full(len(t), 4.0)))
           for i in range(1, 5)},
    })
    # marche : pas en quatre temps (arrière gauche, avant gauche, arrière droite, avant droite)
    period = 1.1
    t = _times(period)
    tracks = _gait(t, period, {"arg": 0.0, "avg": 0.25, "ard": 0.5, "avd": 0.75}, 22, 38)
    tracks.update(_body(t, period, local, h, 0.012, 2.5, 3, 7))
    out["marche"] = (t, tracks)
    # course : trot, pattes en diagonale
    period = 0.6
    t = _times(period)
    tracks = _gait(t, period, {"avg": 0.0, "ard": 0.0, "avd": 0.5, "arg": 0.5}, 32, 55)
    tracks.update(_body(t, period, local, h, 0.03, 3.5, 5, 12))
    tracks[("bete_dos1", "rotation")] = pitch(4 * np.sin(4 * np.pi * t / period))
    out["course"] = (t, tracks)
    # attaque : se ramasse (0–0,45 s), bondit et mord (0,45–0,75 s), revient (jusqu'à 1,4 s)
    period = 1.4
    t = _times(period)
    k = np.interp(t, [0, 0.45, 0.6, 0.75, 1.1, 1.4], [0, -1, 1, 1, 0.2, 0])
    crouch, leap = np.minimum(k, 0), np.maximum(k, 0)
    arc = np.interp(t, [0, 0.45, 0.56, 0.66, 0.78, 1.4], [0, 0, 1, 0.8, 0, 0])  # en l'air
    hips = np.tile(local["bete_bassin"], (len(t), 1))
    hips[:, 1] += 0.055 * h * crouch + 0.11 * h * arc
    hips[:, 2] += 0.14 * h * crouch + 0.34 * h * leap
    jaw = np.interp(t, [0, 0.5, 0.62, 0.72, 0.9, 1.4], [0, -10, -30, 20, 0, 0])
    legs = {}
    for leg in LEGS:
        side = 1 if leg.startswith("av") else -1
        upper = side * 34 * crouch - (38 if side > 0 else -30) * leap
        lower = side * -58 * crouch
        legs[(f"bete_{leg}_haut", "rotation")] = pitch(upper)
        legs[(f"bete_{leg}_bas", "rotation")] = pitch(lower)
        legs[(f"bete_{leg}_pied", "rotation")] = pitch(-(upper + lower) * (1 - arc) * 0.8)
    out["attaque"] = (t, {
        ("bete_bassin", "translation"): hips,
        ("bete_bassin", "rotation"): pitch(-9 * arc),
        ("bete_poitrine", "rotation"): pitch(-6 * k),
        ("bete_cou", "rotation"): pitch(16 * crouch + 8 * leap),
        ("bete_tete", "rotation"): pitch(jaw),
        **legs,
        # Levée quand elle se ramasse, portée droite pendant le bond : une longue queue ne creuse pas le sol.
        **{(f"bete_queue{i}", "rotation"): pitch(-9 * crouch + 2 * leap + (11 * arc if i == 1 else 0))
           for i in range(1, 5)},
    })
    return out
