"""Cinq ambiances en boucle, synthétisées sans crédit : foule de bataille, cachot, nuit du palais,
bourdonnement ancien, treuil et chaîne. Tout est circulaire (bruit périodique, événements posés avec
retour au début, réverbération circulaire) : aucune couture, aucun fondu (`synthese_manquants.py`)."""
from __future__ import annotations

import numpy as np

from synth_base import (RATE, TWO_PI, band, decay, noise_hit, ping, put, quantize, reverb, rng, shape_filter,
                        slow, time)


def _rms_norm(x: np.ndarray, rms: float) -> np.ndarray:
    return x * (rms / (np.sqrt(np.mean(x ** 2)) + 1e-12))


def _peak(x: np.ndarray, peak: float) -> np.ndarray:
    """Couche d'événements (gouttes, crans, tambours) : réglée sur sa crête, pas sur son RMS (creux entre les coups)."""
    return x * (peak / (np.max(np.abs(x)) + 1e-12))


def _voice(dur: float, f0: float, r) -> np.ndarray:
    """Cri lointain : voyelle (harmoniques passées dans deux formants) dont la hauteur glisse."""
    n = int(dur * RATE)
    t = time(n)
    f = f0 * (1 + r.uniform(-.25, .25) * np.sin(np.pi * t / dur))
    phi = TWO_PI * np.cumsum(f) / RATE
    src = sum(np.sin(k * phi) / k for k in range(1, 16))
    v = shape_filter(src, 600, 900) + .6 * shape_filter(src, 1000, 1500)
    return v * np.sin(np.pi * t / dur) ** 2 / (np.max(np.abs(v)) + 1e-12)


def foule_bataille(dur: float = 30.0) -> np.ndarray:
    r = rng("foule_bataille")
    n = int(dur * RATE)
    wind = band(n, 60, 500, r) * slow(n, r, .3, .5) + .3 * band(n, 500, 1800, r) * slow(n, r, .2, .6)
    crowd = band(n, 250, 1400, r) * np.clip(slow(n, r, .25, .7), .2, None)
    shouts = np.zeros(n)
    for _ in range(14):
        d = r.uniform(.4, .9)
        put(shouts, r.uniform(.15, .4) * _voice(d, r.uniform(140, 230), r), r.uniform(0, dur), True)
    clash = np.zeros(n)
    for _ in range(16):
        base = r.uniform(1200, 2600)
        at = r.uniform(0, dur)
        put(clash, ping(.6, base, r.uniform(.05, .15), .4), at, True)
        put(clash, ping(.6, base * 2.76, .05, .2), at, True)
        put(clash, noise_hit(.02, 2000, 8000, .004, .5, r), at, True)
    far = reverb(shape_filter(shouts + clash, 0, 3500), r, 2.2, .3, circular=True)
    drums = np.zeros(n)
    beat = dur / 36  # 72 pulsations : les tambours retombent sur la boucle
    for k in range(36):
        accent = (1.0, .35, .65, .35)[k % 4]
        put(drums, ping(.9, 68, .22, accent, glide=.5, glide_tau=.03), k * beat, True)
        put(drums, noise_hit(.15, 150, 600, .03, .3 * accent, r), k * beat, True)
    drums = reverb(shape_filter(drums, 0, 600), r, 1.8, .35, circular=True)  # lointains : sourds
    mix = _rms_norm(wind, .5) + _rms_norm(crowd, .35) + _peak(far, .5) + _peak(drums, .9)
    return shape_filter(mix, 30, 5000)


def cachot(dur: float = 30.0) -> np.ndarray:
    r = rng("cachot")
    n = int(dur * RATE)
    rumble = _rms_norm(band(n, 30, 160, r) * slow(n, r, .1, .4), .4)
    air = _rms_norm(band(n, 2000, 5500, r) * slow(n, r, .15, .5), .03)
    drips = np.zeros(n)
    at = 1.3
    while at < dur - 1.0:  # gouttes à intervalles irréguliers (lentes)
        f = r.uniform(900, 2200)
        put(drips, ping(.25, f, .035, r.uniform(.4, 1.0), glide=.35, glide_tau=.02), at, True)
        put(drips, ping(.1, r.uniform(250, 380), .02, .3), at - .004, True)
        at += r.uniform(1.4, 4.2)
    clinks = np.zeros(n)
    for at in (6.2, 15.8, 24.1):  # chaîne qui bouge, très loin
        for k, off in enumerate((0, .09, .21)):
            base = r.uniform(2200, 2800)
            put(clinks, ping(.4, base, .04, .5 * .6 ** k), at + off, True)
            put(clinks, ping(.4, base * 2.9, .03, .25 * .6 ** k), at + off, True)
    wet = reverb(drips + clinks, r, 2.8, .55, circular=True)
    return rumble + air + _peak(wet, .6)


