#!/usr/bin/env python3
"""Contrôle des données (`data/`) avant les tests : chaque JSON se lit, et les fichiers connus
respectent leur schéma (clés obligatoires, références entre fichiers).

Usage : tools/check_data.py
"""
from __future__ import annotations

import json
import os
import sys

from check_data_allegeance import check_allegiance
from check_data_artisanat import check_craft
from check_data_maitrise import check_mastery
from check_data_monde import check_world_map
from check_data_recit import check_chronicles
from check_data_script import check_script

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data")
TIER_KEYS = {"label", "render_scale", "msaa", "fxaa", "shadow_size", "soft_shadows",
             "positional_shadows", "glow", "fog", "lod_threshold", "max_fps"}
BUDGET_KEYS = {"frame_ms_p95", "draw_calls", "triangles", "shadow_lights"}


def load(rel: str, errors: list[str]) -> dict:
    path = os.path.join(DATA, rel)
    try:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
    except (OSError, json.JSONDecodeError) as exc:
        errors.append(f"{rel} : illisible ({exc})")
        return {}
    if not isinstance(data, dict):
        errors.append(f"{rel} : la racine doit être un objet")
        return {}
    return data


def check_graphics(errors: list[str]) -> set[str]:
    tiers = load("graphics/tiers.json", errors)
    ids = set(tiers.get("tiers", {}))
    if set(tiers.get("order", [])) != ids:
        errors.append("graphics/tiers.json : order et tiers ne listent pas les mêmes niveaux")
    for tier, values in tiers.get("tiers", {}).items():
        missing = TIER_KEYS - set(values)
        if missing:
            errors.append(f"graphics/tiers.json : {tier} sans {sorted(missing)}")
    devices = load("graphics/devices.json", errors)
    for rule in devices.get("rules", []):
        if rule.get("tier") not in ids:
            errors.append(f"graphics/devices.json : {rule.get('prefix')} → niveau inconnu")
    for key in ("android_default", "desktop_default"):
        if devices.get(key) not in ids:
            errors.append(f"graphics/devices.json : {key} inconnu")
    return ids


def check_budget(errors: list[str], tiers: set[str]) -> None:
    budget = load("perf/budget.json", errors)
    for tier in tiers:
        missing = BUDGET_KEYS - set(budget.get("tiers", {}).get(tier, {}))
        if missing:
            errors.append(f"perf/budget.json : {tier} sans {sorted(missing)}")
    if budget.get("reference", {}).get("tier") not in tiers:
        errors.append("perf/budget.json : niveau de référence inconnu")


def check_places(errors: list[str]) -> set[str]:
    places = set()
    for name in sorted(os.listdir(os.path.join(DATA, "lieux"))):
        if not name.endswith(".json"):
            continue
        place = load(f"lieux/{name}", errors)
        if place.get("id") != name[:-5]:
            errors.append(f"lieux/{name} : id ≠ nom du fichier")
        for key in ("size", "spawn"):
            if key not in place:
                errors.append(f"lieux/{name} : {key} absent")
        places.add(place.get("id", ""))
    return places


def check_references(errors: list[str], places: set[str]) -> None:
    for folder in ("bot", "debug_start"):
        for name in sorted(os.listdir(os.path.join(DATA, folder))):
            if name.endswith(".json"):
                data = load(f"{folder}/{name}", errors)
                # Un parcours du bot sur plusieurs lieux a une étape par lieu.
                for step in data.get("etapes", [data]):
                    if step.get("place") not in places:
                        errors.append(f"{folder}/{name} : lieu « {step.get('place')} » inconnu")
    for name in sorted(os.listdir(os.path.join(DATA, "bot"))):
        if name.endswith(".json") and not os.path.exists(os.path.join(DATA, "debug_start", name)):
            errors.append(f"bot/{name} : pas de départ direct debug_start/{name}")


