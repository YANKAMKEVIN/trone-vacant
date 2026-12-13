#!/usr/bin/env python3
"""Inventaire statique reproductible : plans résolus, clips déclarés, risques à vérifier.
Ne juge pas le rendu et ne prétend pas simuler le moteur ou la disponibilité des clips SCN.
"""
import argparse
import collections
import copy
import csv
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def load(name):
    return json.loads((ROOT / name).read_text())


def clean(data):
    return {key: value for key, value in data.items() if not key.startswith('_')}


def strings(value):
    if isinstance(value, str):
        yield value
    elif isinstance(value, dict):
        for item in value.values():
            yield from strings(item)
    elif isinstance(value, list):
        for item in value:
            yield from strings(item)


def matches(condition, ident, tech):
    for key, want in condition.items():
        allowed = want if isinstance(want, list) else [want]
        if key == 'mot':
            if not any(word in ident for word in allowed):
                return False
        elif key not in tech or str(tech[key]) not in [str(w) for w in allowed]:
            return False
    return True


def plan_for(staging, ident, tech, weapon=''):
    """Ordre de fusion de BattleStaging.plan_for, sans imprégnation dynamique."""
    own = staging['techniques'].get(ident, {})
    fields = dict(tech)
    if 'arme' not in fields and weapon and tech.get('categorie') == 'frapper':
        fields['arme'] = weapon
    family = next((r['famille'] for r in staging['regles']
                   if matches(r.get('si', {}), ident, fields)), 'coup')
    family = own.get('famille', family)
    plan = copy.deepcopy(staging['base'])
    plan.update(copy.deepcopy(staging['familles'].get(family, {})))
    plan.update(copy.deepcopy(own))
    plan['famille'] = family
    if 'coups' not in own and tech.get('coups', 1) > 1:
        plan['coups'] = tech['coups']
    scene = staging['liees'].get(ident, {})
    if not scene and tech.get('categorie') == 'liee':
        scene = staging['liees'].get('modele', {})
    if scene:
        plan.update(famille='liee', couleur=scene.get('couleur', plan['couleur']),
                    temps=scene.get('temps', []))
    return plan


def gesture_usages(gesture, weapon, clips):
    if gesture in ['melee', 'estoc', 'bond', 'charge_longue']:
        usage = 'frappe_' + weapon
        return [usage if usage in clips['usages'] else 'frappe']
    if gesture in ['incantation', 'tir']:
        return [gesture]
    return []


def context(profile, weapon, plan, models, swarms, clips):
    figure = profile.get('figure', '')
    model = models.get(figure, {})
    human = figure == 'kame' or (bool(model) and model.get('squelette', 'mixamo') == 'mixamo')
    gestures = [b['geste'] for b in plan.get('temps', []) if 'geste' in b and b.get('qui') == 'acteur']
    if 'temps' not in plan:
        gestures = [plan['geste']]
    usages = sorted({u for g in gestures for u in gesture_usages(g, weapon, clips)})
    if human:
        route = 'Mixamo commun (déclaré ; chargement SCN non vérifié)'
        body_clips = [clips['usages'][u] for u in usages]
    elif figure in swarms:
        route, body_clips = 'Nuée shader et déplacement global', []
    elif model:
        attack_gesture = any(g in ['melee', 'estoc', 'bond', 'charge_longue'] for g in gestures)
        body_clips = [model['clips']['attack']] if attack_gesture and 'attack' in model.get('clips', {}) else []
        route = 'Attaque native' if body_clips else 'Transformation globale sans clip adapté'
    else:
        route, body_clips = 'Figure absente : volume neutre et transformation globale', []
    if not human:
        usages = []
    return {'figure': figure, 'arme': weapon, 'route': route, 'usages': usages,
            'clips': body_clips, 'impacts_declares_s': {u: clips['impacts'].get(u) for u in usages}}


