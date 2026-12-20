"""Bruitages ponctuels synthétisés : pont-levis, bannière plantée, choc de bouclier, flèche qui
passe, sceau turquoise et or. Sans crédit, sans source extérieure (`synthese_manquants.py`)."""
from __future__ import annotations

import numpy as np

from synth_base import (RATE, TWO_PI, band, decay, fade_end, noise_hit, peak_norm, ping, put, reverb, rng,
                        shape_filter, time)


def pont_levis() -> np.ndarray:
    """4 s : chaînes qui défilent de plus en plus vite, bois qui gémit, puis le choc final."""
    r = rng("pont_levis")
    n = int(4.0 * RATE)
    buf = np.zeros(n)
    t = time(n)
    # gémissement du bois : dents de scie lentes, passées dans une résonance, par à-coups
    f0 = 62 + 30 * (band(n, 0, 2.5, r) * .5 + .5)
    saw = 2 * ((np.cumsum(f0) / RATE) % 1.0) - 1
    creak = shape_filter(saw, 280, 1500, .3)
    patches = np.clip(.4 + .8 * band(n, 0, 2.2, r), 0, 1) * np.sin(np.pi * np.clip(t / 3.05, 0, 1)) ** .6 * (t < 3.05)
    buf += .55 * creak / np.max(np.abs(creak)) * patches
    # chaîne : maillons qui claquent, cadence croissante
    at = .05
    while at < 3.0:
        f = r.uniform(1500, 3400)
        g = r.uniform(.2, .5)
        put(buf, g * ping(.12, f, .018, 1.0), at)
        put(buf, g * .5 * ping(.12, f * 2.76, .012, 1.0), at)
        put(buf, g * noise_hit(.01, 3000, 9000, .003, .8, r), at)
        at += 1.0 / (8 + 12 * at / 3.0) * r.uniform(.7, 1.3)
    # choc : grave qui plonge, claquement de bois, poussière, chaînes qui se détendent
    i = 3.05
    put(buf, ping(1.2, 48, .5, 1.0, glide=.9, glide_tau=.05), i)
    put(buf, noise_hit(.4, 70, 500, .08, .9, r, .002), i)
    put(buf, noise_hit(.1, 800, 5000, .02, .55, r), i)
    for k in range(7):
        put(buf, ping(.3, r.uniform(1400, 3000), .05, .25 * np.exp(-k * .35)), i + .08 + k * r.uniform(.06, .12))
    return peak_norm(fade_end(reverb(buf, r, 1.0, .22, length=n), .08))


def banniere_plantee() -> np.ndarray:
    """1,5 s : la hampe s'enfonce dans la terre, le bois claque, l'étoffe fouette une fois puis frémit."""
    r = rng("banniere")
    n = int(1.5 * RATE)
    buf = np.zeros(n)
    put(buf, ping(.5, 110, .06, .9, glide=.5, glide_tau=.01), .02)
    put(buf, noise_hit(.25, 300, 2500, .07, .8, r, .004), .02)  # la terre qui croque
    put(buf, ping(.6, 380, .12, .35), .03)  # la hampe qui sonne
    t = time(int(1.1 * RATE))
    cloth = band(len(t), 200, 2800, r)
    flutter = 1 + .8 * np.sin(TWO_PI * 17 * t) * np.exp(-t / .35)
    snap = np.exp(-t / .07) + .4 * np.exp(-t / .4) * flutter
    put(buf, .7 * np.minimum(1, t / .004) * snap * cloth, .3)
    return peak_norm(fade_end(reverb(buf, r, .35, .1, length=n), .08))