def nuit_palais(dur: float = 30.0) -> np.ndarray:
    r = rng("nuit_palais")
    n = int(dur * RATE)
    air = _rms_norm(band(n, 40, 300, r) * slow(n, r, .12, .5), .35)
    air += _rms_norm(band(n, 300, 1200, r) * slow(n, r, .1, .6), .06)
    t = time(n)
    hum = (np.sin(TWO_PI * quantize(110, dur) * t) + .6 * np.sin(TWO_PI * quantize(165.05, dur) * t + 1)) \
        * (.75 + .25 * np.sin(TWO_PI * quantize(.2, dur) * t))
    steps = np.zeros(n)
    for start, count in ((4.0, 5), (19.0, 4)):  # une garde qui passe au loin : elle approche, puis s'éloigne
        for k in range(count):
            g = np.sin(np.pi * (k + .5) / count)
            at = start + k * .62 * r.uniform(.97, 1.03)
            put(steps, g * ping(.3, 90 * r.uniform(.95, 1.05), .04, 1.0, glide=.5, glide_tau=.008), at, True)
            put(steps, g * noise_hit(.1, 300, 1500, .03, .5, r), at, True)
    steps = reverb(shape_filter(steps, 0, 900), r, 2.0, .4, circular=True)
    return air + _rms_norm(hum, .03) + _peak(steps, .12)


def hum_ancien(dur: float = 20.0) -> np.ndarray:
    r = rng("hum_ancien")
    n = int(dur * RATE)
    t = time(n)
    out = np.zeros(n)
    base = quantize(110, dur)
    out += .5 * np.sin(TWO_PI * quantize(55, dur) * t)
    for k, (ratio, amp) in enumerate(((1, 1.0), (2, .5), (3.01, .3), (4.98, .18), (7.03, .12), (8.02, .08),
                                      (12.04, .05), (16.07, .03))):
        pulse = 1 + .3 * np.sin(TWO_PI * (k % 4 + 1) / dur * t + r.uniform(0, 6.28))  # pulsations lentes
        out += amp * pulse * np.sin(TWO_PI * quantize(base * ratio, dur) * t + r.uniform(0, 6.28))
    for f in (880, 1320, 1760, 2640, 3520):  # cristal : deux fréquences voisines qui battent
        for df in (0, 3 / dur):
            tremolo = .6 + .4 * np.sin(TWO_PI * quantize(.4 + f / 4000, dur) * t + r.uniform(0, 6.28))
            out += .03 * tremolo * np.sin(TWO_PI * (quantize(f, dur) + df) * t + r.uniform(0, 6.28))
    out += _rms_norm(band(n, 2500, 7000, r) * slow(n, r, .3, .5), .01)
    return out


def chaine_treuil(dur: float = 20.0) -> np.ndarray:
    r = rng("chaine_treuil")
    n = int(dur * RATE)
    river = _rms_norm(band(n, 150, 1800, r) * slow(n, r, .2, .2), .3)
    river += _rms_norm(band(n, 400, 1200, r) * (.7 + .3 * band(n, 0, 12, r)), .12)  # gargouillis
    ratchet = np.zeros(n)
    for k in range(40):  # un cran toutes les demi-secondes
        at = k * .5 + r.uniform(-.004, .004)
        put(ratchet, noise_hit(.03, 1500, 6000, .003, .5, r), at, True)
        put(ratchet, ping(.1, 1900 * r.uniform(.97, 1.03), .015, .3), at, True)
        put(ratchet, noise_hit(.02, 2000, 7000, .002, .35, r), at + .02, True)  # la dent suivante
        if k % 4 == 0:
            put(ratchet, ping(.3, 120, .03, .6, glide=.4, glide_tau=.01), at, True)  # le bâti
    creaks = np.zeros(n)
    for at in (1.5, 6.2, 10.4, 14.7, 18.0):  # la chaîne grince sous la tension
        d = r.uniform(.9, 1.6)
        m = int(d * RATE)
        tt = time(m)
        f = 160 + 70 * tt / d
        saw = 2 * ((np.cumsum(f) / RATE) % 1.0) - 1
        body = shape_filter(saw, 300, 2200) * (1 + .6 * np.sin(TWO_PI * 14 * tt))
        squeal = np.sin(TWO_PI * np.cumsum(1100 + 150 * tt / d) / RATE) * .25
        put(creaks, np.sin(np.pi * tt / d) ** 2 * (body / (np.max(np.abs(body)) + 1e-12) + squeal), at, True)
    return river + reverb(_peak(ratchet, 1.0) + _peak(creaks, .5), r, .6, .15, circular=True)


AMBIANCES = {"amb_foule_bataille": (foule_bataille, 30.0), "amb_cachot": (cachot, 30.0),
             "amb_nuit_palais": (nuit_palais, 30.0), "amb_hum_ancien": (hum_ancien, 20.0),
             "amb_chaine_treuil": (chaine_treuil, 20.0)}
