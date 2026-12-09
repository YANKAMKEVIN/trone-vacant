#!/usr/bin/env python3
"""Bruitages tirés des prises Higgsfield (`art/audio/higgsfield/*.mp3`, modèle Mirelo SFX) :
pas sur le marbre découpés un par un, feu de brasero mis en boucle sans couture.

Les élans d'arme générés n'étaient pas nets (souffles noyés dans un fond) : on garde ceux de
`synthese.py`. Usage : tools/audio/higgsfield.py [dossier de sortie, défaut assets/audio/sons]
"""
from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importer import RATE, normalize, read_wav, trim_tail, write_ogg  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art", "audio", "higgsfield")
FRAME = 441  # 10 ms


def onsets(x: np.ndarray, rise_db: float = 9.0, gap_s: float = 0.35) -> list[int]:
    """Débuts d'impacts : trames dont l'énergie dépasse la médiane de [rise_db], espacées de gap_s."""
    n = len(x) // FRAME
    e = 20 * np.log10(np.sqrt((x[: n * FRAME].reshape(n, FRAME) ** 2).mean(1)) + 1e-9)
    floor = np.median(e)
    found: list[int] = []
    for i in range(1, n - 1):
        if e[i] > floor + rise_db and e[i] >= e[i - 1] and e[i] >= e[i + 1]:
            if found and (i - found[-1]) * FRAME < gap_s * RATE:
                if e[i] > e[found[-1]]:
                    found[-1] = i
                continue
            found.append(i)
    # Recule jusqu'au début de la montée (l'attaque entière).
    out = []
    for i in found:
        j = i
        while j > 0 and e[j - 1] < e[j] - 1.0 and e[j - 1] > floor:
            j -= 1
        out.append(max(0, j - 1) * FRAME)
    return out


def steps(count: int = 6) -> list[np.ndarray]:
    x = read_wav(os.path.join(SRC, "pas_a.mp3")).mean(axis=1)
    cuts = onsets(x)
    pieces = []
    for k, start in enumerate(cuts):
        end = cuts[k + 1] - int(0.02 * RATE) if k + 1 < len(cuts) else len(x)
        seg = x[start:min(end, start + int(0.45 * RATE))][:, None].copy()
        fade_in = min(len(seg), 64)
        seg[:fade_in] *= np.linspace(0, 1, fade_in)[:, None]
        # Le fond de la prise (souffle de salle) s'efface après l'impact : -18 dB en fin de pas.
        t = np.arange(len(seg)) / RATE
        seg *= np.where(t < 0.12, 1.0, 10 ** (-18 * np.clip((t - 0.12) / 0.3, 0, 1) / 20))[:, None]
        if start > 0:
            pieces.append(trim_tail(seg, 0.04))
    # Les plus nets d'abord : l'énergie de l'impact (100 premières ms).
    pieces.sort(key=lambda p: -float((p[: int(0.1 * RATE)] ** 2).mean()))
    return pieces[:count]


def fire_loop(seconds: float = 9.0, fade_s: float = 1.0) -> np.ndarray:
    """Boucle : la dernière seconde fondue (à puissance constante) dans la première."""
    x = read_wav(os.path.join(SRC, "feu_a.mp3"))
    n, f = int(seconds * RATE), int(fade_s * RATE)
    body = x[: n + f].copy()
    t = np.linspace(0, np.pi / 2, f)[:, None]
    loop = body[:n].copy()
    loop[:f] = body[:f] * np.sin(t) + body[n:n + f] * np.cos(t)
    return loop


def main(argv: list[str]) -> int:
    out = argv[1] if len(argv) > 1 else os.path.join(ROOT, "assets", "audio", "sons")
    found = steps()
    for i, seg in enumerate(found):
        y, lufs, peak = normalize(seg, -26.0)
        write_ogg(y, os.path.join(out, "monde", f"pas_marbre_{i + 1}.ogg"), quality=4)
        print(f"monde/pas_marbre_{i + 1}.ogg : {len(y) / RATE:.2f} s, {lufs:.1f} LUFS")
    y, lufs, _ = normalize(fire_loop(), -24.0)
    write_ogg(y, os.path.join(out, "monde", "brasero.ogg"), quality=4)
    print(f"monde/brasero.ogg : boucle de {len(y) / RATE:.1f} s, {lufs:.1f} LUFS")
    return 0 if len(found) == 6 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
