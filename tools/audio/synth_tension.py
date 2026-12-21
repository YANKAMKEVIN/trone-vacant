"""Couche de tension de la discrétion 2D, synthétisée sans crédit : un bourdon grave dissonant
(seconde mineure sur la tonique), un cœur qui bat (« lub-dub », 24 battements en 22 s), un cristal
aigu qui bat sur deux fréquences voisines et de longs frottements de métal. Tout est circulaire
(fréquences multiples de 1/durée, événements ramenés au début, réverbération circulaire) : aucune
couture. Elle se joue **par-dessus** la musique du lieu, en volume montant avec les gardes
(`TensionLayer2D`, `data/audio/tension.json`)."""
from __future__ import annotations

import numpy as np

from synth_base import RATE, TWO_PI, band, noise_hit, ping, put, quantize, reverb, rng, shape_filter, slow, time

DUREE = 22.0
BATTEMENTS = 24  # 65,5 battements par minute : un cœur qui s'accélère à peine, sans couper la boucle


def _rms_norm(x: np.ndarray, rms: float) -> np.ndarray:
    return x * (rms / (np.sqrt(np.mean(x ** 2)) + 1e-12))


def _peak(x: np.ndarray, peak: float) -> np.ndarray:
    return x * (peak / (np.max(np.abs(x)) + 1e-12))


def tension_discretion(dur: float = DUREE) -> np.ndarray:
    r = rng("tension_discretion")
    n = int(dur * RATE)
    t = time(n)
    drone = np.zeros(n)
    for freq, amp in ((55.0, 1.0), (58.27, .7), (82.4, .35), (110.0, .25), (116.5, .2)):  # seconde mineure : malaise
        swell = 1 + .35 * np.sin(TWO_PI * quantize(.09 + freq / 2000, dur) * t + r.uniform(0, 6.28))
        drone += amp * swell * np.sin(TWO_PI * quantize(freq, dur) * t + r.uniform(0, 6.28))
    drone += _rms_norm(band(n, 40, 220, r) * slow(n, r, .12, .5), .12)
    beat = dur / BATTEMENTS
    heart = np.zeros(n)
    for k in range(BATTEMENTS):
        at = k * beat
        put(heart, ping(.5, 52, .11, 1.0, glide=.45, glide_tau=.04), at, True)  # lub
        put(heart, noise_hit(.08, 60, 260, .02, .25, r), at, True)
        put(heart, ping(.4, 46, .09, .6, glide=.4, glide_tau=.04), at + .27, True)  # dub
    heart = reverb(shape_filter(heart, 0, 400), r, 1.2, .25, circular=True)
    crystal = np.zeros(n)
    for f in (1318.5, 1396.9, 2093.0, 2217.5):  # deux paires à un demi-ton : le cristal bat
        tremolo = .5 + .5 * np.sin(TWO_PI * quantize(.18 + f / 9000, dur) * t + r.uniform(0, 6.28))
        crystal += tremolo * np.sin(TWO_PI * quantize(f, dur) * t + r.uniform(0, 6.28))
    crystal *= .5 + .5 * np.sin(TWO_PI * 2 / dur * t - 1.2)  # deux houles par boucle
    scrapes = np.zeros(n)
    for at, d in ((3.1, 3.6), (11.4, 4.2), (17.6, 3.4)):  # métal frotté, lentement
        m = int(d * RATE)
        tt = time(m)
        sweep = shape_filter(r.standard_normal(m), 900, 2600) * np.sin(np.pi * tt / d) ** 2
        put(scrapes, sweep / (np.max(np.abs(sweep)) + 1e-12), at, True)
    scrapes = reverb(scrapes, r, 2.4, .4, circular=True)
    mix = _rms_norm(drone, .45) + _peak(heart, .9) + _rms_norm(crystal, .04) + _peak(scrapes, .1)
    return shape_filter(mix, 30, 9000)

