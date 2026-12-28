#!/usr/bin/env python3
"""Refuser une session incomplète ou accélérée avant d’en examiner le film."""
import json
from pathlib import Path
import sys


def check(folder: Path) -> None:
    report = json.loads((folder / 'session.json').read_text())
    log = (folder / 'film.log').read_text(errors='replace')
    assert report.get('terminee', True), 'point intermédiaire, pas une session terminée'
    assert not report.get('suite_restante', []), 'chapitres encore à parcourir'
    assert all(phase['bot'].get('ok') for phase in report.get('phases_precedentes', [])), 'phase antérieure en échec'
    assert report['bot'].get('ok'), report['bot'].get('problems')
    assert report['bot'].get('cinematiques') == [], 'cinématique passée'
    assert report['vitesse'] == report['vitesse_combat'] == 1, 'film accéléré'
    assert not report['pause_photo'] and not report['essai_humain']
    assert not report['controle_headless'], 'un contrôle sans rendu ne valide pas le film'
    assert len(report['reperes']) > 20, 'récit incomplet'
    assert not any(tag in log for tag in ('SCRIPT ERROR', 'SHADER ERROR', 'SESSION_INCOMPLETE',
                                         'introuvable dans ce lieu : la scène reprend.'))
    if report['bot'].get('heros') == 'kame' and 'chapitre1.fini' in report['bot'].get('flags', []):
        assert 'kame_adulte' in report['bot'].get('modele', ''), 'raccord adulte manquant'
    print('SESSION valide : progression, vitesse, repères et journaux ; revue artistique encore à faire')


if __name__ == '__main__':
    check(Path(sys.argv[1]))