def check_props(errors: list[str]) -> None:
    for name in sorted(os.listdir(os.path.join(DATA, "lieux"))):
        if not name.endswith(".json"):
            continue
        place = load(f"lieux/{name}", errors)
        models = [p.get("model", "") for p in place.get("props", [])]
        models.append(place.get("columns", {}).get("model", "res://"))
        models += [s.get("albedo", "") for s in place.get("surfaces", {}).values()]
        models += [h.get("texture", "") for h in place.get("hangings", [])]
        models += [z["decal"] for z in place.get("zones", []) if "decal" in z]
        for b in place.get("batisses", []):
            if b.get("type") not in ("maison", "abri", "muret", "rocher"):
                errors.append(f"lieux/{name} : bâtisse « {b.get('id')} » de type inconnu")
            if len(b.get("taille", [])) != 3 or len(b.get("position", [])) != 3:
                errors.append(f"lieux/{name} : bâtisse « {b.get('id')} » sans taille ou position [x, y, z]")
        for model in models:
            if model == "res://":
                continue
            if not str(model).startswith("res://") or not os.path.exists(os.path.join(ROOT, model[6:])):
                errors.append(f"lieux/{name} : fichier « {model} » introuvable")


def check_locomotion(errors: list[str]) -> None:
    loco = load("player/locomotion.json", errors)
    model = str(loco.get("model", ""))
    if not model.startswith("res://") or not os.path.exists(os.path.join(ROOT, model[6:])):
        errors.append(f"player/locomotion.json : modèle « {model} » introuvable")
    if set(loco.get("clips", {})) != {"idle", "walk", "run"}:
        errors.append("player/locomotion.json : clips doit lister idle, walk et run")
    for gait in ("walk", "run"):
        stride = loco.get("stride", {}).get(gait, {})
        if not all(float(stride.get(k, 0)) > 0 for k in ("distance", "duration")):
            errors.append(f"player/locomotion.json : foulée « {gait} » incomplète")


def check_battle(errors: list[str]) -> None:
    """Combat : les références entre fichiers de data/battle/ (le détail est dans les tests)."""
    names = ("regles", "combattants", "techniques", "postures", "impregnations", "effets",
             "objets", "rencontres")
    d = {n: {k: v for k, v in load(f"battle/{n}.json", errors).items() if not k.startswith("_")}
         for n in names}
    for fid, f in d["combattants"].items():
        for t in f.get("techniques", []):
            if t not in d["techniques"]:
                errors.append(f"battle/combattants.json : {fid} → technique « {t} » inconnue")
        for p in f.get("postures", []):
            if p not in d["postures"]:
                errors.append(f"battle/combattants.json : {fid} → posture « {p} » inconnue")
        portrait = f.get("portrait")
        if portrait is not None and (not str(portrait).startswith("res://")
                                     or not os.path.exists(os.path.join(ROOT, str(portrait)[6:]))):
            errors.append(f"battle/combattants.json : {fid} → portrait « {portrait} » introuvable")
    for tid, t in d["techniques"].items():
        for e in t.get("effets", []):
            if e.get("id") not in d["effets"]:
                errors.append(f"battle/techniques.json : {tid} → effet « {e.get('id')} » inconnu")
        for r in t.get("retire", []):
            if r not in d["effets"]:
                errors.append(f"battle/techniques.json : {tid} → retire « {r} » inconnu")
        if t.get("poids") not in d["regles"].get("poids", {}):
            errors.append(f"battle/techniques.json : {tid} → poids « {t.get('poids')} » inconnu")
    for eid, e in d["rencontres"].items():
        for f in e.get("ennemis", []) + e.get("equipe", []):
            if f.get("id") not in d["combattants"]:
                errors.append(f"battle/rencontres.json : {eid} → « {f.get('id')} » inconnu")
        if not 1 <= len(e.get("ennemis", [])) <= 4:
            errors.append(f"battle/rencontres.json : {eid} → 1 à 4 ennemis (règle 8)")
        for item in e.get("objets", {}):
            if item not in d["objets"]:
                errors.append(f"battle/rencontres.json : {eid} → objet « {item} » inconnu")
        check_script(errors, eid, e, d["effets"])
        if e.get("imperdable") and not e.get("histoire"):
            errors.append(f"battle/rencontres.json : {eid} → imperdable seulement pour un combat de l'histoire")
    check_battle_staging(errors, d["rencontres"])
    check_party_start(errors, d)
    check_progression(errors, d)
    check_mastery(errors, d)


