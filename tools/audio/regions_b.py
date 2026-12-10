"""Musiques de région (2/2) : Collines de Fer, Forêt des Racines, Grand Fleuve, Hautes Terres,
Gué et camp de l'Aube. Même forme que `regions_a` : sections « jour » et « nuit »."""
from __future__ import annotations

from regional import (BALAFON_A, BALAFON_B, HEART, KALIMBA, KORA12, PERC_12_8, PERC_12_8_DOUX,
                      PERC_4_4, PERC_FILL, SPARSE, Piece)


def collines_de_fer() -> dict:
    """Les Collines de Fer : do mineur, 4/4 lourd. Balafon grave en ostinato, enclume (cloches),
    cordes en spiccato, trombone et cor. La nuit : braises, mbira grave et violoncelle."""
    pc = Piece("Région — les Collines de Fer", 84, sig=4, den=4, seed=106)
    bal = pc.track("bal", "Balafon (grave)", "r_abalafon", vol=0.55, pan=-0.25, rev=0.2)
    spic = pc.track("spic", "Cordes (spiccato)", "r_ospic", vol=0.48, pan=0.15, rev=0.22)
    bass = pc.track("bass", "Contrebasses", "r_obass", vol=0.55, rev=0.22)
    anvil = pc.track("anvil", "Enclume (cloches)", "r_obells", vol=0.24, pan=0.35, rev=0.3)
    timp = pc.track("timp", "Timbales", "r_otimpani", vol=0.5, rev=0.3)
    bone = pc.track("bone", "Trombone", "r_otrombone", vol=0.55, pan=-0.1, rev=0.3)
    horn = pc.track("horn", "Cor", "r_ohorn", vol=0.45, pan=0.1, rev=0.32)
    mbira = pc.track("mbira", "Mbira", "r_ambira", vol=0.45, pan=0.2, rev=0.35)
    cello = pc.track("cello", "Violoncelle", "r_ocellos", vol=0.5, rev=0.35)
    perc = pc.track("perc", "Percussions", kit="percussion", vol=0.45, rev=0.2)

    prog = ["Cm", "Cm", "Ab", "Bb", "Cm", "Cm", "Fm", "G"]
    day = pc.section("jour", prog + prog)
    day.pattern(bal, [(0, -1), None, (0, -1), (2, -1), None, (1, -1), (0, 0), None], vel=0.55, every=4)
    day.pattern(spic, [(0, 0), (0, 0), (2, 0), (0, 0), (1, 0), (0, 0), (2, 0), (1, 0)], first=4,
                vel=0.4, base=0, length=0.8, every=2)
    day.bass(bass, ((0, 3), (3, 1), (4, 4)), vel=0.55)
    for b in range(16):
        anvil.note(84, day.at(b, 3), 2, pc.h.v(0.3))
        if b % 2:
            anvil.note(84, day.at(b, 7), 1, pc.h.v(0.22))
        if b % 4 == 0:
            timp.note(36, day.at(b), 6, pc.h.v(0.5))
    day.drums(perc, PERC_4_4, first=8)
    for b in range(4, 16, 4):
        timp.note(43, day.at(b - 1, 6), 2, 0.4)
    day.melody(bone, "c4.3 eb4.1 g4.4  f4.2 eb4.2 d4.4  c4.3 eb4.1 ab4.4  g4.2 f4.2 bb3.4 "
               "c5.4 bb4.2 g4.2  ab4.2 g4.2 eb4.4  f4.3 ab4.1 c5.4  b4.6 g4.2", 8, vel=0.58, octave=-1)
    day.melody(horn, "c5.4 bb4.2 g4.2  ab4.2 g4.2 eb4.4  f4.3 ab4.1 c5.4  b4.6 g4.2", 12, vel=0.5)

    night = pc.section("nuit", ["Cm", "Ab", "Fm", "G"] * 3)
    night.pattern(mbira, [(0, 0), None, (2, 0), None, (1, 1), None, (2, 0), None], vel=0.38, base=0)
    night.hold(bass, ["c2"], 0, 4, vel=0.4)
    night.hold(bass, ["c2"], 4, 4, vel=0.38)
    night.hold(bass, ["c2"], 8, 4, vel=0.36)
    for b in (0, 4, 8):
        anvil.note(84, night.at(b + 2, 4), 2, 0.16)
    night.melody(cello, "-.8 -.8 ab3.4 g3.4 f3.4 d3.4 eb4.6 d4.2 c4.8 f3.4 ab3.4 b3.8 "
                 "c4.4 eb4.4 c4.8 ab3.4 f3.4 g3.8", 0, vel=0.48)
    return pc.build()


