"""Briques des musiques de région : notation, accords, motifs d'accompagnement, projet à sections.

Chaque région a un projet KH Music Pro avec deux sections entre repères, « jour » et « nuit » :
l'export V38 « chaque section entre repères » + « boucle pour jeu vidéo » en fait deux boucles.
Unité d'écriture : la croche (2 pas). Mesure : 12 croches (12/8 ou 6/4) ou 8 (4/4).
"""
from __future__ import annotations

from dataclasses import dataclass, field

from harmonie import Humain
from khm import Track, project

E = 2  # une croche en pas
NAMES = {"c": 0, "d": 2, "e": 4, "f": 5, "g": 7, "a": 9, "b": 11}
QUALITIES = {"": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 7, 10), "m7": (0, 3, 7, 10),
             "maj7": (0, 4, 7, 11), "sus": (0, 5, 7), "sus2": (0, 2, 7), "5": (0, 7, 12)}
# Cloche du 12/8 (motif standard d'Afrique de l'Ouest), en croches.
BELL = (0, 2, 4, 5, 7, 9, 11)


def pitch(name: str) -> int:
    """« c#5 », « bb3 », « f4 » → hauteur MIDI (do4 = 60)."""
    n = NAMES[name[0]]
    rest = name[1:]
    while rest and rest[0] in "#b" and not rest[0].isdigit():
        n += 1 if rest[0] == "#" else -1
        rest = rest[1:]
    return n + 12 * (int(rest) + 1)


def tune(text: str) -> list[tuple[int | None, float]]:
    """« a4.3 d5.3 -.6 » → [(hauteur ou None, durée en croches)…]."""
    out = []
    for tok in text.split():
        name, dur = tok.rsplit(".", 1)
        out.append((None if name == "-" else pitch(name), float(dur)))
    return out


def chord(name: str) -> tuple[list[int], int]:
    """« Bbm7 », « F#/E » → (sons de l'accord à partir de l'octave 3, basse à l'octave 2)."""
    name, _, over = name.partition("/")
    root = NAMES[name[0].lower()]
    q = name[1:]
    if q[:1] in ("#", "b"):
        root += 1 if q[0] == "#" else -1
        q = q[1:]
    root %= 12
    tones = [48 + root + i for i in QUALITIES[q]]
    bass = 36 + (pitch(over.lower() + "2") % 12 if over else root)
    return tones, bass


@dataclass
class Piece:
    """Un morceau de région : tempo, mesure, et la suite des sections écrites l'une après l'autre."""
    name: str
    bpm: float
    sig: int = 12
    den: int = 8
    seed: int = 1
    tracks: dict = field(default_factory=dict)
    markers: list = field(default_factory=list)
    cursor: int = 0
    h: Humain = None

    def __post_init__(self):
        self.h = Humain(self.seed)

    @property
    def units(self) -> int:
        """Croches par mesure."""
        return self.sig * 8 // self.den

    @property
    def bar(self) -> int:
        return self.units * E

    def track(self, key: str, name: str, preset: str = "", kit: str = "", **fx) -> Track:
        if key not in self.tracks:
            self.tracks[key] = Track(name, preset, kit=kit, fx=fx)
        return self.tracks[key]

    def section(self, name: str, prog: list[str]) -> "Section":
        sec = Section(self, name, self.cursor, [chord(c) for c in prog])
        self.markers.append({"s": self.cursor, "name": name})
        self.cursor += len(prog) * self.bar
        return sec

    def build(self) -> dict:
        # Une note ne déborde jamais sur la section suivante : chaque section est rendue à part.
        ends = [m["s"] for m in self.markers[1:]] + [self.cursor]
        for t in self.tracks.values():
            t.notes = [(p, s, min(ln, next(e for e in ends if e > s) - s), v) for p, s, ln, v in t.notes]
        tracks = [t for t in self.tracks.values() if t.notes or t.hits]
        return project(self.name, self.bpm, self.sig, self.den, self.cursor, tracks, loop_bars=0,
                       rev_size=3.0, markers=self.markers,
                       exp={"range": "marks", "fmt": "ogg", "game": True, "rate": 44100})


