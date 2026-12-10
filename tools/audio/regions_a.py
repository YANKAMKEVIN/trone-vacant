"""Musiques de région (1/2) : capitale, Monts Voilés, Source, Hautes Savanes, Lacs de Brume.

Chaque fonction rend un projet KH Music Pro à deux sections, « jour » (matin et jour) et « nuit »
(soir et nuit) : le même thème, joué au grand jour puis réduit à quelques instruments.
"""
from __future__ import annotations

from regional import (BALAFON_A, BALAFON_B, HEART, KALIMBA, KALIMBA8, KORA12, KORA8, MBIRA,
                      PERC_12_8, PERC_12_8_DOUX, PERC_FILL, SPARSE, Piece)


def capitale() -> dict:
    """La capitale et le palais : ré mineur, 12/8. Le balafon de cour, la cloche, et le cor qui
    reprend la cellule du trône (la, ré, do-si♭, la). La nuit : kora, mbira et flûte basse."""
    pc = Piece("Région — la capitale", 80, seed=101)
    bal_a = pc.track("bal_a", "Balafon (grave)", "r_abalafon", vol=0.55, pan=-0.3, rev=0.25)
    bal_b = pc.track("bal_b", "Balafon (aigu)", "r_abalafon", vol=0.42, pan=0.35, rev=0.25)
    kora = pc.track("kora", "Kora (harpe)", "r_oharp", vol=0.55, pan=-0.2, rev=0.35)
    mbira = pc.track("mbira", "Mbira", "r_ambira", vol=0.5, pan=0.25, rev=0.35)
    bass = pc.track("bass", "Contrebasses", "r_obass", vol=0.5, rev=0.25)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.36, pan=0.1, rev=0.38)
    horn = pc.track("horn", "Cor (thème)", "r_ohorn", vol=0.62, pan=0.1, rev=0.35)
    flute = pc.track("flute", "Flûte", "r_oflute", vol=0.5, pan=0.3, rev=0.4)
    perc = pc.track("perc", "Percussions", kit="percussion", vol=0.5, rev=0.22)

    day = pc.section("jour", ["Dm", "Bb", "C", "Dm", "Dm", "Gm", "Bb", "A", "F", "C", "Gm", "A"])
    day.pattern(bal_a, BALAFON_A, vel=0.5)
    day.pattern(bal_b, BALAFON_B, first=4, vel=0.42)
    day.bass(bass, ((0, 5), (6, 5)), fifth=True)
    day.pad(strings, first=4, vel=0.4)
    day.drums(perc, PERC_12_8_DOUX, last=4)
    day.drums(perc, PERC_12_8, first=4, fill=PERC_FILL)
    day.melody(flute, "-.12 -.6 f5.2 d5.1 bb4.3 c5.3 e5.3 g5.6 f5.3 e5.3 d5.6", 0, vel=0.5)
    day.melody(horn, "a4.3 d5.3 c5.2 bb4.1 a4.3  bb4.3 d5.3 g5.4 f5.2  f5.3 d5.3 bb4.3 c5.3 "
               "c#5.6 e5.3 a4.3  a5.3 g5.2 f5.1 e5.3 f5.3  g5.6 e5.3 c5.3  d5.3 bb4.3 g4.3 a4.3 "
               "a4.9 -.3", 4, vel=0.6)

    night = pc.section("nuit", ["Dm", "Bb", "Gm", "A", "Dm", "F", "Gm", "A"])
    night.pattern(kora, KORA12, vel=0.4)
    night.pattern(mbira, SPARSE, first=2, vel=0.38, base=12)
    night.bass(bass, ((0, 12),), vel=0.42)
    night.pad(strings, first=4, vel=0.3, every=2)
    night.drums(perc, HEART)
    night.melody(flute, "-.12 -.12 d5.6 c5.3 bb4.3 a4.9 -.3 a4.3 d5.3 c5.2 bb4.1 a4.3 "
                 "c5.6 a4.6 bb4.3 a4.3 g4.6 a4.9 -.3", 0, vel=0.48, octave=-1)
    return pc.build()