def foret_des_racines() -> dict:
    """La Forêt des Racines : si mineur sombre (do naturel), 12/8. Pizzicati, marimba qui
    s'emboîte, clarinette, chœur bouche fermée. La nuit : kalimba, chœur, flûte lointaine."""
    pc = Piece("Région — la Forêt des Racines", 72, seed=107)
    pizz = pc.track("pizz", "Cordes (pizz.)", "r_opizz", vol=0.45, pan=-0.2, rev=0.3)
    mar_a = pc.track("mar_a", "Marimba", "r_omarimba", vol=0.4, pan=0.3, rev=0.3)
    bal = pc.track("bal", "Balafon", "r_abalafon", vol=0.38, pan=-0.35, rev=0.3)
    kal = pc.track("kal", "Kalimba", "r_akalimba", vol=0.45, pan=0.2, rev=0.45)
    bass = pc.track("bass", "Contrebasses", "r_obass", vol=0.45, rev=0.3)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.26, rev=0.5, eqHigh=-5)
    clar = pc.track("clar", "Clarinette", "r_oclarinet", vol=0.52, pan=0.05, rev=0.38)
    flute = pc.track("flute", "Flûte", "r_oflute", vol=0.42, pan=0.35, rev=0.55)
    perc = pc.track("perc", "Congas", kit="percussion", vol=0.4, rev=0.25)

    day = pc.section("jour", ["Bm", "C", "Bm", "Bm", "G", "C", "Bm", "F#", "Em", "F#"])
    day.pattern(pizz, [(0, 0), None, None, (2, 0), None, (1, 0), None, None, (0, 1), None, (2, 0), None],
                vel=0.42, base=0, length=1)
    day.pattern(mar_a, BALAFON_B, first=2, vel=0.36)
    day.pattern(bal, BALAFON_A, first=4, vel=0.36)
    day.bass(bass, ((0, 12),), vel=0.42)
    day.pad(choir, first=2, vel=0.28, every=2, low=54)
    day.drums(perc, {2: [(4, 0.3), (10, 0.34)], 0: [(0, 0.45), (7, 0.32)], 1: [(9, 0.3)]}, first=2)
    day.melody(clar, "-.12 -.12 f#4.3 b4.3 c5.2 b4.1 a4.3  b4.9 -.3  d5.3 c5.3 b4.3 g4.3 "
               "e5.6 c5.6  d5.3 c5.3 b4.6  a#4.6 f#4.6  g4.3 b4.3 e5.6  c#5.3 a#4.3 f#4.6", 0, vel=0.5)

    night = pc.section("nuit", ["Bm", "C", "Bm", "F#", "Bm", "C", "Bm", "F#"])
    night.pattern(kal, SPARSE, vel=0.36)
    night.bass(bass, ((0, 12),), vel=0.34)
    night.pad(choir, vel=0.24, every=2, low=54)
    night.drums(perc, {2: [(10, 0.2)]})
    night.melody(flute, "-.12 e5.6 d5.6 b4.9 -.3 a#4.6 c#5.6 f#5.6 d5.6 c5.6 b4.6 d5.9 -.3 -.12",
                 0, vel=0.4)
    return pc.build()