@dataclass
class Section:
    piece: Piece
    name: str
    start: int
    prog: list

    def at(self, bar: int, unit: float = 0) -> float:
        return self.start + bar * self.piece.bar + unit * E

    def bars(self, first: int = 0, last: int | None = None):
        last = len(self.prog) if last is None else last
        for b in range(first, last):
            yield b, self.prog[b][0], self.prog[b][1]

    def melody(self, track: Track, text: str, bar: int = 0, vel: float = 0.6, octave: int = 0,
               legato: float = 0.97) -> None:
        """Écrit une mélodie à partir de la mesure [bar] ; vérifie qu'elle tombe en fin de mesure."""
        h = self.piece.h
        s = self.at(bar)
        for p, dur in tune(text):
            if p is not None:
                track.note(p + 12 * octave, s, dur * E * legato, h.v(vel))
            s += dur * E
        if (s - self.start) % self.piece.bar:
            raise ValueError(f"{self.piece.name}/{self.name} : mélodie hors mesure ({text[:30]}…)")

    def pattern(self, track: Track, cells, first: int = 0, last: int | None = None, vel: float = 0.5,
                base: int = 12, length: float = 1.6, accent: float = 0.1, every: int = 3) -> None:
        """Motif répété sur les accords : `cells` = [(degré, octave) ou None] par croche."""
        h = self.piece.h
        for b, tones, _ in self.bars(first, last):
            for i in range(self.piece.units):
                cell = cells[i % len(cells)]
                if cell is None:
                    continue
                deg, octv = cell
                p = tones[deg % len(tones)] + base + 12 * (octv + deg // len(tones))
                track.note(p, self.at(b, i), length * E, h.v(vel + (accent if i % every == 0 else 0)))

    def pad(self, track: Track, first: int = 0, last: int | None = None, vel: float = 0.4,
            low: int = 57, every: int = 1) -> None:
        """Accords tenus au-dessus de `low` (cordes, chœur), une note par son, `every` mesures."""
        h = self.piece.h
        for b, tones, _ in self.bars(first, last):
            if (b - first) % every:
                continue
            span = min(every, (len(self.prog) if last is None else last) - b) * self.piece.bar
            for t in tones[:3]:
                while t < low:
                    t += 12
                track.note(t, self.at(b), span - 0.5, h.v(vel, 0.03))

    def bass(self, track: Track, hits=((0, 6),), first: int = 0, last: int | None = None,
             vel: float = 0.55, octave: int = 0, fifth: bool = False) -> None:
        """Basse : (croche, durée) ; avec `fifth`, la deuxième frappe joue la quinte."""
        h = self.piece.h
        for b, _, root in self.bars(first, last):
            for k, (u, d) in enumerate(hits):
                p = root + 12 * octave + (7 if fifth and k % 2 else 0)
                track.note(p, self.at(b, u), d * E * 0.95, h.v(vel, 0.04))

    def drums(self, track: Track, hits, first: int = 0, last: int | None = None, fill: dict | None = None,
              every_fill: int = 4) -> None:
        """Batterie : `hits` = {pad: [(croche, vélocité)…]} chaque mesure ; `fill` en fin de phrase."""
        h = self.piece.h
        for b, _, _ in self.bars(first, last):
            use = dict(hits)
            if fill and (b - first) % every_fill == every_fill - 1:
                use.update(fill)
            for pad, cells in use.items():
                for u, v in cells:
                    track.hit(pad, int(self.at(b, u)), h.v(v, 0.04))

    def hold(self, track: Track, notes: list[str], bar: int, bars: int, vel: float = 0.4) -> None:
        """Notes tenues (bourdon) sur `bars` mesures."""
        for n in notes:
            track.note(pitch(n), self.at(bar), bars * self.piece.bar - 0.5, self.piece.h.v(vel, 0.03))


# --- Motifs d'accompagnement (une cellule par croche) ---
KORA12 = [(0, 0), (2, 0), (0, 1), (1, 1), (2, 0), (1, 1), (0, 1), (2, 0), (1, 1), (2, 1), (1, 1), (2, 0)]
KORA8 = [(0, 0), (1, 0), (2, 0), (0, 1), (2, 0), (1, 0), (0, 1), (2, 0)]
# Balafon en deux mains qui s'emboîtent : la grave sur les temps, l'aiguë entre eux.
BALAFON_A = [(0, 0), None, (2, 0), (1, 0), None, (2, 0), (0, 0), None, (2, 0), (1, 0), None, (0, 1)]
BALAFON_B = [None, (2, 1), None, None, (0, 2), None, None, (1, 1), None, None, (2, 1), None]
# Mbira : basse qui descend, aigus qui tournent en trois contre deux.
MBIRA = [(0, 0), (2, 1), (1, 1), (2, 0), (0, 2), (1, 1), (1, 0), (2, 1), (0, 1), (2, 0), (1, 2), (0, 1)]
KALIMBA = [(0, 1), None, (2, 1), (1, 1), None, (0, 2), None, (2, 1), None, (1, 1), (2, 0), None]
KALIMBA8 = [(0, 1), (2, 1), None, (1, 1), (0, 2), None, (2, 1), None]
SPARSE = [(0, 1), None, None, (2, 1), None, None, (1, 1), None, None, (0, 2), None, None]

# --- Percussions (kit « percussion » : 0 tumba, 1 conga ouverte, 2 conga étouffée, 4-5 bongos,
# 10 claves, 12 shaker) ---
PERC_12_8 = {10: [(e, 0.42 if e in (0, 7) else 0.32) for e in BELL],
             12: [(e, 0.24 if e % 3 == 0 else 0.16) for e in range(12)],
             0: [(0, 0.62), (9, 0.5)], 1: [(3, 0.5), (6, 0.45)], 2: [(4, 0.34), (10, 0.36)]}
PERC_12_8_DOUX = {0: [(0, 0.5), (6, 0.36)], 2: [(10, 0.24)],
                  12: [(e, 0.14) for e in range(0, 12, 3)]}
PERC_FILL = {4: [(8, 0.42), (10, 0.5)], 5: [(9, 0.46), (11, 0.55)]}
PERC_4_4 = {0: [(0, 0.6), (5, 0.45)], 2: [(2, 0.32), (6, 0.34)],
            12: [(e, 0.22 if e % 2 == 0 else 0.14) for e in range(8)], 10: [(3, 0.3), (6, 0.3)]}
HEART = {0: [(0, 0.48), (2, 0.3)]}
