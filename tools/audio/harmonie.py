"""Briques musicales communes : accords de ré mineur, motifs en 12/8, humanisation déterministe."""
from __future__ import annotations

import random

# Accords en position serrée à partir de l'octave 3 (ré3 = 50) et basse (octave 1-2).
CHORDS = {
    "Dm": ((50, 53, 57), 38), "Bb": ((46, 50, 53), 34), "C": ((48, 52, 55), 36),
    "Gm": ((55, 58, 62), 31), "A": ((45, 49, 52), 33), "F": ((53, 57, 60), 41),
    "Asus": ((45, 50, 52), 33), "D": ((50, 54, 57), 38), "G": ((55, 59, 62), 31),
    "Em": ((52, 55, 59), 40),
}
E = 2  # une croche en pas (12/8)
# Motif de kora : (degré de l'accord, octave) sur les 12 croches d'une mesure de 12/8.
KORA = [(0, 0), (2, 0), (0, 1), (1, 1), (2, 0), (1, 1), (0, 1), (2, 0), (1, 1), (2, 1), (1, 1), (2, 0)]
# Cloche du 12/8 (motif standard des tambours d'Afrique de l'Ouest), en croches.
BELL = [0, 2, 4, 5, 7, 9, 11]


class Humain:
    """Petites variations de vélocité, toujours les mêmes (graine fixe) : le rendu est reproductible."""

    def __init__(self, seed: int):
        self.rng = random.Random(seed)

    def v(self, base: float, spread: float = 0.06) -> float:
        return max(0.05, min(1.0, base + self.rng.uniform(-spread, spread)))


def voicing(name: str, low: int = 55) -> list[int]:
    """Accord placé au-dessus de `low` (cordes, chœur)."""
    tones, _ = CHORDS[name]
    out = []
    for t in tones:
        while t < low:
            t += 12
        out.append(t)
    return sorted(out)


def melody(track, notes, start: float, unit: int = E, vel: float = 0.7, hum: Humain | None = None,
           legato: float = 0.98) -> float:
    """Écrit une mélodie [(hauteur ou None, durée en unités)…] ; renvoie le pas de fin."""
    s = start
    for pitch, dur in notes:
        if pitch is not None:
            track.note(pitch, s, dur * unit * legato, hum.v(vel) if hum else vel)
        s += dur * unit
    return s
