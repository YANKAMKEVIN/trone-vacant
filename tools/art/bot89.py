#!/usr/bin/env python3
"""Écrit les passages écrits (`points`) des bots 2D des chapitres 8 et 9 : chemin libre de l'arrivée
jusqu'aux postes de combat puis à la sortie (trace_bot.py). Usage : bot89.py <lieu> <x,y arrivée> <cible[:attendre]> ..."""
import json, subprocess, sys
lieu = sys.argv[1]
out = subprocess.check_output(["python3", "tools/art/trace_bot.py", f"data/deux_d/lieux/{lieu}.json"] + sys.argv[2:])
print(out.decode().strip())
