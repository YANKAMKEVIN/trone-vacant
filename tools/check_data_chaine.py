"""Contrôle de l'enchaînement des chapitres, appelé par check_data.py : la CI joue chaque chapitre depuis un
départ direct (data/debug_start), donc ces départs doivent former une histoire continue.

- à partir du chapitre 7, le départ d'un chapitre N porte « prologue.fini » et tous les « chapitreK.fini »
  pour K < N (avant, Kamé et Sika vivent des chapitres parallèles : les K qui manquent sont ceux de l'autre héros) ;
- chaque chapitre a un but « chapitreN.fini » posé par chapitres.json, et son bot 2D part d'un départ qui existe ;
- le départ d'un chapitre ne pose jamais le « .fini » de son propre chapitre.
"""
from __future__ import annotations

import os
import re
from typing import Callable

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FULL_CHAIN_FROM = 7


def check_chain(errors: list[str], load: Callable[[str, list[str]], dict], data_dir: str) -> None:
    starts = os.path.join(data_dir, "debug_start")
    bots = os.path.join(data_dir, "deux_d", "bot")
    chapters = load("recit/chapitres.json", errors).get("chapitres", [])
    ends = {c.get("fin") for c in chapters}
    for name in sorted(os.listdir(starts)):
        match = re.fullmatch(r"chapitre(\d+)(?:_\w+)?\.json", name)
        if not match:
            continue
        number = int(match.group(1))
        flags = load(f"debug_start/{name}", errors).get("flags", {})
        if number > 1 and not flags.get("prologue.fini"):
            errors.append(f"debug_start/{name} : « prologue.fini » absent")
        if flags.get(f"chapitre{number}.fini"):
            errors.append(f"debug_start/{name} : pose « chapitre{number}.fini », le chapitre qu'il fait jouer")
        if number >= FULL_CHAIN_FROM:
            for before in range(1, number):
                if not flags.get(f"chapitre{before}.fini"):
                    errors.append(f"debug_start/{name} : « chapitre{before}.fini » absent (chaîne rompue)")
    for chapter in range(1, 15):
        if f"chapitre{chapter}.fini" not in ends:
            errors.append(f"recit/chapitres.json : aucun chapitre ne se termine par « chapitre{chapter}.fini »")
    if not os.path.isdir(bots):
        return
    for name in sorted(os.listdir(bots)):
        if not name.endswith(".json"):
            continue
        bot = load(f"deux_d/bot/{name}", errors)
        for step in bot.get("chaine", []):
            if not os.path.exists(os.path.join(bots, step + ".json")):
                errors.append(f"deux_d/bot/{name} : étape « {step} » introuvable")
        depart = bot.get("depart", "")
        if depart and not os.path.exists(os.path.join(starts, depart + ".json")):
            errors.append(f"deux_d/bot/{name} : départ « {depart} » introuvable dans debug_start")
