"""Pas du héros sur cinq sols de plus (eau peu profonde, pierre, métal et scories, boue, sable) :
synthèse maison sans crédit, modèle de `pas_sols.py` (le talon, puis la pointe), quatre variantes
par sol. Écrit assets/audio/sons/monde/pas_<sol>_<n>.ogg (`synthese_manquants.py`)."""
from __future__ import annotations

import numpy as np

from synth_base import RATE, band, decay, fade_end, noise_hit, peak_norm, ping, put, reverb, rng, time

DUREE = 0.5
SOLS = ("eau", "pierre", "metal", "boue", "sable")


def _thump(f: float, tau: float, amp: float, r) -> np.ndarray:
    return ping(tau * 7, f * r.uniform(.93, 1.07), tau, amp, glide=.5, glide_tau=.008)


def _eau(r, force: float) -> np.ndarray:
    buf = np.zeros(int(.5 * RATE))
    put(buf, _thump(85, .05, .6 * force, r), 0)
    n = int(.4 * RATE)
    splash = band(n, 600, 6500, r) * decay(time(n), .06, .012)
    burble = .55 + .45 * (band(n, 0, 40, r) * .5 + .5)  # le clapotis hache le souffle
    put(buf, force * .9 * splash * burble, 0)
    for _ in range(r.integers(4, 8)):  # bulles qui montent
        f = r.uniform(500, 1400)
        t = time(int(.06 * RATE))
        phi = 2 * np.pi * np.cumsum(f * (1 + 1.6 * t / .06)) / RATE
        put(buf, force * r.uniform(.12, .3) * np.exp(-t / .02) * np.sin(phi), r.uniform(.01, .2))
    for _ in range(r.integers(3, 6)):  # gouttes qui retombent
        put(buf, force * ping(.05, r.uniform(2000, 4200), .008, .07), r.uniform(.15, .42))
    return buf


def _pierre(r, force: float) -> np.ndarray:
    buf = np.zeros(int(.5 * RATE))
    put(buf, noise_hit(.04, 1800, 7000, .006, .8 * force, r), 0)
    put(buf, _thump(170, .035, .8 * force, r), 0)
    put(buf, _thump(300, .02, .4 * force, r), 0)
    put(buf, noise_hit(.2, 700, 3000, .03, .25 * force, r), .004)  # grain de la dalle
    put(buf, ping(.5, 1100 * r.uniform(.95, 1.05), .07, .1 * force), 0)  # la pierre qui sonne
    return reverb(buf, r, .3, .14, length=len(buf))


def _metal(r, force: float) -> np.ndarray:
    buf = np.zeros(int(.5 * RATE))
    put(buf, noise_hit(.03, 2500, 9000, .004, .6 * force, r), 0)
    put(buf, _thump(140, .03, .5 * force, r), 0)
    for f, tau, amp in ((560, .09, .5), (1330, .07, .35), (2150, .05, .25), (3380, .035, .18)):
        put(buf, ping(.5, f * r.uniform(.96, 1.04), tau, amp * force), 0)  # caillebotis qui chante
    for _ in range(r.integers(8, 14)):  # scories qui croquent
        put(buf, noise_hit(.02, 2000, 8000, r.uniform(.002, .005), force * r.uniform(.1, .3), r), r.uniform(0, .12))
    return buf


def _boue(r, force: float) -> np.ndarray:
    buf = np.zeros(int(.5 * RATE))
    put(buf, _thump(60, .06, .8 * force, r), 0)
    n = int(.3 * RATE)
    t = time(n)
    env = np.sin(np.pi * np.clip(t / .18, 0, 1)) ** 2
    put(buf, force * .7 * env * band(n, 150, 900, r), 0)
    phi = 2 * np.pi * np.cumsum(140 + 280 * np.clip(t / .15, 0, 1)) / RATE  # succion qui remonte
    put(buf, force * .3 * env * np.sin(phi) * (.7 + .3 * band(n, 0, 60, r)), .01)
    for _ in range(r.integers(3, 6)):  # bulles qui éclatent
        f = r.uniform(250, 600)
        tt = time(int(.05 * RATE))
        phi = 2 * np.pi * np.cumsum(f * (1 + .8 * tt / .05)) / RATE
        put(buf, force * .3 * np.exp(-tt / .02) * np.sin(phi), r.uniform(.12, .35))
    return buf


def _sable(r, force: float) -> np.ndarray:
    buf = np.zeros(int(.5 * RATE))
    put(buf, _thump(100, .03, .25 * force, r), 0)
    put(buf, noise_hit(.4, 1500, 6000, .07, .25 * force, r, .008), 0)  # le chuintement
    for at in np.minimum(r.exponential(.045, 80), .3):  # grains qui roulent
        put(buf, noise_hit(.012, 2500, 9000, .0012, force * r.uniform(.05, .35), r), at)
    return buf


FAB = {"eau": _eau, "pierre": _pierre, "metal": _metal, "boue": _boue, "sable": _sable}
POINTE = {"eau": .1, "pierre": .08, "metal": .075, "boue": .1, "sable": .075}


def pas(sol: str, n: int) -> np.ndarray:
    """Variante n (1 à 4) du pas sur `sol` : le talon puis, un peu après, la pointe plus douce."""
    r = rng("pas", sol, n)
    make = FAB[sol]
    heel = make(r, 1.0)
    toe = make(r, r.uniform(.4, .6))
    buf = np.zeros(len(heel))
    put(buf, heel, 0.005)
    put(buf, toe, .005 + POINTE[sol] * r.uniform(.85, 1.2))
    return peak_norm(fade_end(buf, .03))
