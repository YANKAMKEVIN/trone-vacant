#!/usr/bin/env python3
"""Bruits de pas sur la terre, l'herbe et le bois (synthèse maison, sans crédit).

Un pas = le talon puis la pointe ; chaque sol a son choc (grave amorti) et son grain (bruit filtré).
Écrit assets/audio/sons/monde/pas_<sol>_<n>.ogg (oggenc requis : vorbis-tools).

  python3 tools/audio/pas_sols.py
"""
import math
import pathlib
import random
import struct
import subprocess
import tempfile
import wave

RATE = 44100
OUT = pathlib.Path(__file__).resolve().parents[2] / "assets/audio/sons/monde"
# choc : [(fréquence Hz, amortissement s, force)] ; grain : (passe-haut, passe-bas, amortissement s,
# force) ; brins : nombre de froissements courts ajoutés (herbe, graviers).
SOLS = {
    "terre": {"choc": [(78, .035, .9), (130, .02, .35)], "grain": (300, 2200, .05, .5), "brins": 5, "pointe": .075},
    "herbe": {"choc": [(70, .03, .45)], "grain": (1400, 6500, .09, .5), "brins": 14, "pointe": .085},
    "bois": {"choc": [(165, .05, .8), (312, .035, .45), (540, .02, .2)], "grain": (500, 3200, .015, .35), "brins": 1, "pointe": .07},
}


def bande(n, bas, haut, rng):
    """Bruit blanc passé entre [bas, haut] Hz (deux filtres du premier ordre)."""
    a = 1 - math.exp(-2 * math.pi * haut / RATE)
    b = 1 - math.exp(-2 * math.pi * bas / RATE)
    lp = lp2 = hp = 0.0
    out = []
    for _ in range(n):
        lp += a * (rng.uniform(-1, 1) - lp)
        lp2 += a * (lp - lp2)
        hp += b * (lp2 - hp)
        out.append(lp2 - hp)
    return out


def pose(buf, debut, sol, force, rng):
    d = int(debut * RATE)
    for f, decay, amp in sol["choc"]:
        f *= rng.uniform(.93, 1.07)
        for i in range(int(decay * 7 * RATE)):
            t = i / RATE
            if d + i < len(buf):
                glisse = f * (1 + .5 * math.exp(-t / .008))
                buf[d + i] += force * amp * min(1, t / .002) * math.exp(-t / decay) * math.sin(2 * math.pi * glisse * t)
    bas, haut, decay, amp = sol["grain"]
    for i, v in enumerate(bande(int(decay * 6 * RATE), bas, haut, rng)):
        t = i / RATE
        if d + i < len(buf):
            buf[d + i] += force * amp * 2.2 * min(1, t / .004) * math.exp(-t / decay) * v
    for _ in range(sol["brins"]):
        at = d + int(rng.uniform(0, decay * 2.2) * RATE)
        court = rng.uniform(.003, .009)
        g = force * amp * rng.uniform(.5, 1.6)
        for i, v in enumerate(bande(int(court * 5 * RATE), bas * 1.3, haut * 1.2, rng)):
            if at + i < len(buf):
                buf[at + i] += g * math.exp(-i / RATE / court) * v


def main():
    for nom, sol in SOLS.items():
        for n in range(1, 5):
            rng = random.Random(f"{nom}{n}")
            buf = [0.0] * int(.45 * RATE)
            pose(buf, .005, sol, 1.0, rng)
            pose(buf, .005 + sol["pointe"] * rng.uniform(.85, 1.2), sol, rng.uniform(.4, .6), rng)
            crete = max(abs(v) for v in buf)
            fin = int(.03 * RATE)
            for i in range(fin):
                buf[-1 - i] *= i / fin
            with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
                with wave.open(tmp.name, "wb") as w:
                    w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
                    w.writeframes(b"".join(struct.pack("<h", int(v / crete * 22000)) for v in buf))
                subprocess.run(["oggenc", "-Q", "-q", "4", "-s", str(n), "-o", str(OUT / f"pas_{nom}_{n}.ogg"), tmp.name],
                               check=True)
        print("pas", nom)


if __name__ == "__main__":
    main()