def coup_bouclier() -> np.ndarray:
    """0,8 s : choc sourd d'un bouclier de bois, la bosse de fer qui cliquette."""
    r = rng("bouclier")
    n = int(.8 * RATE)
    buf = np.zeros(n)
    put(buf, ping(.5, 95, .08, 1.0, glide=.6, glide_tau=.01), 0)
    put(buf, ping(.4, 190, .05, .5), 0)
    put(buf, noise_hit(.06, 400, 3000, .015, .8, r), 0)
    for k, at in enumerate((0.0, .09, .17, .27)):  # la bosse de fer qui sonne et rebondit
        for f, a in ((520, .5), (1180, .35), (2100, .2)):
            put(buf, ping(.4, f * r.uniform(.97, 1.03), .09, a * .7 ** k), at)
    return peak_norm(fade_end(reverb(buf, r, .3, .08, length=n), .08))


def fleche_passe() -> np.ndarray:
    """0,8 s : le sifflement d'une flèche qui frôle (le ton retombe), puis elle plante le bois."""
    r = rng("fleche")
    n = int(.8 * RATE)
    buf = np.zeros(n)
    m = int(.34 * RATE)
    t = time(m)
    env = np.sin(np.pi * np.clip(t / .3, 0, 1)) ** 2
    hiss = band(m, 1500, 6500, r)
    low = band(m, 700, 1800, r)
    mix = hiss * np.clip(1.1 - t / .3, 0, 1) + low * np.clip(t / .3, 0, 1) * .8  # effet Doppler
    put(buf, .55 * env * mix, 0)
    put(buf, ping(.3, 2200, .05, .06, glide=.4, glide_tau=.1), .03)
    at = .32
    put(buf, ping(.3, 150, .04, 1.0, glide=.4, glide_tau=.01), at)
    put(buf, noise_hit(.05, 500, 3500, .01, .6, r), at)
    t2 = time(int(.45 * RATE))
    wobble = 1 + .6 * np.sin(TWO_PI * 22 * t2)  # la hampe qui vibre dans le bois
    put(buf, .3 * np.exp(-t2 / .12) * wobble * np.sin(TWO_PI * 390 * t2), at + .01)
    return peak_norm(fade_end(reverb(buf, r, .25, .06, length=n), .08))


def sort_sceau() -> np.ndarray:
    """1,8 s : un sceau ancien s'éveille, tintements de verre qui montent, puis un doux éclat."""
    r = rng("sceau")
    n = int(1.8 * RATE)
    buf = np.zeros(n)
    notes = (783.99, 987.77, 1174.66, 1567.98, 1975.53)  # sol, si, ré : turquoise et or
    for k, f in enumerate(notes):
        at = .02 + k * .11
        for ratio, a, tau in ((1.0, 1.0, .55), (2.32, .45, .3), (4.25, .22, .18), (6.63, .1, .1)):
            put(buf, ping(1.1, f * ratio, tau, a * (.5 + .12 * k)), at)
    t = time(int(.9 * RATE))
    sweep = np.sin(TWO_PI * np.cumsum(300 + 1500 * (t / .9) ** 2) / RATE)  # la montée
    put(buf, .16 * np.sin(np.pi / 2 * t / .9) ** 2 * sweep, 0)
    m = int(1.2 * RATE)
    tt = time(m)
    shimmer = band(m, 6000, 12000, r) * (.6 + .4 * np.sin(TWO_PI * 9 * tt)) * np.sin(np.pi * np.clip(tt / 1.0, 0, 1)) ** 2
    put(buf, .2 * shimmer, .3)
    burst_at = .7
    put(buf, noise_hit(.5, 300, 2500, .15, .35, r, .02), burst_at)
    put(buf, ping(.8, 220, .25, .35, glide=.6, glide_tau=.1), burst_at)
    put(buf, ping(.9, 1760, .4, .3), burst_at)
    return peak_norm(fade_end(reverb(buf, r, .5, .2, length=n), .3))


SONS = {"pont_levis": pont_levis, "banniere_plantee": banniere_plantee, "coup_bouclier": coup_bouclier,
        "fleche_passe": fleche_passe, "sort_glace_ou_sceau": sort_sceau}
