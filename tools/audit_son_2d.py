#!/usr/bin/env python3
"""Audit du son des lieux 2D (CI, sans Godot ni ffmpeg). Pour chaque lieu de `data/deux_d/lieux/` :

- musique : un climat (fiche 3D `data/lieux/<lieu>.json` ou `data/deux_d/sons.json`) ou une
  musique nommée (`data/audio/audio.json`, `lieux`), et ce climat a ses musiques et son ambiance ;
- pas : un bruitage de pas qui existe (`sons.json`, clé `pas`) ;
- ambiance peinte : `data/deux_d/ambiances/<lieu>.json`, et `<lieu>_combat.json` si le lieu a un
  fond de combat ;
- eaux : un lieu dont l'ambiance peinte a des `eaux` ou des `cascades` entend son eau
  (`sons.json`, clé `points`, boucle connue de `data/climat/sons.json`) ;
- flammes : un `feu` de l'ambiance joue le brasero (rien à poser).

Refuse (code 1) ce qui manque. Avec `--rapport`, affiche aussi, pour les lieux des chapitres 12 à
14, ce que le joueur entend (musique, ambiance, pas, eaux) : base de docs/tech/son_2d.md.
"""
from __future__ import annotations

import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def load(*parts: str) -> dict:
    with open(os.path.join(ROOT, *parts), encoding="utf-8") as fh:
        return json.load(fh)


def exists(*parts: str) -> bool:
    return os.path.exists(os.path.join(ROOT, *parts))


def chapter_of(place: str) -> int:
    """Chapitre d'un lieu : climat.chapitre de sa fiche 3D, sinon « chapitre N » de son _doc."""
    if not exists("data", "lieux", f"{place}.json"):
        return 0
    data = load("data", "lieux", f"{place}.json")
    chapter = int((data.get("climat") or {}).get("chapitre", 0))
    if chapter:
        return chapter
    found = [int(n) for n in re.findall(r"chapitre (\d+)", str(data.get("_doc", "")), re.I)]
    return found[0] if found else 0


def climate_of(place: str, sons2d: dict) -> dict:
    if exists("data", "lieux", f"{place}.json"):
        block = load("data", "lieux", f"{place}.json").get("climat")
        if block:
            return block
    return sons2d.get(place, {}).get("climat", {})


def audit(places: list[str] | None = None) -> tuple[list[str], list[dict]]:
    audio = load("data", "audio", "audio.json")
    sons2d = load("data", "deux_d", "sons.json")["lieux"]
    climat_sons = load("data", "climat", "sons.json")
    known_loops = set(climat_sons["boucles"])
    known_sounds = set(audio["sons"])
    musics = set(audio["musiques"])
    regions = audio["regions"]
    errors: list[str] = []
    rows: list[dict] = []
    for place in places or sorted(f[:-5] for f in os.listdir(os.path.join(ROOT, "data", "deux_d", "lieux"))):
        row: dict = {"lieu": place, "chapitre": chapter_of(place)}
        rows.append(row)
        fiche = load("data", "deux_d", "lieux", f"{place}.json")
        clim = climate_of(place, sons2d)
        named = audio["lieux"].get(place, {})
        region = clim.get("region") or named.get("region", "")
        if "musique" in named:
            row["musique"] = named["musique"]
        elif region in regions:
            row["musique"] = "/".join(regions[region].values())
        else:
            row["musique"] = ""
            if place not in audio["lieux"] and not clim:
                errors.append(f"{place} : ni climat ni musique nommée (aucune musique)")
        if "musique" in named and named["musique"] not in musics:
            errors.append(f"{place} : musique « {named['musique']} » inconnue")
        for music in str(row["musique"]).split("/"):
            if music and region and music not in musics:
                errors.append(f"{place} : musique « {music} » de la région {region} absente de audio.json")
        if region and region not in climat_sons["ambiances"]:
            errors.append(f"{place} : région « {region} » sans ambiance dans data/climat/sons.json")
        row["region"] = region
        step = sons2d.get(place, {}).get("pas", "")
        row["pas"] = step
        if not step:
            errors.append(f"{place} : aucun bruitage de pas (data/deux_d/sons.json, clé pas)")
        elif step not in known_sounds:
            errors.append(f"{place} : pas « {step} » absent de audio.json")
        if not exists("data", "deux_d", "ambiances", f"{place}.json"):
            errors.append(f"{place} : pas d'ambiance peinte (data/deux_d/ambiances/{place}.json)")
            continue
        amb = load("data", "deux_d", "ambiances", f"{place}.json")
        if "fond_combat" in fiche and not exists("data", "deux_d", "ambiances", f"{place}_combat.json"):
            errors.append(f"{place} : fond de combat sans ambiance ({place}_combat.json)")
        row["combat"] = "fond_combat" in fiche
        water = bool(amb.get("eaux") or amb.get("cascades"))
        points = sons2d.get(place, {}).get("points", [])
        row["eau"] = [p["boucle"] for p in points] if water else None
        row["feu"] = any("feu" in f for f in amb.get("flammes", []))
        if water and not points:
            errors.append(f"{place} : eaux ou cascades peintes mais aucune boucle d'eau (sons.json, clé points)")
        for p in points:
            if p.get("boucle") not in known_loops:
                errors.append(f"{place} : boucle d'eau « {p.get('boucle')} » inconnue de data/climat/sons.json")
    return errors, rows