def check_progression(errors: list[str], battle: dict) -> None:
    """Progression : courbe et niveaux visés ; croissance, expérience et niveaux d'équipe."""
    prog = load("progression/progression.json", errors)
    top = prog.get("niveau_max", 0)
    if not isinstance(top, int) or top < 2:
        errors.append("progression/progression.json : niveau_max entier ≥ 2 attendu")
    for chapter, level in prog.get("niveaux_vises", {}).items():
        if not str(chapter).isdigit() or not isinstance(level, int) or not 1 <= level <= top:
            errors.append(f"progression/progression.json : niveau visé « {chapter} » hors de 1 à niveau_max")
    for fid, f in battle["combattants"].items():
        for key in f.get("croissance", {}):
            if key not in f.get("stats", {}):
                errors.append(f"battle/combattants.json : {fid} → croissance de « {key} », absente des stats")
        if not isinstance(f.get("xp", 0), int) or f.get("xp", 0) < 0:
            errors.append(f"battle/combattants.json : {fid} → xp entier ≥ 0 attendu")
    for eid, e in battle["rencontres"].items():
        level = e.get("niveau_equipe", 1)
        if not isinstance(level, int) or not 1 <= level <= top:
            errors.append(f"battle/rencontres.json : {eid} → niveau_equipe hors de 1 à niveau_max")


def check_party_start(errors: list[str], battle: dict) -> None:
    """Partie neuve (sauvegarde v2) : compagnons, armes, postures et objets connus."""
    start = load("partie/depart.json", errors)
    team = start.get("actifs", []) + start.get("reserve", [])
    if start.get("chef") not in start.get("actifs", []):
        errors.append("partie/depart.json : le chef doit être actif")
    if len(start.get("actifs", [])) > start.get("actifs_max", 4):
        errors.append("partie/depart.json : trop d'actifs")
    for fid in team:
        if fid not in battle["combattants"]:
            errors.append(f"partie/depart.json : compagnon « {fid} » inconnu")
    for fid, m in start.get("membres", {}).items():
        if fid not in team:
            errors.append(f"partie/depart.json : réglages de « {fid} », absent de l'équipe")
        if "posture" in m and m["posture"] not in battle["postures"]:
            errors.append(f"partie/depart.json : posture « {m['posture']} » inconnue")
    for item, n in start.get("sac", {}).items():
        if item not in battle["objets"]:
            errors.append(f"partie/depart.json : objet « {item} » inconnu")
        if not 1 <= n <= start.get("sac_max", 10):
            errors.append(f"partie/depart.json : {item} → quantité hors de 1 à sac_max")


def check_battle_staging(errors: list[str], encounters: dict) -> None:
    """Mise en scène (vitesses ≥ 1 : le temps de réflexion n'est jamais pressé) et ennemis
    visibles des lieux (rencontre connue, lieu connu, terrain dans la salle)."""
    pres = load("battle/presentation.json", errors)
    speeds = pres.get("vitesses", [])
    if not speeds or speeds[0] != 1.0 or any(v < 1.0 for v in speeds):
        errors.append("battle/presentation.json : vitesses commence à 1 et ne descend pas sous 1")
    folder = os.path.join(DATA, "battle", "placements")
    for name in sorted(os.listdir(folder)) if os.path.isdir(folder) else []:
        rel = f"battle/placements/{name}"
        lieu = name.split(".")[0] + ".json"  # <lieu>.json ou une part <lieu>.<part>.json
        place = load(f"lieux/{lieu}", errors) if os.path.exists(
            os.path.join(DATA, "lieux", lieu)) else None
        if place is None:
            errors.append(f"{rel} : aucun lieu data/lieux/{lieu}")
            continue
        half_w, half_d = place["size"]["width"] / 2, place["size"]["depth"] / 2
        ids = set()
        for r in load(rel, errors).get("rencontres", []):
            if r.get("rencontre") not in encounters:
                errors.append(f"{rel} : rencontre « {r.get('rencontre')} » inconnue")
            # Un même groupe peut avoir une variante de nuit et une variante pour le reste du
            # jour (« moment » : « nuit » / « !nuit », chapitre 10) : la clé est l'identifiant
            # et le moment, et les moments d'un même identifiant doivent s'exclure.
            moment = r.get("moment", "")
            if moment not in ("", "nuit", "!nuit"):
                errors.append(f"{rel} : {r.get('id')} → moment « {moment} » inconnu")
            if (r.get("id"), moment) in ids or (moment == "" and any(i == r.get("id") for i, _ in ids)) \
                    or (moment != "" and (r.get("id"), "") in ids):
                errors.append(f"{rel} : identifiant « {r.get('id')} » en double")
            ids.add((r.get("id"), moment))
            x, z = r.get("terrain", {}).get("centre", [0, 0])
            if abs(x) > half_w - 1 or abs(z) > half_d - 1:
                errors.append(f"{rel} : {r.get('id')} → terrain hors de la salle")