def inventory():
    source_names = ['data/battle/techniques.json', 'data/battle/formation.json',
                    'data/battle/mises_en_scene.json', 'data/battle/partitions.json',
                    'data/battle/combattants.json', 'data/personnages/clips_combat.json',
                    'data/personnages/modeles.json', 'data/progression/maitrise.json',
                    'data/battle/timing.json', 'data/battle/nuees.json',
                    'game/battle/battle_director.gd', 'game/battle/partition_play.gd',
                    'game/battle/attack_turn.gd', 'game/characters/combat_clips.gd',
                    'game/player/kame_model.gd', 'core/battle/battle_staging.gd',
                    'game/deux_d/battle_stage_2d.gd', 'game/deux_d/combat_poses_2d.gd',
                    'data/deux_d/figures.json', 'game/battle/battle_stage.gd',
                    'game/battle/battle_figure.gd', 'game/battle/battle_gestures.gd',
                    'game/battle/linked_play.gd', 'core/battle/battle_choreography.gd']
    techniques = clean(load(source_names[0]))
    formation = load(source_names[1])
    sources = {i: source_names[0] for i in techniques}
    for ident, tech in formation['techniques'].items():
        assert ident not in techniques, ident
        techniques[ident] = tech
        sources[ident] = source_names[1]
    staging, partitions = load(source_names[2]), load(source_names[3])['techniques']
    fighters, clips = clean(load(source_names[4])), load(source_names[5])
    models, swarms = clean(load(source_names[6])), clean(load('data/battle/nuees.json'))
    for ident, spec in formation['profils'].items():
        fighters[ident] = dict(fighters[spec['source']], **{k: v for k, v in spec.items() if k != 'source'})
    assignments = collections.defaultdict(set)
    for who, profile in fighters.items():
        moves = set(profile.get('techniques', []))
        moves.add(profile.get('frapper', ''))
        moves.update('frapper_' + w for w in profile.get('armes', []))
        assignments[who].update(moves)
    for branch in load(source_names[7])['branches'].values():
        who = branch.get('combattant', '')
        assignments[who].update(set(strings(branch)) & techniques.keys())
    for ident, tech in techniques.items():
        for who in tech.get('participants', []):
            assignments[who].add(ident)
    for who, moves in formation.get('prets', {}).items():
        assignments[who].update(moves)
    references = collections.defaultdict(set)
    for path in sorted((ROOT / 'data').rglob('*.json')):
        rel = path.relative_to(ROOT).as_posix()
        if '/i18n/' in rel or rel in [source_names[0], source_names[2]]:
            continue
        for ident in set(strings(json.loads(path.read_text()))) & techniques.keys():
            references[ident].add(rel)
    rows = []
    max_hits = load(source_names[8])['coups_max']
    for ident, tech in techniques.items():
        plan = plan_for(staging, ident, tech)
        beats = partitions.get(ident, [{'geste': 'coup'}])
        contexts = []
        for who, moves in sorted(assignments.items()):
            if ident not in moves or who not in fighters:
                continue
            profile = fighters[who]
            weapons = profile.get('armes', [])
            weapons = [tech['arme']] if 'arme' in tech else (weapons or [''])
            for weapon in weapons:
                resolved = plan_for(staging, ident, tech, weapon)
                ctx = context(profile, weapon, resolved, models, swarms, clips)
                ctx.update(combattant=who, immobile=bool(profile.get('immobile', False)),
                           famille=resolved['famille'], geste='chronologie_liee' if 'temps' in resolved else resolved['geste'])
                contexts.append(ctx)
        gestures = [b['geste'] for b in plan.get('temps', []) if 'geste' in b]
        damaging = 'puissance' in tech
        eligible = damaging and not tech.get('cible', '').startswith('allie') and tech.get('cible') != 'soi'
        prompts = (1 if tech.get('categorie') == 'liee' else min(max_hits, max(1, tech.get('coups', 1)))) if eligible else 0
        flags = []
        if tech.get('coups', 1) > 1 and tech.get('categorie') != 'liee':
            flags.append('MULTI_CLIP_REJOUE_OU_FX_REPETES')
        if eligible and tech.get('coups', 1) > prompts:
            flags.append('TOUCHERS_MOINS_NOMBREUX_QUE_COUPS_LOGIQUES')
        if tech.get('categorie') == 'ennemi' and tech.get('coups', 1) > 1 and ident not in partitions:
            flags.append('MULTI_ENNEMI_SANS_PARTITION_DEDIEE')
        if plan['geste'] in ['soi', 'cri'] and 'temps' not in plan:
            flags.append('CORPS_TRANSFORME_SANS_CLIP_SQUELETTE')
        if 'sol' in [b['geste'] for b in beats]:
            flags.append('SOL_ONDE_A_IMPACT_GESTE_A_DIFFERENCIER')
        if any('Figure absente' in c['route'] for c in contexts):
            flags.append('AU_MOINS_UN_PROFIL_SANS_FIGURE')
        if any(c['arme'] and c['arme'] not in ['lance', 'sabre', 'masse']
               and c['usages'] == ['frappe'] and c['route'].startswith('Mixamo') for c in contexts):
            flags.append('ARME_SANS_ALIAS_CLIP_SPECIALISE')
        if any(c['arme'] in ['fronde', 'arbalete', 'harpon'] and 'tir' in c['usages']
               and c['route'].startswith('Mixamo') for c in contexts):
            flags.append('TIR_ARC_REUTILISE_POUR_AUTRE_ARME')
        if not contexts:
            flags.append('AFFECTATION_NON_DEDUITE_DES_PROFILS_ET_MAITRISES')
        lot = ('L5' if tech.get('categorie') == 'liee' else
               'L6' if any(not c['route'].startswith('Mixamo') for c in contexts) else
               'L4' if ident in partitions else
               'L3' if plan['geste'] in ['incantation', 'soi', 'cri'] else
               'L2' if plan['geste'] == 'tir' else 'L1')
        row = dict(lot_principal_propose=lot, id=ident, nom=tech.get('nom', ident), categorie=tech.get('categorie', ''),
                   source=sources[ident], famille=plan['famille'], geste='chronologie_liee' if 'temps' in plan else plan['geste'],
                   arme=tech.get('arme', ''), cible=tech.get('cible', ''),
                   coups_logiques=tech.get('coups', 1), coups_plan=plan['coups'],
                   touchers_offensifs_si_allie=prompts, partition=[b['geste'] for b in beats],
                   anticipation_plan_s=plan['anticipation'], trajet=plan['trajet'],
                   surcharge_scene=ident in staging['techniques'],
                   choregraphie_liee=ident in staging['liees'], recalage_liee_runtime='temps' in plan,
                   gestes_liee=gestures,
                   gestes_par_role={role: [b['geste'] for b in plan.get('temps', [])
                                          if b.get('qui') == role and 'geste' in b]
                                    for role in ['acteur', 'partenaire', 'cibles', 'equipe']},
                   contextes=contexts, alertes=flags, references=sorted(references[ident]), plan=plan)
        rows.append(row)
    painted = []
    for who, figure in load('data/deux_d/figures.json')['figures'].items():
        for weapon, sheet in figure.get('combat', {}).items():
            asset = sheet.get('planche', '')
            painted.append({'figure': who, 'arme': weapon, 'planche': asset,
                            'poses': list(sheet.get('gestes', {})),
                            'fichier_present': (ROOT / asset.removeprefix('res://')).is_file()})
    fingerprints = {p: hashlib.sha256((ROOT / p).read_bytes()).hexdigest() for p in source_names}
    return {'methode': 'Audit statique ; résolution Python miroir de BattleStaging ; sans rendu ni exécution Godot.',
            'empreintes_sources_sha256': fingerprints,
            'total': len(rows), 'categories': dict(collections.Counter(r['categorie'] for r in rows)),
            'familles': dict(collections.Counter(r['famille'] for r in rows)),
            'gestes_hors_liees': dict(collections.Counter(r['geste'] for r in rows if not r['choregraphie_liee'])),
            'surcharges_scene': sum(r['surcharge_scene'] for r in rows),
            'liees_dediees': sum(r['choregraphie_liee'] for r in rows),
            'lots_proposes': dict(collections.Counter(r['lot_principal_propose'] for r in rows)),
            'alertes': dict(collections.Counter(a for r in rows for a in r['alertes'])),
            'clips_communs_declares': clips['usages'],
            'correctifs_contacts': ['Vitesse du clip de Kamé appliquée au OneShot',
                                   'Incantation unique attendue au marqueur',
                                   'Liées recalées par BattleChoreography sur les modèles disponibles'],
            'chronologies': 'plan.temps conserve les temps écrits ; le recalage dépend des corps en jeu.',
            'planches_combat_2d': painted,
            'techniques': rows}


