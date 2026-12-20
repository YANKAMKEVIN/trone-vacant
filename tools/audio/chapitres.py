"""Musiques des chapitres 12 à 14 (siège, infiltration, duel, boss, fins, jingle de chapitre).

Même chaîne que les musiques de région (`regional.Piece`, KH Music Pro 0.38+, instruments VSCO 2 CE,
VCSL et FluidR3_GM) ; chaque morceau a ses sections entre repères (une boucle par section) ou, pour
les fins et le jingle, une seule section jouée une fois. Le thème du trône (la, ré, do-si♭, la) revient
dans le siège et le duel. Notation et accompagnements : `regional.py`. Prompts : `a_generer.json`.
"""
from __future__ import annotations

from regional import (BALAFON_B, HEART, KORA12, KORA8, PERC_12_8, PERC_12_8_DOUX, PERC_FILL, SPARSE, Piece)


def _war(pc: Piece, vol: float = 0.5):
    return pc.track("war", "Tambours de guerre", kit="studio", vol=vol, rev=0.25, eqHigh=-4)


def musique_siege() -> dict:
    """Le siège : ré mineur, 4/4 de marche. Jour : tambours graves, pédale de trombones, ostinato de
    cordes qui monte, trompette martiale, et à la seconde moitié le motif d'aube que le cor retient.
    Nuit : même marche réduite, basson, violoncelles, chœur, cœur de timbale."""
    pc = Piece("Chapitres — le siège", 88, sig=4, den=4, seed=201)
    war = _war(pc)
    timp = pc.track("timp", "Timbales", "r_otimpani", vol=0.55, rev=0.3)
    tbn = pc.track("tbn", "Trombones (pédale)", "r_otrombone", vol=0.4, pan=-0.15, rev=0.3)
    spic = pc.track("spic", "Cordes (ostinato)", "r_ospic", vol=0.55, pan=-0.1, rev=0.2)
    bass = pc.track("bass", "Contrebasses", "r_obass", vol=0.5, rev=0.25)
    tp = pc.track("tp", "Trompette", "r_otrumpet", vol=0.5, pan=0.2, rev=0.3)
    horn = pc.track("horn", "Cor (aube)", "r_ohorn", vol=0.58, pan=-0.1, rev=0.35)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.34, pan=0.1, rev=0.4)
    cello = pc.track("cello", "Violoncelles", "r_ocellos", vol=0.45, rev=0.35)
    bsn = pc.track("bsn", "Basson", "r_obassoon", vol=0.5, pan=-0.1, rev=0.35)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.28, rev=0.5, eqHigh=-3)

    day = pc.section("jour", ["Dm", "Dm", "Bb", "C", "Dm", "Dm", "Gm", "A",
                              "Bb", "C", "Dm", "Dm", "Bb", "C", "A", "A"])
    for b in range(16):
        war.hit(0, int(day.at(b, 0)), pc.h.v(0.8))
        war.hit(0, int(day.at(b, 4)), pc.h.v(0.68))
        if b % 2:
            war.hit(5, int(day.at(b, 3)), pc.h.v(0.45))
            war.hit(5, int(day.at(b, 7)), pc.h.v(0.5))
        if b % 4 == 3:
            war.hit(13, int(day.at(b, 0)), 0.4)
    for b, _, root in day.bars(0, 16):
        timp.note(root if root >= 33 else root + 12, day.at(b, 0), 6, pc.h.v(0.6))
    day.bass(bass, ((0, 4), (4, 3)), vel=0.52)
    day.bass(spic, tuple((i, 1) for i in range(8)), first=2, vel=0.5, octave=1, fifth=True)
    day.pad(strings, first=4, vel=0.34, low=57)
    day.pad(tbn, vel=0.36, every=2, low=46)
    day.melody(tp, "-.4 a4.2 a4.2  d5.4 c5.2 a4.2  bb4.4 a4.2 g4.2  c5.6 -.2  "
               "a4.4 a4.2 a4.2  d5.4 e5.2 f5.2  g5.4 f5.2 e5.2  e5.8", 0, vel=0.5)
    day.melody(horn, "d5.4 f5.4  g5.4 f5.2 e5.2  f5.6 d5.2  d5.8  "
               "d5.4 f5.4  g5.2 a5.2 g5.4  a5.8  a5.8", 8, vel=0.58)

    night = pc.section("nuit", ["Dm", "Dm", "Bb", "Bb", "Gm", "Gm", "A", "A",
                                "Dm", "Dm", "Bb", "C", "Gm", "A", "Dm", "Dm"])
    for b in range(16):
        timp.note(38 if b % 2 == 0 else 33, night.at(b, 0), 5, pc.h.v(0.42))
        if b % 2 == 0:
            war.hit(0, int(night.at(b, 0)), pc.h.v(0.42))
            war.hit(0, int(night.at(b, 5)), pc.h.v(0.3))
    night.hold(cello, ["d2", "a2"], 0, 8, vel=0.38)
    night.hold(cello, ["d2", "a2"], 8, 8, vel=0.38)
    night.pad(choir, first=2, vel=0.3, every=2, low=53)
    night.pad(strings, first=8, vel=0.3, every=2)
    phrase = ("d4.4 f4.2 a4.2  bb4.4 a4.4  g4.4 bb4.2 d5.2  c#5.8  "
              "d5.4 c5.2 bb4.2  a4.4 g4.4  f4.4 e4.4  d4.8")
    night.melody(bsn, phrase, 0, vel=0.5)
    night.melody(bsn, phrase, 8, vel=0.46)
    return pc.build()


