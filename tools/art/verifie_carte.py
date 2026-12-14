#!/usr/bin/env python3
"""Accès sans Godot : depuis le départ, le corps (rayon 20 px) atteint-il chaque déclencheur et chaque poste ?
Usage : python3 tools/art/verifie_carte.py <lieu> [...]"""
import json, os, sys
import cv2
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import carte_murs as cm

def main():
    for lieu in sys.argv[1:]:
        spec, carte = cm.charger(lieu)
        taille = tuple(carte["taille"])
        libre = cm.masque_libre(spec, taille)
        er = cv2.erode(libre, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (41, 41)))
        n, lab = cv2.connectedComponents(er)
        sx, sy = carte["depart"]["position"]
        mine = lab[sy, sx]
        print(lieu, "composante du départ", mine, "sur", n - 1)
        pts = {**{"poste " + k: v for k, v in carte.get("postes", {}).items()},
               **{k: v["position"] for k, v in carte.get("declencheurs", {}).items() if "position" in v},
               **{"acteur " + k: v["position"] for k, v in carte.get("acteurs", {}).items()},
               **{"arrivée " + k: v for k, v in carte.get("arrivees", {}).items()}}
        for k, (x, y) in pts.items():
            c = lab[int(y), int(x)]
            if c != mine:
                print("  PAS ATTEIGNABLE :", k, (x, y), "composante", c)
if __name__ == "__main__":
    main()
