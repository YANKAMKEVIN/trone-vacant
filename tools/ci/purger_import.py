#!/usr/bin/env python3
"""Retire du cache d'import de la CI (.godot/imported) les sources listées dans
tools/ci/reimport.txt, pour que Godot les réimporte à neuf.

Le cache est restauré d'une exécution précédente (actions/cache, restore-keys). Quand les UID
des textures extraites d'un modèle ont changé entre deux exécutions, la scène importée en cache
garde les anciens UID et l'import échoue (« Unrecognized UID »). Lister le modèle et ses
textures ici le fait réimporter. Une ligne par motif (glob) relatif à la racine, # = commentaire.
Usage : tools/ci/purger_import.py [racine]
"""
import glob
import hashlib
import os
import sys

RACINE = sys.argv[1] if len(sys.argv) > 1 else "."
LISTE = os.path.join(RACINE, "tools/ci/reimport.txt")
CACHE = os.path.join(RACINE, ".godot/imported")


def main() -> int:
    if not os.path.isfile(LISTE) or not os.path.isdir(CACHE):
        return 0
    retires = 0
    for ligne in open(LISTE, encoding="utf-8"):
        motif = ligne.split("#", 1)[0].strip()
        if not motif:
            continue
        for source in glob.glob(os.path.join(RACINE, motif)):
            rel = os.path.relpath(source, RACINE).replace(os.sep, "/")
            cle = hashlib.md5(("res://" + rel).encode()).hexdigest()
            for f in glob.glob(os.path.join(CACHE, "%s-%s.*" % (os.path.basename(rel), cle))):
                os.remove(f)
                retires += 1
    print("cache d'import : %d fichiers retirés" % retires)
    return 0


if __name__ == "__main__":
    sys.exit(main())
