"""« La Lance et le Lion » : musique de combat (boucle de 24 mesures en 12/8, ~76 s).

Le combat est au tour par tour : une énergie tenue plutôt qu'une course. Polyrythmie du 12/8
(cloche, congas, bongos), grosse caisse et toms en tambours de guerre, ostinato de cordes en
spiccato, cuivres en coups d'accent, et le thème du trône repris en héroïque par cor et
trompette (section B). Section C : trémolos, violons, balafon. Ré mineur, retour par la.
"""
from __future__ import annotations

from harmonie import BELL, CHORDS, E, Humain, melody, voicing
from khm import Track, project

BAR = 24
A_SEC = ["Dm", "Dm", "Bb", "C", "Dm", "Dm", "Bb", "A"]
B_SEC = ["Dm", "Bb", "Gm", "A", "Dm", "F", "Gm", "A"]
C_SEC = ["Bb", "C", "Dm", "Dm", "Bb", "C", "A", "A"]
PROG = A_SEC + B_SEC + C_SEC
# Ostinato des cordes graves : intervalle au-dessus de la fondamentale, croche par croche.
OSTINATO = [0, 0, 12, 0, 7, 0, 0, 0, 12, 0, 7, 10]
# Thème du trône, en héroïque (section B).
HERO = [
    (69, 3), (74, 3), (72, 2), (70, 1), (69, 3),
    (70, 6), (69, 2), (67, 1), (65, 3),
    (67, 3), (70, 3), (74, 5), (72, 1),
    (70, 3), (69, 6), (64, 1), (67, 1), (69, 1),
    (74, 3), (77, 3), (76, 2), (74, 1), (76, 3),
    (77, 3), (76, 2), (74, 1), (72, 6),
    (70, 3), (74, 3), (79, 4), (77, 1), (76, 1),
    (76, 6), (73, 3), (69, 3),
]
# Ligne des violons (section C), au-dessus des trémolos.
VIOLINS = [
    (77, 6), (74, 3), (77, 3), (79, 6), (76, 3), (72, 3),
    (74, 3), (76, 3), (77, 3), (81, 3), (81, 9), (79, 1), (77, 1), (76, 1),
    (77, 6), (82, 6), (79, 6), (84, 6),
    (81, 9), (79, 3), (76, 6), (73, 6),
]


def _percussions(perc: Track, war: Track, h: Humain) -> None:
    for b, name in enumerate(PROG):
        s0 = b * BAR
        sec = b // 8
        for e in BELL:                                   # cloche (claves)
            perc.hit(10, s0 + e * E, h.v(0.5 if e in (0, 7) else 0.38))
        for e in range(12):                              # shaker
            perc.hit(12, s0 + e * E, h.v(0.3 if e % 3 == 0 else 0.2, 0.04))
        perc.hit(0, s0, h.v(0.75))                       # tumba
        perc.hit(0, s0 + 9 * E, h.v(0.6))
        perc.hit(1, s0 + 3 * E, h.v(0.6))                # conga ouverte
        perc.hit(1, s0 + 6 * E, h.v(0.55))
        perc.hit(2, s0 + 4 * E, h.v(0.4))                # conga étouffée
        perc.hit(2, s0 + 10 * E, h.v(0.42))
        if b % 4 == 3:                                   # roulement de bongos en fin de phrase
            for k, e in enumerate((8, 9, 10, 11)):
                perc.hit(5 if k % 2 else 4, s0 + e * E, h.v(0.5 + 0.08 * k))
        # Tambours de guerre : grosse caisse sur 1 et 3, toms qui montent en section C.
        war.hit(0, s0, h.v(0.85))
        war.hit(0, s0 + 12, h.v(0.7))
        if sec >= 1:
            war.hit(5, s0 + 6, h.v(0.55))
            war.hit(5, s0 + 18, h.v(0.5))
        if sec == 2:
            war.hit(10, s0 + 9 * E, h.v(0.5))
            war.hit(11, s0 + 11 * E, h.v(0.5))
        if b == 16:
            war.hit(13, s0, 0.55)


