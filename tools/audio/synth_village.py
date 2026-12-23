#!/usr/bin/env python3
"""Sons du village des Savanes, synthétisés sans crédit : pilon, marché, clarines, filet d'eau du puits,
bourdon des cristaux, ailes du voilier.

    python3 tools/audio/synth_village.py      # écrit assets/audio/sons/monde/village_*.ogg

Boucles circulaires (synth_base.py) : la fin retombe sur le début. Voix sans mots : aucune langue réelle."""
import os

import numpy as np

from synth_ambiances import _voice
from synth_base import (RATE, ROOT, TWO_PI, band, decay, noise_hit, peak_norm, ping, put, quantize, reverb, rng, shape_filter, slow,
                        time, write_ogg)

OUT = os.path.join(ROOT, "assets/audio/sons/monde")


def pestles(dur=9.6):
    """Deux femmes pilent le mil : deux pilons qui se répondent, un peu irréguliers."""
    r, n = rng("pilon"), int(dur * RATE)
    out = np.zeros(n)
    beat = dur / 16
    for k in range(16):
        deep = k % 2 == 0
        at = k * beat + r.uniform(-.018, .018)
        amp = r.uniform(.8, 1.0) * (1 if deep else .72)
        put(out, ping(.5, 92 if deep else 118, .085, amp, glide=.7, glide_tau=.012), at, True)
        put(out, ping(.25, 310 if deep else 392, .03, .3 * amp), at, True)
        put(out, noise_hit(.12, 250, 2600, .018, .5 * amp, r), at, True)
        put(out, noise_hit(.16, 2500, 7000, .05, .10 * amp, r), at + .03, True)
    return reverb(shape_filter(out, 50, 6500), r, .8, .10, circular=True)


def market(dur=18.0):
    """Voix du marché : appels, réponses, rires brefs, toile qui claque."""
    r, n = rng("marche"), int(dur * RATE)
    out = np.zeros(n)
    for _ in range(46):
        long = r.uniform(.14, .42)
        f0 = r.choice([118, 132, 175, 205, 232]) * r.uniform(.94, 1.06)
        at = r.uniform(0, dur)
        for s in range(r.integers(1, 4)):
            put(out, r.uniform(.25, .8) * _voice(long * r.uniform(.6, 1), f0 * r.uniform(.9, 1.15), r), at + s * long * .95, True)
    murmur = band(n, 220, 1300, r) * np.clip(slow(n, r, 2.2, .8), .1, None) * .10
    for _ in range(5):
        put(out, noise_hit(.3, 120, 1500, .07, .22, r), r.uniform(0, dur), True)
    return reverb(shape_filter(out + murmur, 140, 4200), r, .9, .16, circular=True)


def bells(dur=12.0):
    """Clarines de zébus : tôle battue, deux cloches, coups groupés."""
    r, n = rng("clarines"), int(dur * RATE)
    out = np.zeros(n)
    for base, count in ((612, 9), (775, 7)):
        for _ in range(count):
            at = r.uniform(0, dur)
            for s in range(r.integers(1, 4)):
                amp = r.uniform(.35, 1.0)
                for ratio, tau, a in ((1, .32, 1), (1.52, .2, .55), (2.41, .12, .4), (3.63, .06, .25)):
                    put(out, ping(.9, base * ratio * r.uniform(.997, 1.003), tau, a * amp), at + s * r.uniform(.18, .34), True)
                put(out, noise_hit(.02, 1500, 6000, .004, .3 * amp, r), at, True)
    return reverb(out, r, 1.2, .12, circular=True)


def trickle(dur=10.0):
    """Filet d'eau qui monte et retombe dans la vasque : gouttes chantantes sur un fond très doux."""
    r, n = rng("puits"), int(dur * RATE)
    out = band(n, 900, 6500, r) * slow(n, r, 3.0, .4) * .05
    for _ in range(210):
        f = r.uniform(520, 2100)
        put(out, ping(.12, f, r.uniform(.012, .035), r.uniform(.08, .5), glide=-r.uniform(.15, .4), glide_tau=.02), r.uniform(0, dur), True)
    return reverb(shape_filter(out, 300, 8000), r, 1.0, .2, circular=True)


def crystal_hum(dur=16.0):
    """Bourdon des cristaux du vent : quinte et octave de verre, qui respire."""
    r, n = rng("cristal"), int(dur * RATE)
    t, out = time(n), np.zeros(n)
    for freq, amp in ((110, 1.0), (164.8, .6), (220, .5), (329.6, .22), (440, .16), (659.3, .08), (880, .05)):
        for shift in (-.12, .12):
            f = quantize(freq + shift, dur)
            sway = 1 + .45 * np.sin(TWO_PI * quantize(.13 + .05 * r.random(), dur) * t + r.uniform(0, 6))
            out += amp * .5 * sway * np.sin(TWO_PI * f * t + r.uniform(0, 6))
    air = band(n, 2500, 7000, r) * slow(n, r, .25, .8) * .04
    return reverb(out * .5 + air, r, 2.5, .10, circular=True)


def wings(dur=2.6):
    """Envol du voilier : quatre grands battements, puis l'air qui file."""
    r, n = rng("voilier"), int(dur * RATE)
    out = np.zeros(n)
    for k in range(5):
        m = int(.34 * RATE)
        whoosh = band(m, 90, 900, r) * np.sin(np.pi * np.arange(m) / m) ** 1.6
        put(out, whoosh * (1 - .13 * k), .02 + .42 * k)
        put(out, noise_hit(.10, 700, 3200, .025, .16 * (1 - .15 * k), r), .16 + .42 * k)
    t = time(n)
    for at, f in ((.55, 640), (.95, 720)):
        call = np.sin(TWO_PI * np.cumsum(f * (1 + .16 * np.sin(np.pi * np.clip((t - at) / .3, 0, 1)))) / RATE)
        out += .16 * call * np.sin(np.pi * np.clip((t - at) / .3, 0, 1)) ** 2 * (1 + .5 * np.sin(TWO_PI * 38 * t))
    return reverb(out, r, 1.0, .10) * np.minimum(1, (dur - t) / .4)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for name, make in (("village_pilon", pestles), ("village_marche", market), ("village_clarines", bells), ("village_puits", trickle), ("village_cristal", crystal_hum), ("village_voilier", wings)):
        write_ogg(peak_norm(make(), -4.0)[:, None], os.path.join(OUT, name + ".ogg"))
        print(name)
