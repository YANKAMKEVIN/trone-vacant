"""Briques communes de la synthèse maison des sons restants (bruit filtré, résonances, réverbération,
posage d'un son dans un tampon, normalisation). Aucune source extérieure : numpy et ffmpeg seulement.

Les sons qui bouclent sont construits *circulaires* (bruit périodique, événements posés avec
retour au début, réverbération circulaire) : la fin se raccorde au début sans fondu."""
from __future__ import annotations

import os
import sys
import zlib

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importer import RATE, normalize, write_ogg  # noqa: E402,F401

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TWO_PI = 2 * np.pi


def rng(*seed) -> np.random.Generator:
    """Générateur reproductible : graine faite de mots et d'entiers (même son à chaque exécution)."""
    return np.random.default_rng([zlib.crc32(str(s).encode()) for s in seed])


def time(n: int) -> np.ndarray:
    return np.arange(n) / RATE


def shape_filter(x: np.ndarray, lo: float, hi: float, edge: float = 0.25) -> np.ndarray:
    """Passe-bande [lo, hi] Hz dans le domaine fréquentiel (lo <= 0 : passe-bas ; hi >= 22 kHz :
    passe-haut), flancs doux en log. Sans normalisation."""
    n = len(x)
    spec = np.fft.rfft(x)
    f = np.maximum(np.fft.rfftfreq(n, 1 / RATE), 1.0)
    gain = np.ones_like(f)
    if lo > 0:
        gain *= np.where(f >= lo, 1.0, np.exp(-((np.log(f / lo)) / edge) ** 2))
    if hi < RATE / 2:
        gain *= np.where(f <= hi, 1.0, np.exp(-((np.log(f / hi)) / edge) ** 2))
    if lo <= 0:
        gain[0] = 1.0
    return np.fft.irfft(spec * gain, n)


def band(n: int, lo: float, hi: float, r: np.random.Generator, edge: float = 0.25) -> np.ndarray:
    """Bruit périodique limité à [lo, hi] Hz, de crête 1."""
    y = shape_filter(r.standard_normal(n), lo, hi, edge)
    return y / (np.max(np.abs(y)) + 1e-12)


def slow(n: int, r: np.random.Generator, hi_hz: float, depth: float = 0.5) -> np.ndarray:
    """Modulation lente et périodique autour de 1 (de 1 - depth à 1 + depth), pour faire respirer un bruit."""
    m = shape_filter(r.standard_normal(n), 0, hi_hz, 0.4)
    m = m / (np.max(np.abs(m)) + 1e-12)
    return 1.0 + depth * m


def decay(t: np.ndarray, tau: float, attack: float = 0.002) -> np.ndarray:
    """Enveloppe : montée courte puis décroissance exponentielle de constante tau."""
    return np.minimum(1.0, t / max(attack, 1e-6)) * np.exp(-t / tau)


def ping(dur: float, freq: float, tau: float, amp: float = 1.0, glide: float = 0.0,
         glide_tau: float = 0.01, phase: float = 0.0) -> np.ndarray:
    """Sinusoïde amortie ; `glide` > 0 la fait partir plus haut (relatif) et retomber à `freq`."""
    t = time(max(1, int(dur * RATE)))
    f = freq * (1 + glide * np.exp(-t / glide_tau))
    phi = TWO_PI * np.cumsum(f) / RATE + phase
    return amp * decay(t, tau) * np.sin(phi)


def noise_hit(dur: float, lo: float, hi: float, tau: float, amp: float, r: np.random.Generator,
              attack: float = 0.001) -> np.ndarray:
    n = max(8, int(dur * RATE))
    return amp * decay(time(n), tau, attack) * band(n, lo, hi, r)


def put(buf: np.ndarray, x: np.ndarray, at_s: float, circular: bool = False) -> None:
    """Ajoute x dans buf à at_s secondes (coupé en fin de tampon, ou ramené au début si circular)."""
    i = int(round(at_s * RATE))
    if circular:
        buf[(i + np.arange(len(x))) % len(buf)] += x
        return
    if i >= len(buf):
        return
    seg = x[:max(0, len(buf) - i)]
    buf[i:i + len(seg)] += seg


def reverb(x: np.ndarray, r: np.random.Generator, seconds: float, level: float,
           circular: bool = False, length: int | None = None) -> np.ndarray:
    """Queue de salle : bruit qui décroît, convolué. circular : la queue retombe au début (boucles)."""
    n = len(x)
    m = min(int(seconds * RATE), n) if circular else int(seconds * RATE)
    ir = r.standard_normal(m) * np.exp(-np.arange(m) / RATE / (seconds / 6.9)) * level
    ir = shape_filter(ir, 120, 7000, 0.5)
    ir[0] += 1.0
    if circular:
        return np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(ir, n), n)
    size = length or n
    full = np.fft.irfft(np.fft.rfft(x, n + m) * np.fft.rfft(ir, n + m), n + m)
    out = np.zeros(size)
    out[:min(size, len(full))] = full[:size]
    return out


def fade_end(x: np.ndarray, seconds: float = 0.03) -> np.ndarray:
    n = min(len(x), int(seconds * RATE))
    x = x.copy()
    x[-n:] *= np.linspace(1.0, 0.0, n)
    return x


def peak_norm(x: np.ndarray, peak_db: float = -3.0) -> np.ndarray:
    return x * (10 ** (peak_db / 20) / (np.max(np.abs(x)) + 1e-12))


def quantize(freq: float, dur: float) -> float:
    """Fréquence ramenée à un multiple de 1/dur : un nombre entier de périodes tient dans la boucle."""
    return max(1, round(freq * dur)) / dur
