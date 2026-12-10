"""Écriture de projets KH Music Pro (.khm) : pistes, clips, notes et grilles de batterie.

Le format est celui de KH Music Pro 0.38 (`src/persist.ts`, schéma 1) : un projet s'ouvre dans
l'appli (Fichier > Ouvrir) et s'exporte en WAV avec son bouton Exporter. Unité de temps : le pas
(une double-croche) ; en 12/8, une croche = 2 pas et une mesure = 24 pas.
"""
from __future__ import annotations

import json
from dataclasses import dataclass, field

COLORS = ["#22d3ee", "#a78bfa", "#f472b6", "#34d399", "#fbbf24", "#fb7185", "#60a5fa", "#c084fc"]
# Réglages de base de tout instrument (src/model/presets.ts, SYNTH_BASE).
SYNTH_BASE = {"engine": "sub", "wave": "sawtooth", "wave2": "square", "detune": 8, "mix2": 0.4, "octave": 0,
              "cutoff": 2600, "reso": 2, "envAmt": 0.3, "a": 0.005, "d": 0.2, "s": 0.6, "r": 0.15,
              "pitchEnv": 0, "ratio": 1, "fmAmt": 1.5, "fmDecay": 0.3, "damp": 0.5, "root": 60,
              "hold": False, "touch": 0}
# Instruments enregistrés de l'orchestre VSCO 2 CE (domaine public) et des banques FluidR3 (CC BY 3.0).
# Valeurs : (banque, attaque, relâchement, maintien en boucle).
REAL = {
    "r_ostrings": ("ostrings", 0.03, 0.5, True), "r_ospic": ("ospic", 0.002, 0.15, False),
    "r_opizz": ("opizz", 0.002, 0.35, False), "r_oviolin": ("oviolin", 0.02, 0.35, True),
    "r_ocellos": ("ocellos", 0.03, 0.45, True), "r_obass": ("obass", 0.02, 0.4, True),
    "r_obasspizz": ("obasspizz", 0.002, 0.25, False), "r_oharp": ("oharp", 0.002, 0.9, False),
    "r_otrumpet": ("otrumpet", 0.01, 0.25, True), "r_otrombone": ("otrombone", 0.01, 0.3, True),
    "r_ohorn": ("ohorn", 0.015, 0.35, True), "r_otuba": ("otuba", 0.015, 0.3, True),
    "r_oflute": ("oflute", 0.015, 0.25, True), "r_oclarinet": ("oclarinet", 0.015, 0.25, True),
    "r_obassoon": ("obassoon", 0.015, 0.25, True), "r_otrem": ("otrem", 0.02, 0.45, True),
    "r_obrassstac": ("obrassstac", 0.002, 0.15, False), "r_owindstac": ("owindstac", 0.002, 0.12, False),
    "r_otimpani": ("otimpani", 0.002, 0.8, False), "r_oglock": ("oglock", 0.002, 0.8, False),
    "r_oxylo": ("oxylo", 0.002, 0.4, False), "r_omarimba": ("omarimba", 0.002, 0.6, False),
    "r_obells": ("obells", 0.002, 1.2, False), "r_choir": ("choir", 0.05, 0.5, True),
    "r_ooboe": ("ooboe", 0.015, 0.25, True),
    # V38 : balafon, kalimba, mbira et saxophone ténor enregistrés (VCSL, CC0).
    "r_abalafon": ("abalafon", 0.002, 0.5, False), "r_akalimba": ("akalimba", 0.002, 0.8, False),
    "r_ambira": ("ambira", 0.002, 0.9, False), "r_osaxtenor": ("osaxtenor", 0.012, 0.25, True),
}
FX_DEFAULTS = {"vol": 0.8, "pan": 0, "mute": False, "solo": False, "eqLow": 0, "eqMid": 0, "eqHigh": 0,
               "comp": False, "rev": 0, "dly": 0, "drive": 0, "filter": 0, "duck": 0, "chorus": 0, "trem": 0,
               "crush": 0, "eqMidF": 1000, "compThr": -24, "compRatio": 4, "out": "", "inserts": [],
               "strip": "fixe"}


