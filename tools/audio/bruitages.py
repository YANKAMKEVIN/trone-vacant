"""Bruitages faits dans KH Music Pro : interface (« lumière du laiton ») et coups du combat.

Un seul projet par famille ; chaque son commence sur une mesure et porte un repère de la règle à
son nom. `importer.py --reperes` découpe l'export WAV d'un repère au suivant et retire le silence.
4/4 à 120 : une mesure = 2 s, un pas = 0,125 s.
"""
from __future__ import annotations

from khm import Track, project

BAR = 16


def _sons(sons: list, tracks: dict, name: str) -> dict:
    markers = []
    for i, (nom, fn) in enumerate(sons):
        s0 = i * BAR
        markers.append({"s": s0, "name": nom})
        fn(s0, tracks)
    markers.append({"s": len(sons) * BAR, "name": "fin"})
    return project(name, 120, 4, 4, len(sons) * BAR, list(tracks.values()), markers=markers, rev_size=1.6)


def interface() -> dict:
    t = {
        "mar": Track("Balafon (marimba)", "r_omarimba", fx={"vol": 0.75, "rev": 0.12}),
        "glk": Track("Glockenspiel", "r_oglock", fx={"vol": 0.45, "rev": 0.18}),
        "harp": Track("Kora (harpe)", "r_oharp", fx={"vol": 0.7, "rev": 0.15}),
        "bell": Track("Cloches", "r_obells", fx={"vol": 0.4, "rev": 0.2}),
        "perc": Track("Percussions", kit="percussion", fx={"vol": 0.6, "rev": 0.08}),
    }

    def focus(s, t): t["mar"].note(81, s, 0.5, 0.42)
    def valider(s, t):
        t["mar"].note(74, s, 0.6, 0.6); t["mar"].note(81, s + 0.5, 1, 0.66); t["glk"].note(93, s + 0.5, 1, 0.3)
    def annuler(s, t):
        t["mar"].note(69, s, 0.6, 0.5); t["mar"].note(62, s + 0.6, 1, 0.45)
    def menu_ouvrir(s, t):
        for k, p in enumerate((62, 65, 69, 74)):
            t["harp"].note(p, s + k * 0.3, 3, 0.45 + 0.05 * k)
        t["glk"].note(86, s + 0.9, 2, 0.25)
    def menu_fermer(s, t):
        for k, p in enumerate((74, 69, 65, 62)):
            t["harp"].note(p, s + k * 0.3, 3, 0.5 - 0.04 * k)
    def tour(s, t):
        t["bell"].note(86, s, 4, 0.4); t["glk"].note(93, s + 0.25, 3, 0.25)
    def erreur(s, t):
        t["mar"].chord((50, 51), s, 1, 0.55); t["perc"].hit(2, s, 0.5)
    sons = [("ui_focus", focus), ("ui_valider", valider), ("ui_annuler", annuler),
            ("ui_menu_ouvrir", menu_ouvrir), ("ui_menu_fermer", menu_fermer), ("ui_tour", tour),
            ("ui_erreur", erreur)]
    return _sons(sons, t, "Bruitages — interface")


def combat() -> dict:
    t = {
        "war": Track("Tambours (studio)", kit="studio", fx={"vol": 0.8, "rev": 0.12, "eqHigh": -3}),
        "perc": Track("Percussions", kit="percussion", fx={"vol": 0.75, "rev": 0.1}),
        "timp": Track("Timbales", "r_otimpani", fx={"vol": 0.7, "rev": 0.18}),
        "brass": Track("Cuivres (accents)", "r_obrassstac", fx={"vol": 0.55, "rev": 0.18}),
        "bell": Track("Cloches", "r_obells", fx={"vol": 0.45, "rev": 0.2}),
        "glk": Track("Glockenspiel", "r_oglock", fx={"vol": 0.4, "rev": 0.25}),
        "harp": Track("Kora (harpe)", "r_oharp", fx={"vol": 0.6, "rev": 0.3}),
        "choir": Track("Chœur", "r_choir", fx={"vol": 0.4, "rev": 0.35}),
    }

    def coup(variant):
        tom, darb = ((5, 8), (10, 9), (5, 9))[variant]
        def f(s, t):
            t["war"].hit(0, s, 0.95); t["war"].hit(tom, s, 0.8); t["perc"].hit(darb, s, 0.9)
            t["perc"].hit(0, s, 0.7)
        return f
    def critique(s, t):
        coup(0)(s, t); t["timp"].note(38, s, 4, 0.9); t["brass"].chord((50, 57, 62), s, 1.5, 0.75)
        t["war"].hit(13, s, 0.5)
    def garde(s, t):
        t["perc"].hit(10, s, 0.9); t["perc"].hit(15, s, 0.6); t["war"].hit(6, s, 0.8)
        t["bell"].chord((93, 94), s, 1, 0.35)
    def soin(s, t):
        for k, p in enumerate((62, 66, 69, 74, 78, 81, 86)):
            t["harp"].note(p, s + k * 0.35, 4, 0.4 + 0.03 * k)
        t["glk"].chord((86, 90), s + 2.4, 4, 0.3); t["choir"].chord((62, 66, 69), s + 0.5, 6, 0.35)
    def ko(s, t):
        for k in range(6):
            t["timp"].note(38 - k, s + k * 0.5, 0.6, 0.6 - 0.05 * k)
        t["brass"].chord((38, 45), s + 3, 2, 0.6); t["perc"].hit(0, s + 3, 0.8); t["war"].hit(0, s + 3, 0.8)
    sons = [("coup_1", coup(0)), ("coup_2", coup(1)), ("coup_3", coup(2)), ("coup_critique", critique),
            ("garde", garde), ("soin", soin), ("ko", ko)]
    return _sons(sons, t, "Bruitages — combat")
