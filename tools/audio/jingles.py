"""Jingles de fin de combat : victoire (fanfare en ré majeur) et défaite (descente en ré mineur)."""
from __future__ import annotations

from harmonie import Humain
from khm import Track, project


def victoire() -> dict:
    h = Humain(3)
    tp = Track("Trompettes", "r_otrumpet", fx={"vol": 0.68, "rev": 0.3, "pan": 0.1})
    horn = Track("Cors", "r_ohorn", fx={"vol": 0.6, "rev": 0.32, "pan": -0.15})
    strings = Track("Cordes", "r_ostrings", fx={"vol": 0.5, "rev": 0.35})
    bass = Track("Contrebasses", "r_obass", fx={"vol": 0.5, "rev": 0.3})
    harp = Track("Kora (harpe)", "r_oharp", fx={"vol": 0.5, "rev": 0.4, "pan": -0.3})
    glock = Track("Glockenspiel", "r_oglock", fx={"vol": 0.32, "rev": 0.45, "pan": 0.3})
    timp = Track("Timbales", "r_otimpani", fx={"vol": 0.62, "rev": 0.3})
    perc = Track("Percussions", kit="percussion", fx={"vol": 0.45, "rev": 0.25})
    # Fanfare (4/4, en pas de double-croche) : appel la-ré-fa#-la, puis cadence sur ré.
    line = [(69, 0, 1.6), (74, 2, 1.6), (78, 4, 1.6), (81, 6, 5.5), (79, 12, 1.6), (78, 14, 1.6),
            (76, 16, 2.6), (78, 19, 0.9), (74, 20, 20)]
    for p, s, l in line:
        tp.note(p, s, l, h.v(0.72))
    for p, s, l in [(62, 0, 5.8), (66, 6, 5.8), (67, 12, 3.8), (69, 16, 3.8), (66, 20, 20)]:
        horn.note(p, s, l, h.v(0.62))
    for chord, s, l in [((62, 66, 69), 0, 7.8), ((62, 67, 71), 8, 3.8), ((61, 64, 69), 12, 7.8),
                        ((62, 66, 69, 74), 20, 20)]:
        strings.chord(chord, s, l, 0.55)
    for p, s, l in [(38, 0, 7.8), (43, 8, 3.8), (45, 12, 7.8), (38, 20, 20)]:
        bass.note(p, s, l, 0.6)
    # Glissando de kora vers l'accord final (gamme de ré majeur).
    scale = [62, 64, 66, 67, 69, 71, 73, 74, 76, 78, 79, 81, 83, 85, 86]
    for k, p in enumerate(scale):
        harp.note(p, 16 + k * (4 / len(scale)), 3, 0.35 + 0.02 * k)
    for p in (86, 90, 93):
        glock.note(p, 20, 8, 0.5)
    for s, v in [(0, 0.7), (6, 0.55), (12, 0.5)]:
        timp.note(38 if s != 6 else 33, s, 4, v)
    for k in range(6):
        timp.note(33, 16 + k * 0.66, 0.66, 0.35 + 0.06 * k)
    timp.note(38, 20, 8, 0.8)
    for s in (0, 6, 12, 20):
        perc.hit(0, s, 0.6)
    perc.hit(13, 20, 0.5)
    return project("Victoire", 100, 4, 4, 40, [tp, horn, strings, bass, harp, glock, timp, perc],
                   rev_size=2.8)


def defaite() -> dict:
    h = Humain(5)
    horn = Track("Cor", "r_ohorn", fx={"vol": 0.6, "rev": 0.42})
    cellos = Track("Violoncelles", "r_ocellos", fx={"vol": 0.55, "rev": 0.4, "pan": -0.1})
    bass = Track("Contrebasses", "r_obass", fx={"vol": 0.5, "rev": 0.4})
    choir = Track("Chœur", "r_choir", fx={"vol": 0.3, "rev": 0.5, "eqHigh": -4})
    harp = Track("Kora (harpe)", "r_oharp", fx={"vol": 0.42, "rev": 0.5, "pan": 0.3})
    timp = Track("Timbales", "r_otimpani", fx={"vol": 0.5, "rev": 0.4})
    # 4/4 à 60 : une double-croche = 0,25 s. Le thème du trône, brisé : la-sol-fa-mi… ré.
    for p, s, l in [(69, 0, 3.8), (67, 4, 3.8), (65, 8, 3.8), (64, 12, 3.8), (62, 16, 14)]:
        horn.note(p, s, l, h.v(0.55))
    for chord, s, l in [((50, 57), 0, 7.8), ((46, 53), 8, 7.8), ((45, 52), 16, 3.8), ((50, 53), 20, 12)]:
        cellos.chord(chord, s, l, 0.5)
    for p, s, l in [(38, 0, 7.8), (34, 8, 7.8), (33, 16, 3.8), (38, 20, 12)]:
        bass.note(p, s, l, 0.55)
    choir.chord((62, 65, 70), 8, 7.8, 0.35)
    choir.chord((62, 65, 69), 20, 12, 0.32)
    for k, p in enumerate((81, 77, 74, 69, 65, 62)):
        harp.note(p, 20 + k * 0.5, 6, 0.4 - 0.04 * k)
    for k in range(8):
        timp.note(38, k * 0.5, 0.5, 0.18 + 0.03 * k)
    timp.note(38, 4, 6, 0.5)
    timp.note(38, 20, 8, 0.4)
    return project("Défaite", 60, 4, 4, 32, [horn, cellos, bass, choir, harp, timp], rev_size=3.4)