def monts_voiles() -> dict:
    """Les Monts Voilés : mi dorien, 12/8 lent. Flûte des cimes, kalimba, cordes en quintes à vide.
    La nuit : kalimba seule, violoncelle en bourdon, clarinette grave."""
    pc = Piece("Région — les Monts Voilés", 68, seed=102)
    kal = pc.track("kal", "Kalimba", "r_akalimba", vol=0.55, pan=-0.25, rev=0.4)
    harp = pc.track("harp", "Harpe", "r_oharp", vol=0.4, pan=0.3, rev=0.4)
    cello = pc.track("cello", "Violoncelles", "r_ocellos", vol=0.45, rev=0.35)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.32, pan=0.1, rev=0.45)
    flute = pc.track("flute", "Flûte", "r_oflute", vol=0.55, pan=0.2, rev=0.45)
    clar = pc.track("clar", "Clarinette", "r_oclarinet", vol=0.5, pan=-0.1, rev=0.42)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.26, rev=0.5, eqHigh=-3)
    perc = pc.track("perc", "Tambour", kit="percussion", vol=0.4, rev=0.3)

    day = pc.section("jour", ["Em", "D", "Em", "C", "Em", "D", "A", "Em", "C", "D"])
    day.pattern(kal, KALIMBA, vel=0.45)
    day.pattern(harp, KORA12, first=2, vel=0.32, base=0)
    day.bass(cello, ((0, 12),), vel=0.45, octave=1)
    day.pad(strings, first=2, vel=0.34, low=59)
    day.drums(perc, HEART, first=2)
    day.melody(flute, "-.12 -.12 e5.3 g5.3 a5.2 g5.1 e5.3  g5.6 e5.3 d5.3  e5.3 b5.6 a5.3 "
               "f#5.3 a5.3 f#5.2 e5.1 d5.3  e5.6 c#5.3 e5.3  b4.9 -.3  g5.3 e5.3 c5.3 d5.3 "
               "f#5.3 e5.3 d5.6", 0, vel=0.55)

    night = pc.section("nuit", ["Em", "Em", "C", "D", "Em", "Em", "Am", "B"])
    night.pattern(kal, SPARSE, vel=0.4)
    night.hold(cello, ["e2", "b2"], 0, 4, vel=0.4)
    night.hold(cello, ["e2", "b2"], 4, 4, vel=0.38)
    night.pad(choir, first=2, vel=0.3, every=2, low=55)
    night.melody(clar, "-.12 -.12 g4.6 e4.6 f#4.6 a4.6 b4.9 -.3 g4.3 a4.3 b4.6 c5.6 a4.6 "
                 "d#5.6 b4.3 -.3", 0, vel=0.48)
    return pc.build()