def grand_fleuve() -> dict:
    """Le Grand Fleuve : si♭ mixolydien, 12/8 qui roule. Kora en arpèges, balafon léger,
    contrebasse pincée, saxophone ténor chaud. La nuit : saxophone doux et harpe."""
    pc = Piece("Région — le Grand Fleuve", 78, seed=108)
    kora = pc.track("kora", "Kora (harpe)", "r_oharp", vol=0.55, pan=-0.25, rev=0.32)
    bal = pc.track("bal", "Balafon", "r_abalafon", vol=0.4, pan=0.35, rev=0.25)
    bass = pc.track("bass", "Contrebasse (pizz.)", "r_obasspizz", vol=0.55, rev=0.2)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.3, rev=0.42)
    sax = pc.track("sax", "Saxophone ténor", "r_osaxtenor", vol=0.58, pan=0.05, rev=0.35)
    flute = pc.track("flute", "Flûte", "r_oflute", vol=0.45, pan=0.3, rev=0.42)
    perc = pc.track("perc", "Percussions", kit="percussion", vol=0.45, rev=0.2)

    day = pc.section("jour", ["Bb", "Ab", "Bb", "Bb", "Eb", "F", "Bb", "Gm", "Eb", "F", "Bb", "F"])
    day.pattern(kora, KORA12, vel=0.42)
    day.pattern(bal, BALAFON_B, first=4, vel=0.38)
    day.bass(bass, ((0, 3), (5, 1), (6, 3), (9, 2)), fifth=True, vel=0.52)
    day.pad(strings, first=4, vel=0.3, every=2)
    day.drums(perc, PERC_12_8_DOUX, last=4)
    day.drums(perc, {**PERC_12_8, 10: [(0, 0.3), (7, 0.26)]}, first=4, fill=PERC_FILL)
    day.melody(flute, "-.12 eb5.6 c5.6 d5.3 f5.3 bb5.6 -.12", 0, vel=0.45)
    day.melody(sax, "g4.3 bb4.3 c5.2 bb4.1 g4.3  a4.6 f4.3 c5.3  d5.6 c5.3 bb4.3  g4.9 -.3 "
               "bb4.3 c5.3 eb5.3 d5.3  c5.6 a4.3 f4.3  bb4.3 c5.3 d5.2 f5.1 d5.3  c5.9 -.3",
               4, vel=0.55, octave=-1)

    night = pc.section("nuit", ["Bb", "Eb", "Bb", "F", "Gm", "Eb", "Ab", "F"])
    night.pattern(kora, [(0, 0), None, (2, 0), None, (0, 1), None, (1, 1), None, (2, 0), None, None, None],
                  vel=0.34)
    night.bass(bass, ((0, 6),), vel=0.4)
    night.pad(strings, vel=0.24, every=2)
    night.melody(sax, "-.12 g4.6 bb4.6 f4.9 -.3 a4.3 c5.3 f5.6 d5.6 bb4.6 c5.6 g4.6 "
                 "ab4.6 c5.6 a4.9 -.3", 0, vel=0.46, octave=-1)
    return pc.build()


def hautes_terres() -> dict:
    """Les Hautes Terres : ré dorien, 6/4 large. Cor et cordes en hymne, harpe, kalimba,
    timbales douces. La nuit glacée : flûte seule, violoncelle, chœur et étoiles (glockenspiel)."""
    pc = Piece("Région — les Hautes Terres", 100, sig=6, den=4, seed=109)
    harp = pc.track("harp", "Harpe", "r_oharp", vol=0.45, pan=-0.25, rev=0.4)
    kal = pc.track("kal", "Kalimba", "r_akalimba", vol=0.4, pan=0.3, rev=0.4)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.4, rev=0.42)
    cello = pc.track("cello", "Violoncelles", "r_ocellos", vol=0.45, rev=0.38)
    horn = pc.track("horn", "Cor", "r_ohorn", vol=0.6, pan=0.1, rev=0.4)
    flute = pc.track("flute", "Flûte", "r_oflute", vol=0.5, pan=0.25, rev=0.48)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.24, rev=0.55, eqHigh=-4)
    glock = pc.track("glock", "Glockenspiel", "r_oglock", vol=0.22, pan=0.4, rev=0.55)
    timp = pc.track("timp", "Timbales", "r_otimpani", vol=0.42, rev=0.35)

    day = pc.section("jour", ["Dm", "C", "Dm", "Am", "F", "C", "G", "Dm", "Bb", "C", "Dm", "Am",
                              "G", "A"])
    day.pattern(harp, KORA12, vel=0.36, base=0)
    day.pattern(kal, KALIMBA, first=4, vel=0.36)
    day.bass(cello, ((0, 6), (6, 6)), vel=0.45, octave=1, fifth=True)
    day.pad(strings, first=2, vel=0.38)
    for b in (0, 4, 8, 12):
        timp.note(38, day.at(b), 4, 0.42)
    day.melody(horn, "-.12 -.12 -.12 -.12 a4.4 c5.2 f5.4 e5.2  g5.6 e5.4 c5.2  d5.4 b4.2 d5.4 g5.2 "
               "a5.8 -.4  f5.4 d5.2 bb4.4 c5.2  e5.4 g5.2 e5.4 c5.2  d5.6 f5.6  e5.8 -.4 -.12 -.12",
               0, vel=0.58, octave=-1)
    day.melody(flute, "b5.4 a5.2 g5.6  c#6.6 a5.6", 12, vel=0.5)

    night = pc.section("nuit", ["Dm", "Bb", "C", "Am", "Dm", "Bb", "C", "Am", "Bb", "A"])
    night.hold(cello, ["d2", "a2"], 0, 4, vel=0.4)
    night.hold(cello, ["d2", "a2"], 4, 4, vel=0.38)
    night.hold(cello, ["a1", "e2"], 8, 2, vel=0.36)
    night.pad(choir, vel=0.24, every=2, low=57)
    for b in range(10):
        glock.note(81 + (0, 2, 4, 7)[b % 4], night.at(b, 6), 3, pc.h.v(0.22))
    night.melody(flute, "-.12 f5.6 d5.6 e5.4 g5.2 c5.6 a4.10 -.2 d5.4 e5.2 f5.6 d5.10 -.2 "
                 "g5.6 e5.6 a5.8 -.4 f5.6 d5.6 c#5.8 -.4", 0, vel=0.46)
    return pc.build()


