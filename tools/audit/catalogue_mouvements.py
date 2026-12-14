#!/usr/bin/env python3
"""Prépare un passage natif de toutes les fiches ; signale les modèles absents sans les inventer."""
import collections
import importlib.util
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location('animations', Path(__file__).with_name('animations.py'))
audit = importlib.util.module_from_spec(spec)
spec.loader.exec_module(audit)


def build():
    report = audit.inventory()
    fighters = audit.load('data/battle/combattants.json')
    formation = audit.load('data/battle/formation.json')
    cases = []
    missing = []
    for row in report['techniques']:
        contexts = sorted(row['contextes'], key=lambda c: (c['combattant'] != 'kame', c['combattant']))
        chosen = None
        for context in contexts:
            if (context['route'].startswith(('Mixamo', 'Attaque native', 'Nuée'))
                    or (context.get('immobile') and context.get('figure'))):
                who = context['combattant']
                if who not in fighters:
                    who = formation['profils'].get(who, {}).get('source', '')
                if who in fighters:
                    chosen = [who, row['id'], context['arme'], 'personnage']
                    break
        if chosen is None:
            # Banc technique explicite, jamais présenté comme le personnage manquant.
            chosen = ['garde_essomba', row['id'], row.get('arme', ''), 'banc_squelette']
            missing.append({'technique': row['id'], 'combattants': sorted({
                c['combattant'] for c in contexts}), 'raison': 'figure ou affectation absente'})
        cases.append(chosen)
    out = ROOT / 'build/qualite_catalogue.json'
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps({'cas': cases, 'modeles_absents': missing}, ensure_ascii=False, indent=2)+'\n')
    print(json.dumps({'total': len(cases), 'preuves': dict(collections.Counter(c[3] for c in cases)),
                      'sortie': str(out)}, ensure_ascii=False))


if __name__ == '__main__':
    build()