def write_outputs(out):
    report = inventory()
    out.mkdir(parents=True, exist_ok=True)
    (out / 'inventaire_animations.json').write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')
    fields = ['lot_principal_propose', 'id', 'nom', 'categorie', 'source', 'famille', 'geste', 'arme', 'cible',
              'coups_logiques', 'coups_plan', 'touchers_offensifs_si_allie', 'partition',
              'anticipation_plan_s', 'trajet', 'surcharge_scene', 'choregraphie_liee',
              'recalage_liee_runtime', 'gestes_liee', 'combattants', 'clips_declares', 'alertes', 'references']
    with (out / 'inventaire_animations.csv').open('w', newline='') as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        for row in report['techniques']:
            flat = {key: row.get(key, '') for key in fields}
            flat['combattants'] = sorted({c['combattant'] for c in row['contextes']})
            flat['clips_declares'] = sorted({clip for c in row['contextes'] for clip in c['clips']})
            writer.writerow({k: ' | '.join(str(v) for v in val) if isinstance(val, list) else val
                             for k, val in flat.items()})
    print(json.dumps({k: v for k, v in report.items() if k not in ['techniques', 'empreintes_sources_sha256']},
                     ensure_ascii=False, indent=2))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--sortie', type=Path, default=ROOT / 'build/audit_animations')
    write_outputs(parser.parse_args().sortie)