def gue_et_camp() -> dict:
    """Le Gué des Deux Rives et le camp de l'Aube : mi♭ majeur, 12/8. L'espoir avant la fin :
    la cellule du trône passe en majeur au cor, chœur, balafon et cloche. La nuit : feu de camp,
    kalimba, balafon doux et saxophone."""
    pc = Piece("Région — le Gué et le camp de l'Aube", 82, seed=110)
    bal_a = pc.track("bal_a", "Balafon (grave)", "r_abalafon", vol=0.5, pan=-0.3, rev=0.25)
    bal_b = pc.track("bal_b", "Balafon (aigu)", "r_abalafon", vol=0.4, pan=0.35, rev=0.25)
    kal = pc.track("kal", "Kalimba", "r_akalimba", vol=0.45, pan=0.25, rev=0.4)
    bass = pc.track("bass", "Contrebasses", "r_obass", vol=0.5, rev=0.25)
    strings = pc.track("str", "Cordes", "r_ostrings", vol=0.38, rev=0.4)
    choir = pc.track("choir", "Chœur", "r_choir", vol=0.3, rev=0.5, eqHigh=-3)
    horn = pc.track("horn", "Cor (thème)", "r_ohorn", vol=0.62, pan=0.1, rev=0.38)
    flute = pc.track("flute", "Flûte", "r_oflute", vol=0.48, pan=0.3, rev=0.42)
    sax = pc.track("sax", "Saxophone ténor", "r_osaxtenor", vol=0.5, pan=-0.05, rev=0.4)
    perc = pc.track("perc", "Percussions", kit="percussion", vol=0.48, rev=0.22)

    day = pc.section("jour", ["Eb", "Bb", "Cm", "Ab", "Eb", "Bb", "Ab", "Bb", "Cm", "Ab", "Bb7", "Bb"])
    day.pattern(bal_a, BALAFON_A, vel=0.48)
    day.pattern(bal_b, BALAFON_B, first=4, vel=0.4)
    day.bass(bass, ((0, 5), (6, 5)), fifth=True, vel=0.5)
    day.pad(choir, vel=0.3, last=4, low=58)
    day.pad(strings, first=4, vel=0.38)
    day.drums(perc, PERC_12_8_DOUX, last=4)
    day.drums(perc, PERC_12_8, first=4, fill=PERC_FILL)
    day.melody(flute, "-.12 f5.6 d5.6 eb5.3 g5.3 c6.6 bb5.6 ab5.6", 0, vel=0.48)
    day.melody(horn, "bb4.3 eb5.3 d5.2 c5.1 bb4.3  d5.6 f5.3 d5.3  c5.3 eb5.3 ab5.4 g5.2  f5.9 -.3 "
               "g5.3 eb5.3 c5.3 d5.3  eb5.6 c5.3 ab4.3  bb4.3 d5.3 f5.3 ab5.3  g5.3 f5.3 d5.6",
               4, vel=0.6)

    night = pc.section("nuit", ["Eb", "Cm", "Ab", "Bb", "Eb", "Cm", "Ab", "Bb"])
    night.pattern(kal, KALIMBA, vel=0.36)
    night.pattern(bal_a, [(0, 0), None, None, None, None, None, (2, 0), None, None, None, None, None],
                  vel=0.32)
    night.bass(bass, ((0, 12),), vel=0.36)
    night.drums(perc, {**HEART, 12: [(3, 0.1), (9, 0.1)]})
    night.melody(sax, "-.12 g4.6 eb4.6 c5.6 ab4.6 bb4.9 -.3 bb4.3 eb5.3 d5.2 c5.1 bb4.3 g4.9 -.3 "
                 "ab4.3 c5.3 eb5.6 d5.9 -.3", 0, vel=0.46, octave=-1)
    return pc.build()


REGIONS_B = {"collines_de_fer": collines_de_fer, "foret_des_racines": foret_des_racines,
             "grand_fleuve": grand_fleuve, "hautes_terres": hautes_terres, "gue_et_camp": gue_et_camp}