def synth(preset: str, **over) -> dict:
    """Réglages d'un instrument enregistré, comme le préréglage du même nom dans l'appli."""
    bank, a, r, hold = REAL[preset]
    s = dict(SYNTH_BASE, preset=preset, engine="multi", bank=bank, hold=hold, touch=0,
             cutoff=16000, reso=0.5, envAmt=0, a=a, d=0.2, s=1, r=r)
    s.update(over)
    return s


@dataclass
class Track:
    name: str
    preset: str = ""          # instrument (pistes de notes)
    kit: str = ""             # kit (pistes de batterie) : percussion, studio…
    fx: dict = field(default_factory=dict)
    notes: list = field(default_factory=list)   # [hauteur, pas, longueur, vélocité]
    hits: dict = field(default_factory=dict)    # pad -> {pas: vélocité}
    synth_over: dict = field(default_factory=dict)

    def note(self, pitch: int, step: float, length: float, vel: float = 0.7) -> "Track":
        self.notes.append((pitch, step, length, vel))
        return self

    def chord(self, pitches, step: float, length: float, vel: float = 0.6) -> "Track":
        for p in pitches:
            self.note(p, step, length, vel)
        return self

    def hit(self, pad: int, step: int, vel: float = 0.8) -> "Track":
        self.hits.setdefault(pad, {})[int(step)] = round(max(0.0, min(1.0, vel)), 3)
        return self


def _clip(tr: Track, idx: int, total: int) -> dict:
    clip = {"id": f"c{idx}", "name": tr.name, "start": 0, "len": total, "offset": 0, "patLen": total}
    if tr.kit:
        clip["drums"] = [[tr.hits.get(pad, {}).get(s, 0) for s in range(total)] for pad in range(16)]
    else:
        clip["notes"] = [{"p": int(p), "s": round(s, 4), "l": round(l, 4), "v": round(v, 3)}
                         for p, s, l, v in sorted(tr.notes, key=lambda n: (n[1], n[0]))]
    return clip


def project(name: str, bpm: float, sig: int, den: int, total: int, tracks: list[Track], *,
            loop_bars: int = 0, bar: int = 16, rev_size: float = 2.4, markers=None, key: int = 2,
            exp: dict | None = None) -> dict:
    """Projet complet. `total` = longueur en pas ; `loop_bars` > 0 marque la boucle de jeu ;
    `exp` complète les réglages d'export (V38 : `fmt`, `game`, plage `marks`)."""
    out = []
    for i, tr in enumerate(tracks):
        t = dict(FX_DEFAULTS, id=f"t{i}", name=tr.name, color=COLORS[i % len(COLORS)])
        t.update(tr.fx)
        if tr.kit:
            t.update(type="drums", kit=tr.kit, pads=[None] * 16)
        else:
            t.update(type="synth", synth=synth(tr.preset, **tr.synth_over))
        t["clips"] = [_clip(tr, i, total)]
        t["auto"] = {}
        out.append(t)
    proj = {"schema": 1, "name": name, "bpm": bpm, "swing": 0, "loop": bool(loop_bars), "loopStart": 0,
            "loopLen": loop_bars or 4, "metronome": False, "countIn": False, "master": 0.9, "filter": 0,
            "revSize": rev_size, "dlySteps": 3, "dlyFb": 0.38, "key": key, "scale": "off",
            "markers": markers or [], "mLow": 0, "mMid": 0, "mHigh": 0, "width": 1, "target": 0,
            "notes": "", "punch": False, "buses": [], "tempos": [], "sig": sig, "den": den,
            "liveQ": 0, "liveLen": 2,
            "exp": {"range": "all", "from": 1, "to": 4, "tail": True, "bits": 16, "rate": 48000, **(exp or {})},
            "tracks": out}
    return {"format": "kh-music-pro", "version": 1, "project": proj, "buffers": {}}


def write(path: str, data: dict) -> None:
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
        f.write("\n")