def musique_infiltration() -> dict:
    """Infiltration à rebours : ré mineur, 12/8 retenu, une seule boucle de nuit. Une kora éparse, un
    bourdon de violoncelles, un souffle de flûte basse, un cœur lointain ; quelques cloches
    très hautes, comme un écho de la technologie ancienne (turquoise)."""
    pc = Piece("Chapitres — l'infiltration", 58, seed=202)
    kora = pc.track("kora", "Kora (harpe)", "r_oharp", vol=0.42, pan=-0.25, rev=0.5)
    mbira = pc.track("mbira", "Mbira", "r_ambira", vol=0.3, pan=0.3, rev=0.5)
    cello = pc.track("cello", "Violoncelles (bourdon)", "r_ocellos", vol=0.42, rev=0.4)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.22, rev=0.55, eqHigh=-6)
    flute = pc.track("flute", "Flûte (souffle)", "r_oflute", vol=0.4, pan=0.2, rev=0.55)
    bells = pc.track("bells", "Cloches d'autrefois", "r_obells", vol=0.2, pan=0.35, rev=0.6)
    heart = pc.track("heart", "Cœur", kit="percussion", vol=0.4, rev=0.3)
    sec = pc.section("nuit", ["Dm", "Dm", "Gm", "Gm", "Dm", "Dm", "Bb", "A", "Dm", "Dm", "Gm", "A"])
    sec.pattern(kora, SPARSE, vel=0.36, base=0)
    sec.pattern(mbira, SPARSE, first=4, vel=0.3, base=12)
    sec.hold(cello, ["d2", "a2"], 0, 6, vel=0.38)
    sec.hold(cello, ["d2", "a2"], 6, 6, vel=0.38)
    sec.pad(choir, first=4, vel=0.26, every=2, low=53)
    sec.drums(heart, HEART, first=2)
    sec.melody(flute, "-.12 -.12 a4.9 -.3  -.12  d5.6 c5.6  bb4.9 -.3  a4.12  "
               "-.12 f5.6 e5.6  d5.9 -.3  -.12  a4.12", 0, vel=0.4)
    for bar, unit, note in ((2, 3, 98), (5, 9, 105), (7, 0, 93), (10, 6, 98), (11, 3, 105)):
        bells.note(note, sec.at(bar, unit), 4, pc.h.v(0.3))
    return pc.build()


_THEME = ("a4.6 d5.3 f5.3  e5.6 d5.6  d5.6 bb4.3 d5.3  c5.9 e5.3  f5.6 e5.3 d5.3  "
          "g5.6 f5.3 d5.3  d5.6 c5.3 bb4.3  e5.9 g5.3  a5.9 -.3  g5.3 e5.3 c#5.3 a4.3")