def check_audio(errors: list[str], places: set[str]) -> None:
    """Musique et bruitages : fichiers présents, bus connus, lieux et sons référencés."""
    audio = load("audio/audio.json", errors)
    res = lambda path: os.path.join(ROOT, str(path).removeprefix("res://"))
    for mid, entry in audio.get("musiques", {}).items():
        if not os.path.isfile(res(entry.get("fichier", ""))):
            errors.append(f"audio/audio.json : musique {mid} sans fichier")
    sounds = audio.get("sons", {})
    for sid, entry in sounds.items():
        if entry.get("bus") not in audio.get("bus", {}):
            errors.append(f"audio/audio.json : son {sid} sur un bus inconnu")
        for path in entry.get("fichiers", []) or [None]:
            if path is None or not os.path.isfile(res(path)):
                errors.append(f"audio/audio.json : son {sid} sans fichier ({path})")
    regions = audio.get("regions", {})
    for place, entry in audio.get("lieux", {}).items():
        if place not in places:
            errors.append(f"audio/audio.json : lieu inconnu {place}")
        if entry.get("musique") not in audio.get("musiques", {}) and entry.get("region") not in regions:
            errors.append(f"audio/audio.json : {place} → ni musique ni région connue")
    check_region_music(errors, audio)
    used = list(audio.get("combat", {}).get("evenements", {}).values()) + list(audio.get("retours", {}).values())
    for sid in used:
        if sid not in sounds:
            errors.append(f"audio/audio.json : son inconnu {sid}")


def check_region_music(errors: list[str], audio: dict) -> None:
    """Une musique par région du climat, pour chaque moment de la journée (jour, nuit)."""
    climate = load("climat/regions.json", errors).get("regions", {})
    regions, moments = audio.get("regions", {}), audio.get("moments", {})
    if set(moments) != set(CLIMATE_MOMENTS):
        errors.append(f"audio/audio.json : moments {sorted(moments)} ≠ {CLIMATE_MOMENTS}")
    for region in climate:
        if region not in regions:
            errors.append(f"audio/audio.json : région {region} sans musique")
    for region, variants in regions.items():
        if region not in climate:
            errors.append(f"audio/audio.json : région inconnue {region}")
        for variant in set(moments.values()) | set(audio.get("eclairages", {}).values()):
            if variants.get(variant) not in audio.get("musiques", {}):
                errors.append(f"audio/audio.json : {region} sans musique de {variant}")


CLIMATE_MOMENTS = ["matin", "jour", "soir", "nuit"]
CLIMATE_LIGHT = {"soleil", "energie", "elevation", "ambiance", "ciel_haut", "ciel_bas"}


