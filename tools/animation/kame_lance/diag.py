import sys
from pathlib import Path
import bpy
sys.path.insert(0, str(Path(__file__).resolve().parent))
import atelier, controle
arm, corps = atelier.ouvrir()
sc = bpy.context.scene
for nom, g in atelier.gestes().items():
    atelier.preparer_geste(arm, nom, g)
    for c in g["cles"]:
        sc.frame_set(int(c["t"] * 60), subframe=(c["t"] * 60) % 1)
        print("DIAG", nom, c["nom"], controle.resume(arm))