_PROG_DUEL = ["Dm", "Dm", "Bb", "C", "Dm", "Gm", "Bb", "C", "A", "A"]


def musique_duel_essomba() -> dict:
    """Duel d'Essomba : ré mineur, 12/8, trois couches qui montent. Phase 1 : cor solo, taiko, bourdon.
    Phase 2 : les cordes tragiques et l'ostinato. Phase 3 : tout l'ensemble, trompettes, chœur.
    Chaque phase est une boucle ; le thème est celui du trône."""
    pc = Piece("Chapitres — le duel d'Essomba", 104, seed=203)
    horn = pc.track("horn", "Cor (solo)", "r_ohorn", vol=0.62, pan=-0.1, rev=0.4)
    taiko = pc.track("taiko", "Taiko", kit="studio", vol=0.55, rev=0.3, eqHigh=-4)
    timp = pc.track("timp", "Timbales", "r_otimpani", vol=0.55, rev=0.3)
    cello = pc.track("cello", "Violoncelles", "r_ocellos", vol=0.42, rev=0.35)
    bass = pc.track("bass", "Contrebasses", "r_obass", vol=0.5, rev=0.25)
    spic = pc.track("spic", "Cordes (ostinato)", "r_ospic", vol=0.55, pan=-0.15, rev=0.2)
    violin = pc.track("violin", "Violons (tragique)", "r_oviolin", vol=0.5, pan=0.25, rev=0.4)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.36, pan=0.1, rev=0.4)
    tp = pc.track("tp", "Trompettes", "r_otrumpet", vol=0.5, pan=0.2, rev=0.3)
    stabs = pc.track("stabs", "Cuivres (accents)", "r_obrassstac", vol=0.5, rev=0.25)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.32, rev=0.5, eqHigh=-3)
    perc = pc.track("perc", "Percussions", kit="percussion", vol=0.5, rev=0.2)

    def drums(sec, level: int) -> None:
        for b in range(len(sec.prog)):
            sec.piece  # noqa: B018 (lisibilité)
            taiko.hit(0, int(sec.at(b, 0)), pc.h.v(0.7 + 0.05 * level))
            taiko.hit(0, int(sec.at(b, 9)), pc.h.v(0.55 + 0.05 * level))
            if level >= 1:
                taiko.hit(5, int(sec.at(b, 6)), pc.h.v(0.5))
                taiko.hit(5, int(sec.at(b, 11)), pc.h.v(0.5))
            if level >= 2 and b % 2:
                taiko.hit(13, int(sec.at(b, 0)), 0.45)

    for level, name in enumerate(("phase1", "phase2", "phase3")):
        sec = pc.section(name, _PROG_DUEL)
        drums(sec, level)
        sec.hold(cello, ["d2", "a2"], 0, 2, vel=0.4)
        for b, _, root in sec.bars():
            timp.note(root if root >= 33 else root + 12, sec.at(b, 0), 6, pc.h.v(0.5 + 0.08 * level))
        sec.melody(horn, _THEME, 0, vel=0.6 + 0.04 * level)
        if level >= 1:
            sec.bass(spic, ((0, 1), (1, 1), (3, 1), (4, 1), (6, 1), (7, 1), (9, 1), (10, 1)),
                     vel=0.5, octave=1, fifth=True)
            sec.bass(bass, ((0, 6), (6, 6)), vel=0.52)
            sec.pad(strings, vel=0.34, low=57)
            sec.melody(violin, _THEME, 0, vel=0.48, octave=1)
        if level >= 2:
            sec.pad(choir, vel=0.32, every=2, low=57)
            sec.melody(tp, _THEME, 0, vel=0.5)
            for b, _, root in sec.bars(0, 10, ):
                if b % 2 == 0:
                    stabs.note(root + 24, sec.at(b, 0), 2, pc.h.v(0.55))
                    stabs.note(root + 24, sec.at(b, 6), 2, pc.h.v(0.5))
            sec.drums(perc, PERC_12_8_DOUX)
    return pc.build()