def check_climate(errors: list[str]) -> None:
    """Climat (« Climats et milieux » v1) : quatre moments par région, états et zones connus."""
    regions = load("climat/regions.json", errors)
    states = {k for k in load("climat/etats.json", errors) if not k.startswith("_")
              and k != "feu_distance"}
    zones = set(load("climat/deplacement.json", errors).get("zones", {}))
    if regions.get("moments") != CLIMATE_MOMENTS:
        errors.append("climat/regions.json : moments attendus " + ", ".join(CLIMATE_MOMENTS))
    for rid, r in regions.get("regions", {}).items():
        for part in ("lumiere", "meteo", "ambiance"):
            missing = set(CLIMATE_MOMENTS) - set(r.get(part, {}))
            if missing:
                errors.append(f"climat/regions.json : {rid} sans {part} pour {sorted(missing)}")
        for moment, light in r.get("lumiere", {}).items():
            if CLIMATE_LIGHT - set(light):
                errors.append(f"climat/regions.json : {rid}, {moment} : lumière incomplète")
        if isinstance(r.get("etat"), dict) and r["etat"].get("id") not in states:
            errors.append(f"climat/regions.json : {rid} : état inconnu")
        for place, m in r.get("milieux", {}).items():
            if m.get("etat", "") and m["etat"] not in states:  # "" = aucun état (clairière)
                errors.append(f"climat/regions.json : {rid}/{place} : état inconnu")
            for z in m.get("zones", []):
                if z not in zones:
                    errors.append(f"climat/regions.json : {rid}/{place} : zone inconnue {z}")
    check_climate_rendering(errors, regions)
    encounters = load("battle/rencontres.json", errors)
    for eid, e in encounters.items():
        if isinstance(e, dict) and e.get("etat_terrain") and e["etat_terrain"] not in states:
            errors.append(f"battle/rencontres.json : {eid} : état de terrain inconnu")


def check_climate_rendering(errors: list[str], regions: dict) -> None:
    """Rendu du climat (lot 2) : chaque météo a son rendu, chaque niveau ses réglages, chaque
    lieu à climat une région connue."""
    render = load("climat/rendu.json", errors)
    known = render.get("meteo", {})
    families = {"pluie", "nappes", "volutes", "grains", "lucioles", "eclairs", "voile"}
    for wid, spec in known.items():
        if spec.get("famille") not in families:
            errors.append(f"climat/rendu.json : {wid} : famille inconnue")
    tiers = set(load("graphics/tiers.json", errors).get("tiers", {}))
    if set(render.get("niveaux", {})) != tiers:
        errors.append("climat/rendu.json : niveaux ≠ ceux de graphics/tiers.json")
    for rid, r in regions.get("regions", {}).items():
        used = [w for ws in r.get("meteo", {}).values() for w in ws]
        used += [w for m in r.get("milieux", {}).values() for w in m.get("meteo", [])]
        for w in used:
            if w not in known:
                errors.append(f"climat/rendu.json : météo « {w} » de {rid} sans rendu")
    for name in sorted(os.listdir(os.path.join(DATA, "lieux"))):
        block = load(f"lieux/{name}", errors).get("climat") if name.endswith(".json") else None
        if block and block.get("region") not in regions.get("regions", {}):
            errors.append(f"lieux/{name} : région du climat inconnue")
    zones = set(load("climat/deplacement.json", errors).get("zones", {}))
    for name in sorted(os.listdir(os.path.join(DATA, "lieux"))):
        if not name.endswith(".json"):
            continue
        for area in load(f"lieux/{name}", errors).get("zones_climat", []):
            if area.get("zone") not in zones:
                errors.append(f"lieux/{name} : zone de déplacement inconnue {area.get('zone')}")
            if "rayon" not in area and len(area.get("taille", [])) != 2:
                errors.append(f"lieux/{name} : zone {area.get('zone')} sans taille ni rayon")


def main() -> int:
    errors: list[str] = []
    count = 0
    for folder, _, files in os.walk(DATA):
        for name in files:
            if name.endswith(".json"):
                load(os.path.relpath(os.path.join(folder, name), DATA), errors)
                count += 1
    tiers = check_graphics(errors)
    check_budget(errors, tiers)
    places = check_places(errors)
    check_references(errors, places)
    check_audio(errors, places)
    check_locomotion(errors)
    check_props(errors)
    check_battle(errors)
    check_climate(errors)
    check_chronicles(errors, load)
    check_craft(errors, load, DATA)
    check_world_map(errors, load, DATA)
    check_allegiance(errors, load, DATA)
    for error in errors:
        print(error, file=sys.stderr)
    if errors:
        return 1
    print(f"{count} fichiers de données valides")
    return 0


if __name__ == "__main__":
    sys.exit(main())
