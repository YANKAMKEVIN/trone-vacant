#!/usr/bin/env python3
"""Couches musicales de la région des Savanes, synthétisées sans crédit : village, danger, réveil.

    python3 tools/audio/synth_region.py      # écrit assets/audio/sons/monde/region_*.ogg

Accordées sur les deux musiques de la région (la mineur, 122,67 battements par minute, 96 et 64 temps) :
chaque couche dure 32 temps, elle tombe juste avec l'une comme avec l'autre. [RegionScore] les mélange."""
import os

import numpy as np

from synth_base import RATE, ROOT, TWO_PI, band, noise_hit, peak_norm, ping, put, reverb, rng, shape_filter, slow, time, write_ogg

OUT = os.path.join(ROOT, "assets/audio/sons/monde")
BEAT = 46.956553 / 96
DUR = 32 * BEAT
PENTA = [220.0, 261.63, 293.66, 329.63, 392.0, 440.0, 523.25, 587.33, 659.26]  # la mineur à cinq notes


def pluck(f, amp, long=.9):
    """Corde de kora : attaque claire, corps court."""
    n = int(long * RATE)
    t = np.arange(n) / RATE
    out = sum(a * np.sin(TWO_PI * f * k * t) * np.exp(-t / (long * .34 / k ** .7)) for k, a in ((1, 1), (2, .5), (3, .26), (4, .12), (6, .05)))
    return amp * out * np.minimum(1, t / .002)


def village():
    """Tambour à main, calebasse à graines et petite kora : la place habitée."""
    r, n = rng("region_village"), int(DUR * RATE)
    out = np.zeros(n)
    tune = [0, None, 3, None, 4, 3, None, 1, 2, None, 3, 0, None, 1, None, None]
    for bar in range(8):
        for s in range(8):
            at = (bar * 4 + s / 2) * BEAT + r.uniform(-.008, .008)
            if s in (0, 3, 6):
                put(out, ping(.35, 104 if s == 0 else 148, .07, .55 if s == 0 else .34, glide=.6, glide_tau=.012), at, True)
            if s in (2, 5, 7):
                put(out, noise_hit(.07, 900, 3600, .014, .22, r), at, True)
            put(out, noise_hit(.06, 4200, 9000, .018, .07 if s % 2 else .11, r), at, True)
            note = tune[(bar % 2) * 8 + s]
            if note is not None and (bar not in (3, 7) or s < 4):
                put(out, pluck(PENTA[note + (1 if bar > 4 and note < 7 else 0)], r.uniform(.22, .32)), at, True)
    return reverb(shape_filter(out, 70, 9000), r, .9, .14, circular=True)


def danger():
    """Tambour grave et corde frottée sur la et mi : quelque chose guette."""
    r, n = rng("region_danger"), int(DUR * RATE)
    t = time(n)
    out = np.zeros(n)
    for b in range(0, 32, 4):
        for off, amp in ((0, .9), (.5, .55), (2.5, .4)):
            put(out, ping(.9, 58, .2, amp, glide=.8, glide_tau=.03), (b + off) * BEAT, True)
            put(out, noise_hit(.1, 80, 500, .03, .2 * amp, r), (b + off) * BEAT, True)
    swell = .5 + .5 * np.sin(TWO_PI * t / DUR * 4 - np.pi / 2)
    tone = lambda f: np.sin(TWO_PI * np.round(f * DUR) / DUR * t)
    bow = sum(tone(110 * k) * a for k, a in ((1, .5), (2, .3), (3, .2), (4, .1))) + .5 * sum(tone(164.81 * k) * a for k, a in ((1, .5), (2, .25), (3, .12)))
    return reverb(shape_filter(out + .22 * swell * bow, 40, 3800), r, 1.4, .16, circular=True)


def awake():
    """Retour des cristaux : la kora monte, des verres chantent, le tambour repart."""
    r, n = rng("region_reveil"), int(DUR * RATE)
    t = time(n)
    out = np.zeros(n)
    for b in range(64):
        step = (b * 3 + b // 8) % len(PENTA)
        put(out, pluck(PENTA[step] * (2 if b % 4 == 3 else 1), r.uniform(.2, .34), 1.2), b * BEAT / 2, True)
        if b % 4 == 0:
            put(out, ping(.5, 98, .09, .42, glide=.6, glide_tau=.014), b * BEAT / 2, True)
    glass = sum(a * np.sin(TWO_PI * np.round(f * DUR) / DUR * t) * (.6 + .4 * np.sin(TWO_PI * k * t / DUR)) for f, a, k in ((880, .10, 3), (1318.5, .07, 5), (1760, .04, 7)))
    return reverb(shape_filter(out + glass, 80, 10000), r, 2.0, .24, circular=True)


for name, make in (("village", village), ("danger", danger), ("reveil", awake)):
    path = os.path.join(OUT, f"region_{name}.ogg")
    write_ogg(peak_norm(make(), -4.0)[:, None], path)
    print(name, os.path.getsize(path) // 1024, "Ko")