def musique_boss_siege() -> dict:
    """Boss du siège (Kouassi, Bakary, Modou) : ré mineur lourd, 12/8 sans répit. Fer qui frappe
    (cloches graves), tambours, coups de cuivres, chant d'hommes (chœur) sur la cellule du trône."""
    pc = Piece("Chapitres — boss du siège", 112, seed=204)
    war = _war(pc, 0.58)
    perc = pc.track("perc", "Percussions", kit="percussion", vol=0.5, rev=0.2)
    anvil = pc.track("anvil", "Fer (cloches)", "r_obells", vol=0.34, pan=0.3, rev=0.25)
    timp = pc.track("timp", "Timbales", "r_otimpani", vol=0.6, rev=0.3)
    spic = pc.track("spic", "Cordes graves (ostinato)", "r_ospic", vol=0.6, pan=-0.1, rev=0.2)
    bass = pc.track("bass", "Contrebasses", "r_obass", vol=0.5, rev=0.25)
    tbn = pc.track("tbn", "Trombones", "r_otrombone", vol=0.5, pan=-0.15, rev=0.3)
    stabs = pc.track("stabs", "Cuivres (accents)", "r_obrassstac", vol=0.55, rev=0.25)
    horn = pc.track("horn", "Cors (thème)", "r_ohorn", vol=0.58, pan=0.1, rev=0.3)
    choir = pc.track("choir", "Chant", "r_choir", vol=0.34, rev=0.4, eqHigh=-3)
    sec = pc.section("combat", ["Dm", "Dm", "Bb", "C", "Dm", "Dm", "Gm", "A", "Bb", "C", "A", "A"])
    for b in range(12):
        war.hit(0, int(sec.at(b, 0)), pc.h.v(0.85))
        war.hit(0, int(sec.at(b, 6)), pc.h.v(0.7))
        war.hit(0, int(sec.at(b, 9)), pc.h.v(0.6))
        war.hit(5, int(sec.at(b, 3)), pc.h.v(0.5))
        if b % 4 == 3:
            war.hit(13, int(sec.at(b, 0)), 0.55)
        for u in (0, 3, 6, 9):
            anvil.note(60 if u in (0, 6) else 72, sec.at(b, u), 2, pc.h.v(0.36))
    sec.drums(perc, PERC_12_8, fill=PERC_FILL)
    ost = [0, 0, 12, 0, 7, 0, 0, 0, 12, 0, 7, 10]
    for b, _, root in sec.bars():
        timp.note(root if root >= 33 else root + 12, sec.at(b, 0), 5, pc.h.v(0.62))
        for i, iv in enumerate(ost):
            spic.note(root + 12 + iv, sec.at(b, i), 1.6, pc.h.v(0.55 if i % 3 == 0 else 0.4))
    sec.bass(bass, ((0, 6), (6, 6)), vel=0.55)
    sec.pad(tbn, vel=0.42, every=2, low=46)
    sec.pad(choir, vel=0.34, every=2, low=53)
    for b, _, root in sec.bars():
        if b % 2:
            stabs.note(root + 24, sec.at(b, 0), 2, pc.h.v(0.6))
            stabs.note(root + 24, sec.at(b, 3), 2, pc.h.v(0.5))
    sec.melody(horn, "a4.3 a4.3 d5.6  d5.3 c5.3 bb4.6  a4.3 a4.3 g4.6  c5.6 bb4.6  "
               "a4.3 d5.3 f5.6  g5.3 f5.3 e5.6  d5.6 f5.6  e5.3 e5.3 c#5.6  "
               "d5.6 f5.3 d5.3  c5.6 e5.6  e5.12  e5.9 -.3", 0, vel=0.58)
    return pc.build()