PENDING_KEYS = {"id", "genre", "famille_mixage", "usage", "invite", "duree_s", "boucle", "outil", "lieux"}


def check_pending() -> list[str]:
    """`tools/audio/a_generer.json` : les sons qui manquent, chacun avec son prompt (rien n'est généré
    sans accord de Kevin) ; un son déjà au catalogue doit sortir de la liste."""
    errors: list[str] = []
    doc = load("tools", "audio", "a_generer.json")
    catalogue = set(load("data", "audio", "audio.json")["sons"]) | set(load("data", "audio", "audio.json")["musiques"])
    catalogue |= set(load("data", "climat", "sons.json")["boucles"]) | set(load("data", "climat", "sons.json")["ponctuels"])
    families = set(load("data", "audio", "mixage.json")["familles"])
    places = {f[:-5] for f in os.listdir(os.path.join(ROOT, "data", "deux_d", "lieux"))}
    seen: set[str] = set()
    for item in doc["manquants"]:
        ident = item.get("id", "?")
        if PENDING_KEYS - item.keys():
            errors.append(f"a_generer : « {ident} » sans {sorted(PENDING_KEYS - item.keys())}")
            continue
        if ident in seen:
            errors.append(f"a_generer : « {ident} » en double")
        seen.add(ident)
        if ident in catalogue:
            errors.append(f"a_generer : « {ident} » est déjà au catalogue, le retirer de la liste")
        if item["famille_mixage"] not in families:
            errors.append(f"a_generer : « {ident} » famille de mixage « {item['famille_mixage']} » inconnue")
        if not str(item["invite"]).strip() or float(item["duree_s"]) <= 0:
            errors.append(f"a_generer : « {ident} » sans prompt ou sans durée")
        for place in item["lieux"]:
            if place not in places:
                errors.append(f"a_generer : « {ident} » désigne un lieu 2D inconnu « {place} »")
    return errors


def check_transitions() -> list[str]:
    """Fondus homogènes entre lieux, combats et cinématiques (docs/tech/son_2d.md) :
    le voile d'un voyage ne dure pas plus que le fondu de la musique, la reprise après combat est
    la plus lente, et les feux et eaux d'un lieu montent comme sa musique."""
    errors: list[str] = []
    audio = load("data", "audio", "audio.json")
    veil = float(load("data", "ui", "tokens.json").get("motion", {}).get("fondu_voyage", 0.0))
    music, resume = float(audio["fondu_s"]), float(audio["fondu_reprise_s"])
    if veil <= 0.0:
        errors.append("transitions : durée « fondu_voyage » introuvable dans data/ui/tokens.json")
    if music < veil:
        errors.append(f"transitions : la musique ({music} s) se fond plus vite que le voile du voyage ({veil} s)")
    if resume < music:
        errors.append(f"transitions : la reprise après combat ({resume} s) est plus rapide que le fondu ordinaire ({music} s)")
    with open(os.path.join(ROOT, "game", "deux_d", "place_sound_2d.gd"), encoding="utf-8") as fh:
        match = re.search(r"const FADE_S: float = ([0-9.]+)", fh.read())
    if not match or abs(float(match.group(1)) - music) > 1e-6:
        errors.append("transitions : PlaceSound2D.FADE_S doit valoir le fondu de la musique (audio.json, fondu_s)")
    # Voyage 3D : le lieu quitté s'éteint pendant le voile, pas plus court (même jeton de durée).
    with open(os.path.join(ROOT, "game", "boot", "boot.gd"), encoding="utf-8") as fh:
        boot = fh.read()
    if 'place.fade_out_sounds(UiTokens.duration("fondu_voyage"))' not in boot:
        errors.append("transitions : le voyage 3D (boot.gd) doit éteindre les sons du lieu quitté sur la durée « fondu_voyage »")
    if 'tween_property(veil, "color:a", alpha, UiTokens.duration("fondu_voyage"))' not in boot:
        errors.append("transitions : le voile du voyage 3D n'utilise plus « fondu_voyage »")
    with open(os.path.join(ROOT, "game", "deux_d", "boot_2d.gd"), encoding="utf-8") as fh:
        if 'leaving.fade_out(UiTokens.duration("fondu_voyage"))' not in fh.read():
            errors.append("transitions : le voyage 2D doit éteindre le lieu quitté sur « fondu_voyage »")
    return errors


def report(rows: list[dict]) -> None:
    print("lieu | ch. | région | musique | pas | eau | feu | combat")
    for r in rows:
        if 12 <= r["chapitre"] <= 14:
            eau = "-" if r["eau"] is None else (",".join(r["eau"]) or "MANQUE")
            print(f"{r['lieu']} | {r['chapitre']} | {r['region']} | {r['musique']} | {r['pas']} | "
                  f"{eau} | {'oui' if r['feu'] else '-'} | {'oui' if r['combat'] else '-'}")


def main(argv: list[str]) -> int:
    errors, rows = audit()
    errors += check_pending() + check_transitions()
    if "--rapport" in argv:
        report(rows)
    for err in errors:
        print(f"ERREUR {err}")
    if not errors:
        print(f"audit_son_2d : {len(rows)} lieux 2D, musique, pas, ambiance et eaux en règle")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