def source() -> dict:
    """Le sanctuaire de la Source : fa lydien, 4/4 paisible. Kalimba et harpe comme de l'eau,
    chœur clair, flûte puis violon. La nuit : glockenspiel, harpe et chœur."""
    pc = Piece("Région — la Source", 68, sig=4, den=4, seed=103)
    kal = pc.track("kal", "Kalimba", "r_akalimba", vol=0.5, pan=-0.3, rev=0.4)
    harp = pc.track("harp", "Harpe", "r_oharp", vol=0.45, pan=0.25, rev=0.4)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.3, rev=0.5, eqHigh=-2)
    bass = pc.track("bass", "Contrebasses", "r_obass", vol=0.42, rev=0.3)
    flute = pc.track("flute", "Flûte", "r_oflute", vol=0.52, pan=0.2, rev=0.42)
    violin = pc.track("violin", "Violon", "r_oviolin", vol=0.45, pan=0.15, rev=0.42)
    glock = pc.track("glock", "Glockenspiel", "r_oglock", vol=0.3, pan=0.3, rev=0.5)
    perc = pc.track("perc", "Shaker", kit="percussion", vol=0.32, rev=0.25)

    prog = ["F", "G/F", "Am", "C", "F", "G/F", "Dm", "C"]
    tune = ("c5.4 a4.2 c5.2  d5.4 b4.2 g4.2  e5.6 c5.2  g5.2 f5.2 e5.4  f5.3 e5.1 c5.4 "
            "b4.4 d5.2 g5.2  a5.4 f5.2 d5.2  e5.8")
    day = pc.section("jour", prog + prog)
    day.pattern(kal, KALIMBA8, vel=0.42, every=4)
    day.pattern(harp, KORA8, vel=0.34, base=0, every=4)
    day.bass(bass, ((0, 8),), vel=0.42)
    day.pad(choir, vel=0.32, every=2, low=60)
    day.drums(perc, {12: [(e, 0.18 if e % 2 else 0.24) for e in range(8)]}, first=8)
    day.melody(flute, tune, 0, vel=0.52)
    day.melody(violin, tune, 8, vel=0.48)

    night = pc.section("nuit", ["F", "Am", "G/F", "C"] * 3)
    night.pattern(harp, [(0, 0), None, (2, 0), None, (1, 1), None, (2, 0), None], vel=0.32, base=0)
    night.bass(bass, ((0, 8),), vel=0.35)
    night.pad(choir, vel=0.26, every=2, low=57)
    night.melody(glock, "a5.8 e5.8 d5.4 b4.4 c5.8 a5.4 c6.4 b5.4 a5.4 g5.8 e5.8 "
                 "-.8 c6.4 a5.4 b5.4 g5.4 e5.8", 0, vel=0.36)
    return pc.build()


def hautes_savanes() -> dict:
    """Les Hautes Savanes : la mineur pentatonique, 12/8 allant. Balafons qui s'emboîtent, cloche,
    congas, flûte peule puis saxophone. La nuit : le saxophone seul sur un bourdon, la mbira."""
    pc = Piece("Région — les Hautes Savanes", 92, seed=104)
    bal_a = pc.track("bal_a", "Balafon (grave)", "r_abalafon", vol=0.55, pan=-0.3, rev=0.2)
    bal_b = pc.track("bal_b", "Balafon (aigu)", "r_abalafon", vol=0.45, pan=0.35, rev=0.2)
    mbira = pc.track("mbira", "Mbira", "r_ambira", vol=0.45, pan=0.2, rev=0.35)
    bass = pc.track("bass", "Contrebasse (pizz.)", "r_obasspizz", vol=0.55, rev=0.18)
    cello = pc.track("cello", "Violoncelles", "r_ocellos", vol=0.38, rev=0.35)
    flute = pc.track("flute", "Flûte", "r_oflute", vol=0.52, pan=0.2, rev=0.35)
    sax = pc.track("sax", "Saxophone ténor", "r_osaxtenor", vol=0.55, pan=-0.1, rev=0.35)
    perc = pc.track("perc", "Percussions", kit="percussion", vol=0.52, rev=0.18)

    day = pc.section("jour", ["Am", "G", "Am", "Am", "C", "G", "Am", "Am", "F", "G", "Am", "E"])
    day.pattern(bal_a, BALAFON_A, vel=0.52)
    day.pattern(bal_b, BALAFON_B, vel=0.44)
    day.bass(bass, ((0, 2), (3, 2), (6, 2), (9, 2)), fifth=True, vel=0.55)
    day.drums(perc, PERC_12_8, fill=PERC_FILL)
    day.melody(sax, "a3.3 c4.3 d4.2 e4.4  d4.6 b3.6  e4.3 g4.3 a4.6  -.12", 0, vel=0.55)
    day.melody(flute, "e5.3 g5.3 a5.3 c6.3  d6.4 c6.2 a5.3 g5.3  a5.6 e5.3 g5.3  a5.9 -.3 "
               "c6.3 a5.3 f5.3 g5.3  b5.3 g5.3 d5.6  c6.2 b5.1 a5.3 e5.3 g5.3  g#5.6 e5.3 b4.3",
               4, vel=0.55)

    night = pc.section("nuit", ["Am", "Am", "F", "G", "Am", "Am", "Dm", "E"])
    night.hold(cello, ["a2", "e3"], 0, 4, vel=0.36)
    night.hold(cello, ["a2", "e3"], 4, 4, vel=0.34)
    night.pattern(mbira, SPARSE, vel=0.36, base=0)
    night.drums(perc, {0: [(0, 0.4)], 12: [(6, 0.12)]})
    night.melody(sax, "-.6 e4.3 a4.3  c5.6 b4.3 a4.3  a4.9 -.3  g4.3 a4.3 b4.3 d5.3 "
                 "e5.6 d5.3 c5.3  a4.9 -.3  f4.3 a4.3 d5.6  g#4.6 e4.3 -.3", 0, vel=0.5)
    return pc.build()