def musique_fin_couronnement() -> dict:
    """Couronnement : ré majeur, 4/4 large, joué une fois (~60 s). Kora, chœur chaud, cuivres qui
    montent, résolution sur l'accord de ré."""
    pc = Piece("Chapitres — fin du couronnement", 76, sig=4, den=4, seed=205)
    kora = pc.track("kora", "Kora (harpe)", "r_oharp", vol=0.5, pan=-0.25, rev=0.4)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.34, rev=0.5, eqHigh=-2)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.4, pan=0.1, rev=0.4)
    horn = pc.track("horn", "Cors", "r_ohorn", vol=0.5, pan=-0.1, rev=0.4)
    tp = pc.track("tp", "Trompette", "r_otrumpet", vol=0.45, pan=0.2, rev=0.4)
    bass = pc.track("bass", "Contrebasses", "r_obass", vol=0.42, rev=0.3)
    timp = pc.track("timp", "Timbales", "r_otimpani", vol=0.5, rev=0.4)
    glock = pc.track("glock", "Glockenspiel", "r_oglock", vol=0.28, pan=0.3, rev=0.5)
    sec = pc.section("fin", ["D", "D", "G", "A", "Bm", "G", "A", "A", "D", "G", "A", "D",
                             "G", "A", "Bm", "G", "A", "D"])
    sec.pattern(kora, KORA8, vel=0.4, base=0, every=4)
    sec.bass(bass, ((0, 8),), vel=0.42, first=2)
    sec.pad(choir, vel=0.32, every=2, low=57)
    sec.pad(strings, first=4, vel=0.34, low=57)
    sec.melody(horn, "-.8 -.8 f#4.4 a4.4  d5.4 b4.2 a4.2  b4.4 a4.4  f#4.6 -.2  "
               "g4.4 b4.4  e5.4 c#5.4  d5.8  d5.8", 0, vel=0.5)
    sec.melody(tp, "f#5.4 e5.4  d5.4 a5.4  b5.8  a5.4 f#5.4  g5.4 f#5.2 e5.2  "
               "e5.4 d5.2 c#5.2  d5.8  d5.8  d5.8", 8, vel=0.5)
    sec.melody(glock, "-.8 d6.4 f#6.4  a6.8  -.8  -.8  d6.8  -.8  -.8  -.8  -.8  -.8  "
               "-.8  -.8  -.8  -.8  -.8  f#6.4 d6.4", 0, vel=0.3)
    for b in (0, 8, 11, 17):
        timp.note(38, sec.at(b, 0), 8, pc.h.v(0.5))
    return pc.build()


def musique_fin_prix_fort() -> dict:
    """Prix fort : ré mineur, 4/4 lent, requiem joué une fois (~60 s). Flûte solo sur cordes graves,
    kora éparse, la musique s'éteint."""
    pc = Piece("Chapitres — fin du prix fort", 72, sig=4, den=4, seed=206)
    flute = pc.track("flute", "Flûte (solo)", "r_oflute", vol=0.55, pan=0.1, rev=0.55)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.38, pan=-0.1, rev=0.5)
    cello = pc.track("cello", "Violoncelles", "r_ocellos", vol=0.42, rev=0.45)
    kora = pc.track("kora", "Kora (harpe)", "r_oharp", vol=0.34, pan=-0.3, rev=0.5)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.24, rev=0.55, eqHigh=-5)
    sec = pc.section("fin", ["Dm", "Dm", "Bb", "Gm", "Dm", "A", "Dm", "Bb", "Gm", "A", "Dm", "Dm", "Dm", "Dm", "Dm", "Dm", "Dm", "Dm"])
    sec.hold(cello, ["d2", "a2"], 0, 6, vel=0.4)
    sec.hold(cello, ["d2", "a2"], 6, 5, vel=0.36)
    sec.pad(strings, first=2, last=12, vel=0.34, every=2, low=53)
    sec.pad(choir, first=6, last=14, vel=0.26, every=2, low=53)
    sec.pattern(kora, SPARSE[:8], first=4, last=14, vel=0.3, base=0, every=8)
    sec.melody(flute, "-.8 -.8 a4.8  d5.4 f5.4  e5.8  d5.4 c5.2 bb4.2  a4.8  "
               "bb4.4 d5.4  c#5.8  d5.8  -.8  f5.4 e5.4  d5.8  a4.4 bb4.4  g4.4 a4.4  d5.8  -.8  -.8", 0, vel=0.5)
    sec.hold(strings, ["d3", "a3", "d4"], 11, 7, vel=0.22)
    return pc.build()


