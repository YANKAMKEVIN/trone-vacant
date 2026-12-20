#!/usr/bin/env python3
"""Fait les fichiers son du jeu (OGG Vorbis) à partir des WAV exportés par KH Music Pro.

- Musique en boucle (`--boucle`) : la boucle est lue dans le .khm (mesures `loopLen`, tempo,
  signature). La queue de l'export (réverbération, notes qui sonnent encore) est repliée sur le
  début : la reprise sonne comme si le morceau avait déjà tourné, sans couture.
- Jingle (`--jingle`) : gardé tel quel, silence final retiré.
- Section de musique (`--section`) : le WAV est déjà une boucle, rendue par l'export V38 « chaque
  section entre repères » + « boucle pour jeu vidéo » (`tools/audio/rendre_sections.cjs`) ; sa
  longueur est vérifiée contre la section du .khm (nom après le dernier « _ » du fichier). La nuit
  est visée un peu plus bas que le jour [D].
- Bruitages (`--reperes`) : un fichier par repère de la règle (du repère au suivant), silence
  final retiré, en mono.
Le volume perçu est ramené à la cible (LUFS) par un gain fixe, crête vraie ≤ -1 dBFS.

Usage :
  tools/audio/importer.py --boucle  art/audio/khm/combat.khm  combat.wav  assets/audio/musique/combat.ogg
  tools/audio/importer.py --jingle  art/audio/khm/victoire.khm victoire.wav assets/audio/musique/victoire.ogg
  tools/audio/importer.py --section art/audio/khm/regions/source.khm source_nuit.wav assets/audio/musique/regions/source_nuit.ogg
  tools/audio/importer.py --reperes art/audio/khm/bruitages_combat.khm bruitages_combat.wav assets/audio/sons/
Prérequis : ffmpeg (avec libvorbis) et numpy.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile

import numpy as np

RATE = 44100
TARGETS = {"boucle": -18.0, "jingle": -17.0, "reperes": -20.0, "section": -18.0}  # LUFS [D]
SECTION_TARGETS = {"nuit": -20.0, "combat": -20.0, "phase1": -20.0, "phase2": -20.0, "phase3": -20.0}  # nuit plus calme que le jour ; combats 2 LU sous la musique [D]
SECTION_QUALITY = 4  # Ogg Vorbis q4 (~128 kbit/s) : la musique d'exploration passe sous les ambiances [D]
PEAK_MAX_DB = -1.0
SILENCE_DB = -60.0


def read_wav(path: str) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "2", "-ar", str(RATE), "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32).reshape(-1, 2).copy()


def step_seconds(proj: dict) -> float:
    return 60.0 / proj["bpm"] / 4.0


def bar_steps(proj: dict) -> int:
    return round(proj["sig"] * 16 / (8 if proj.get("den") == 8 else 4))


def fold_loop(x: np.ndarray, loop_len: int) -> np.ndarray:
    """Boucle de `loop_len` échantillons ; ce qui dépasse est ajouté au début, tour après tour."""
    if len(x) < loop_len:
        x = np.concatenate([x, np.zeros((loop_len - len(x), x.shape[1]), dtype=x.dtype)])
    out = x[:loop_len].copy()
    for start in range(loop_len, len(x), loop_len):
        part = x[start:start + loop_len]
        out[:len(part)] += part
    return out


def trim_tail(x: np.ndarray, fade_s: float = 0.03) -> np.ndarray:
    level = np.max(np.abs(x), axis=1)
    loud = np.nonzero(level > 10 ** (SILENCE_DB / 20))[0]
    end = int(loud[-1]) + 1 if len(loud) else 1
    x = x[:end].copy()
    n = min(len(x), int(fade_s * RATE))
    if n > 1:
        x[-n:] *= np.linspace(1.0, 0.0, n)[:, None]
    return x


def measure(x: np.ndarray) -> tuple[float, float]:
    """Volume perçu intégré (LUFS) et crête vraie (dBFS), mesurés par ffmpeg (ebur128)."""
    if len(x) < RATE // 2:  # ebur128 mesure par blocs de 400 ms : un son plus court est complété de silence
        x = np.concatenate([x, np.zeros((RATE // 2 - len(x), x.shape[1]), dtype=x.dtype)])
    with tempfile.NamedTemporaryFile(suffix=".f32") as f:
        f.write(x.astype(np.float32).tobytes())
        f.flush()
        ch = str(x.shape[1])
        err = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-f", "f32le", "-ar", str(RATE), "-ac", ch,
                              "-i", f.name, "-af", "ebur128=peak=true", "-f", "null", "-"],
                             capture_output=True, text=True).stderr
    lufs = float(re.findall(r"I:\s+(-?[\d.]+|-inf) LUFS", err)[-1].replace("-inf", "-70"))
    peak = float(re.findall(r"Peak:\s+(-?[\d.]+|-inf) dBFS", err)[-1].replace("-inf", "-70"))
    return lufs, peak


def normalize(x: np.ndarray, target: float) -> tuple[np.ndarray, float, float]:
    lufs, peak = measure(x)
    gain_db = min(target - lufs, PEAK_MAX_DB - peak)
    y = x * (10 ** (gain_db / 20))
    return y, lufs + gain_db, peak + gain_db


def write_ogg(x: np.ndarray, path: str, quality: int = 5) -> None:
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    ch = str(x.shape[1])
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", ch, "-i", "-",
                    "-c:a", "libvorbis", "-q:a", str(quality), "-map_metadata", "-1", path],
                   input=x.astype(np.float32).tobytes(), check=True)


def section_length(proj: dict, name: str) -> int:
    """Longueur en échantillons de la section `name` (du repère au suivant, ou à la fin)."""
    marks = sorted(proj["markers"], key=lambda m: m["s"])
    end = max(c["start"] + c["len"] for t in proj["tracks"] for c in t["clips"])
    for i, m in enumerate(marks):
        if m["name"] == name:
            to = marks[i + 1]["s"] if i + 1 < len(marks) else end
            return round((to - m["s"]) * step_seconds(proj) * RATE)
    raise KeyError(f"section « {name} » absente du projet")


def import_section(proj: dict, wav: str, out: str) -> str:
    name = os.path.splitext(os.path.basename(wav))[0].rsplit("_", 1)[-1]
    x = read_wav(wav)
    n = section_length(proj, name)
    if abs(len(x) - n) > 2:
        raise ValueError(f"{wav} : {len(x)} échantillons, la section « {name} » en fait {n}")
    x = fold_loop(x, n)
    y, lufs, peak = normalize(x, SECTION_TARGETS.get(name, TARGETS["section"]))
    write_ogg(y, out, quality=SECTION_QUALITY)
    return f"{out} : boucle de {n / RATE:.3f} s, {lufs:.1f} LUFS, crête {peak:.1f} dBFS"


def main(argv: list[str]) -> int:
    if len(argv) != 5 or argv[1] not in ("--boucle", "--jingle", "--reperes", "--section"):
        print(__doc__, file=sys.stderr)
        return 2
    mode, khm, wav, out = argv[1][2:], argv[2], argv[3], argv[4]
    with open(khm, encoding="utf-8") as f:
        proj = json.load(f)["project"]
    if mode == "section":
        print(import_section(proj, wav, out))
        return 0
    x = read_wav(wav)
    if mode == "boucle":
        n = round(proj["loopLen"] * bar_steps(proj) * step_seconds(proj) * RATE)
        y, lufs, peak = normalize(fold_loop(x, n), TARGETS[mode])
        write_ogg(y, out)
        print(f"{out} : boucle de {n / RATE:.3f} s, {lufs:.1f} LUFS, crête {peak:.1f} dBFS")
    elif mode == "jingle":
        y, lufs, peak = normalize(trim_tail(x), TARGETS[mode])
        write_ogg(y, out)
        print(f"{out} : {len(y) / RATE:.2f} s, {lufs:.1f} LUFS, crête {peak:.1f} dBFS")
    else:
        marks = sorted(proj["markers"], key=lambda m: m["s"])
        sec = step_seconds(proj)
        for a, b in zip(marks, marks[1:]):
            seg = x[int(a["s"] * sec * RATE):int(b["s"] * sec * RATE)]
            mono = trim_tail(seg.mean(axis=1, keepdims=True))
            y, lufs, peak = normalize(mono, TARGETS[mode])
            path = os.path.join(out, f"{a['name']}.ogg")
            write_ogg(y, path, quality=4)
            print(f"{path} : {len(y) / RATE:.2f} s, {lufs:.1f} LUFS, crête {peak:.1f} dBFS")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
