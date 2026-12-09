"""« Le Trône vacant » : thème de la salle du trône (boucle de 16 mesures en 12/8).

Grave et majestueux, la nuit, un trône vide : une kora (harpe) tisse le 12/8, un cor chante le
thème (repris dans le combat), cordes et chœur en nappe, balafon (marimba) en hémiole, tumba
en battement de cœur. Ré mineur ; la dernière mesure (la) relance la boucle sur ré.
"""
from __future__ import annotations

from harmonie import BELL, CHORDS, E, KORA, Humain, melody, voicing
from khm import Track, project

BAR = 24
PROG = ["Dm", "Dm", "Bb", "C", "Dm", "Bb", "Gm", "A", "Dm", "F", "Gm", "A", "Bb", "C", "Gm", "A"]
# Thème du cor (mesures 5 à 12), en croches : la cellule « la, ré, do-si♭, la » revient dans le combat.
THEME = [
    (69, 3), (74, 3), (72, 2), (70, 1), (69, 3),            # Dm
    (70, 6), (69, 2), (67, 1), (65, 3),                      # B♭
    (67, 3), (70, 3), (74, 5), (72, 1),                      # Gm
    (70, 3), (69, 9),                                        # A
    (69, 3), (74, 3), (76, 2), (77, 1), (76, 3),             # Dm
    (77, 3), (76, 2), (74, 1), (72, 6),                      # F
    (70, 3), (74, 3), (79, 4), (77, 1), (76, 1),             # Gm
    (76, 6), (73, 3), (69, 3),                               # A
]
# Réponse de la flûte (mesures 13 à 16).
ANSWER = [
    (None, 3), (77, 1), (79, 1), (81, 1), (82, 3), (81, 2), (77, 1),   # B♭
    (79, 6), (76, 3), (72, 3),                                         # C
    (74, 6), (70, 3), (67, 3),                                         # Gm
    (69, 9), (None, 3),                                                # A
]


def build() -> dict:
    h = Humain(7)
    kora = Track("Kora (harpe)", "r_oharp", fx={"vol": 0.62, "pan": -0.25, "rev": 0.32})
    bass = Track("Contrebasses", "r_obass", fx={"vol": 0.55, "rev": 0.25})
    cellos = Track("Violoncelles", "r_ocellos", fx={"vol": 0.5, "pan": -0.1, "rev": 0.3})
    strings = Track("Cordes", "r_ostrings", fx={"vol": 0.42, "pan": 0.15, "rev": 0.38})
    choir = Track("Chœur", "r_choir", fx={"vol": 0.34, "rev": 0.45, "eqHigh": -3})
    horn = Track("Cor (thème)", "r_ohorn", fx={"vol": 0.66, "pan": 0.1, "rev": 0.35})
    flute = Track("Flûte", "r_oflute", fx={"vol": 0.5, "pan": 0.3, "rev": 0.4})
    balafon = Track("Balafon (marimba)", "r_omarimba", fx={"vol": 0.4, "pan": 0.35, "rev": 0.3})
    timp = Track("Timbales", "r_otimpani", fx={"vol": 0.55, "rev": 0.35})
    perc = Track("Tambours", kit="percussion", fx={"vol": 0.5, "rev": 0.25, "pan": -0.05})

    for b, name in enumerate(PROG):
        s0 = b * BAR
        tones, root = CHORDS[name]
        # Kora : tout le morceau, plus douce dans l'introduction.
        base = 0.42 if b < 4 else 0.5
        for i, (deg, octv) in enumerate(KORA):
            accent = 0.12 if i % 3 == 0 else 0.0
            kora.note(tones[deg] + 12 * octv, s0 + i * E, E * 1.6, h.v(base + accent))
        # Basses : la fondamentale tenue, les violoncelles en quinte.
        bass.note(root, s0, BAR - 0.5, h.v(0.55, 0.03))
        cellos.chord([root + 12, root + 19], s0, BAR - 0.5, 0.5)
        if b >= 4:
            strings.chord(voicing(name, 57), s0, BAR - 0.3, h.v(0.45, 0.04))
        if 8 <= b < 12:
            choir.chord(voicing(name, 62), s0, BAR - 0.5, h.v(0.4, 0.03))
        # Balafon en hémiole (trois noires contre deux noires pointées), seconde moitié.
        if b >= 8:
            for k, deg in enumerate((2, 1, 0)):
                balafon.note(tones[deg] + 24, s0 + k * 8, 3, h.v(0.42))
        # Battement de cœur : tumba sur les temps 1 et 3, conga étouffée en fantôme.
        perc.hit(0, s0, h.v(0.62 if b >= 4 else 0.5))
        perc.hit(0, s0 + 12, h.v(0.5 if b >= 4 else 0.4))
        if b >= 4:
            perc.hit(2, s0 + 10, h.v(0.28))
            perc.hit(2, s0 + 22, h.v(0.3))
        if b >= 8:
            for e in BELL:
                perc.hit(12, s0 + e * E, h.v(0.22, 0.04))
    melody(horn, THEME, 4 * BAR, vel=0.62, hum=h)
    melody(flute, ANSWER, 12 * BAR, vel=0.55, hum=h)
    # Timbales : l'entrée du thème, la tension avant chaque reprise.
    timp.note(38, 4 * BAR, 6, 0.6)
    timp.note(33, 7 * BAR + 18, 6, 0.45)
    timp.note(33, 11 * BAR + 18, 6, 0.5)
    for k in range(6):
        timp.note(33, 15 * BAR + 12 + k * 2, 2, 0.25 + 0.05 * k)
    tracks = [kora, bass, cellos, strings, choir, horn, flute, balafon, timp, perc]
    return project("Le Trône vacant — salle du trône", 81, 12, 8, len(PROG) * BAR, tracks,
                   loop_bars=len(PROG), rev_size=3.4)