def build() -> dict:
    h = Humain(11)
    spic = Track("Cordes graves (spiccato)", "r_ospic", fx={"vol": 0.62, "rev": 0.2, "pan": -0.1})
    bass = Track("Contrebasses", "r_obass", fx={"vol": 0.5, "rev": 0.2})
    strings = Track("Cordes", "r_ostrings", fx={"vol": 0.36, "rev": 0.3, "pan": 0.1})
    trem = Track("Trémolos", "r_otrem", fx={"vol": 0.4, "rev": 0.3, "pan": 0.2})
    violins = Track("Violons", "r_oviolin", fx={"vol": 0.5, "rev": 0.32, "pan": 0.25})
    horn = Track("Cors (thème)", "r_ohorn", fx={"vol": 0.62, "rev": 0.3, "pan": -0.15})
    trumpet = Track("Trompette", "r_otrumpet", fx={"vol": 0.5, "rev": 0.3, "pan": 0.15})
    stabs = Track("Cuivres (accents)", "r_obrassstac", fx={"vol": 0.5, "rev": 0.25})
    balafon = Track("Balafon (marimba)", "r_omarimba", fx={"vol": 0.42, "rev": 0.22, "pan": 0.35})
    timp = Track("Timbales", "r_otimpani", fx={"vol": 0.58, "rev": 0.3})
    perc = Track("Percussions", kit="percussion", fx={"vol": 0.55, "rev": 0.18})
    war = Track("Tambours de guerre", kit="studio", fx={"vol": 0.5, "rev": 0.25, "eqHigh": -4})

    for b, name in enumerate(PROG):
        s0 = b * BAR
        sec = b // 8
        tones, root = CHORDS[name]
        for i, iv in enumerate(OSTINATO):
            pitch = root + 12 + iv
            if name == "A" and iv == 10:
                pitch = root + 12 + 7
            spic.note(pitch, s0 + i * E, E * 0.9, h.v(0.72 if i % 3 == 0 else 0.55))
        bass.note(root, s0, BAR - 0.5, h.v(0.6, 0.03))
        if sec >= 1:
            strings.chord(voicing(name, 57), s0, BAR - 0.3, h.v(0.45, 0.04))
        # Cuivres : accent sur le 1, réponse sur la 4e croche pointée.
        stabs.chord(voicing(name, 55), s0, 2, h.v(0.62))
        if sec != 1:
            stabs.chord(voicing(name, 55), s0 + 9 * E, 2, h.v(0.5))
        if sec == 2:
            trem.chord(voicing(name, 62), s0, BAR - 0.3, h.v(0.5, 0.04))
            tones_hi = [t + 24 for t in tones]
            for e in range(12):
                balafon.note(tones_hi[(e * 2) % 3] + (12 if e % 6 == 5 else 0), s0 + e * E, 1.5,
                             h.v(0.5 if e % 3 == 0 else 0.38))
        timp.note(root if root >= 33 else root + 12, s0, 4, h.v(0.6))
    end = melody(horn, HERO, 8 * BAR, vel=0.72, hum=h)
    melody(trumpet, [(p + 12 if p < 70 else p, d) for p, d in HERO[16:]], 12 * BAR, vel=0.55, hum=h)
    assert end == 16 * BAR
    melody(violins, VIOLINS, 16 * BAR, vel=0.6, hum=h)
    for k in range(8):                                   # roulement de timbales vers la reprise
        timp.note(33, 23 * BAR + 8 + k * 2, 2, 0.3 + 0.05 * k)
    _percussions(perc, war, h)
    tracks = [spic, bass, strings, trem, violins, horn, trumpet, stabs, balafon, timp, perc, war]
    return project("La Lance et le Lion — combat", 114, 12, 8, len(PROG) * BAR, tracks,
                   loop_bars=len(PROG), rev_size=2.6)