def lacs_de_brume() -> dict:
    """Les Lacs de Brume : sol pentatonique, 12/8 berceur. La mbira tourne comme l'eau, la
    clarinette chante. La nuit : mbira lente, cordes, flûte au loin."""
    pc = Piece("Région — les Lacs de Brume", 76, seed=105)
    mbira = pc.track("mbira", "Mbira", "r_ambira", vol=0.55, pan=-0.2, rev=0.4)
    marimba = pc.track("mar", "Marimba", "r_omarimba", vol=0.35, pan=0.3, rev=0.35)
    harp = pc.track("harp", "Harpe", "r_oharp", vol=0.35, pan=0.25, rev=0.4)
    cello = pc.track("cello", "Violoncelles", "r_ocellos", vol=0.42, rev=0.35)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.3, rev=0.45)
    clar = pc.track("clar", "Clarinette", "r_oclarinet", vol=0.55, pan=0.1, rev=0.4)
    flute = pc.track("flute", "Flûte", "r_oflute", vol=0.45, pan=0.3, rev=0.5)
    perc = pc.track("perc", "Shaker", kit="percussion", vol=0.35, rev=0.25)

    prog = ["G", "Em", "C", "D"]
    day = pc.section("jour", prog * 3)
    day.pattern(mbira, MBIRA, vel=0.42, base=0)
    day.pattern(marimba, [None, None, None, (2, 1), None, None, None, None, None, (0, 2), None, None],
                first=4, vel=0.36)
    day.bass(cello, ((0, 6), (6, 6)), vel=0.4, octave=1, fifth=True)
    day.pad(strings, first=8, vel=0.3)
    day.drums(perc, {12: [(e, 0.18 if e % 3 == 0 else 0.11) for e in range(12)]}, first=4)
    day.melody(clar, "d5.3 b4.3 d5.2 e5.1 d5.3  g5.6 e5.6  e5.3 d5.3 c5.3 e5.3  d5.9 -.3 "
               "b4.3 d5.3 g5.4 a5.2  b5.6 g5.3 e5.3  a5.3 g5.3 e5.3 c5.3  d5.6 a4.6", 4, vel=0.52)

    night = pc.section("nuit", ["Em", "C", "G", "D", "Em", "C", "G", "D"])
    night.pattern(mbira, [(0, 0), None, None, (2, 1), None, None, (1, 1), None, None, (0, 2), None, None],
                  vel=0.38, base=0)
    night.pattern(harp, SPARSE, first=4, vel=0.28, base=0)
    night.pad(strings, vel=0.26, every=2)
    night.melody(flute, "-.12 -.12 b5.6 a5.3 g5.3 a5.9 -.3 g5.6 e5.6 e5.6 d5.6 d5.12 -.12",
                 0, vel=0.42)
    return pc.build()


REGIONS_A = {"capitale": capitale, "monts_voiles": monts_voiles, "source": source,
             "hautes_savanes": hautes_savanes, "lacs_de_brume": lacs_de_brume}