def musique_fin_exil() -> dict:
    """Exil : la mineur, 4/4 en marche, joué une fois (~60 s). Une kora seule (guitare-kora), le
    vent, la route longue ; un souffle de flûte, des cordes lointaines."""
    pc = Piece("Chapitres — fin de l'exil", 80, sig=4, den=4, seed=207)
    kora = pc.track("kora", "Kora (solo)", "r_oharp", vol=0.58, pan=-0.1, rev=0.35)
    mbira = pc.track("mbira", "Mbira", "r_ambira", vol=0.34, pan=0.3, rev=0.4)
    cello = pc.track("cello", "Violoncelles", "r_ocellos", vol=0.36, rev=0.45)
    flute = pc.track("flute", "Flûte (vent)", "r_oflute", vol=0.4, pan=0.25, rev=0.55)
    heart = pc.track("heart", "Pas (tambour)", kit="percussion", vol=0.34, rev=0.3)
    sec = pc.section("fin", ["Am", "Am", "F", "G", "Am", "Am", "Dm", "E", "Am", "F", "G", "Am",
                             "Am", "F", "G", "E", "Am", "Am", "Am", "Am"])
    sec.pattern(kora, KORA8, vel=0.42, base=0, every=4)
    sec.pattern(mbira, KALIMBA_SPARSE, first=4, last=16, vel=0.3, base=12, every=8)
    sec.hold(cello, ["a2", "e3"], 0, 8, vel=0.34)
    sec.hold(cello, ["a2", "e3"], 8, 8, vel=0.34)
    sec.hold(cello, ["a2", "e3"], 16, 4, vel=0.3)
    sec.drums(heart, {0: [(0, 0.34), (4, 0.24)]}, first=2, last=16)
    sec.melody(flute, "-.8 -.8 -.8 -.8  e5.8  d5.4 c5.4  a4.8  -.8  "
               "-.8  e5.4 g5.4  a5.8  g5.4 e5.4  a4.8  -.8  -.8  -.8  -.8  -.8  -.8  -.8  -.8", 0, vel=0.42)
    return pc.build()


KALIMBA_SPARSE = [(0, 1), None, None, (2, 1), None, None, (1, 1), None]


def jingle_chapitre() -> dict:
    """Jingle de fin de chapitre (~6 s) : appel de kora, cuivres graves, cadence en ré."""
    pc = Piece("Chapitres — jingle de chapitre", 80, sig=4, den=4, seed=208)
    kora = pc.track("kora", "Kora (harpe)", "r_oharp", vol=0.55, pan=-0.25, rev=0.35)
    horn = pc.track("horn", "Cors", "r_ohorn", vol=0.55, pan=-0.1, rev=0.35)
    tbn = pc.track("tbn", "Trombones", "r_otrombone", vol=0.45, rev=0.3)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.4, pan=0.1, rev=0.4)
    timp = pc.track("timp", "Timbales", "r_otimpani", vol=0.5, rev=0.35)
    sec = pc.section("fin", ["Bb", "Dm"])
    sec.melody(kora, "d5.1 f5.1 a5.1 d6.1 c6.1 a5.1 f5.1 a5.1  d6.2 a5.2 f5.2 d5.2", 0, vel=0.5)
    sec.melody(horn, "f4.4 d4.4  a4.8", 0, vel=0.55)
    sec.pad(strings, vel=0.4, low=53)
    sec.pad(tbn, vel=0.38, low=46)
    timp.note(34, sec.at(0, 0), 4, 0.55)
    timp.note(38, sec.at(1, 0), 8, 0.6)
    return pc.build()


MORCEAUX = {
    "musique_siege": musique_siege,
    "musique_infiltration": musique_infiltration,
    "musique_duel_essomba": musique_duel_essomba,
    "musique_boss_siege": musique_boss_siege,
    "musique_fin_couronnement": musique_fin_couronnement,
    "musique_fin_prix_fort": musique_fin_prix_fort,
    "musique_fin_exil": musique_fin_exil,
    "jingle_chapitre": jingle_chapitre,
}
# Morceaux joués une fois (rendu entier, `importer.py --jingle`) ; les autres sont des boucles par section.
UNE_FOIS = {"musique_fin_couronnement", "musique_fin_prix_fort", "musique_fin_exil", "jingle_chapitre"}
