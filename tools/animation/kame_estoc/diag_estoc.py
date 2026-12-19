"""Mesures de l'estoc à quelques instants (mains, poignets, extensions, pointe, orteils).

blender -b --factory-startup -noaudio -P diag_estoc.py -- [t1 t2 ...]
"""
import sys
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "kame_lance"))
import atelier  # noqa: E402
import controle  # noqa: E402
import corps as intrus  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
instants = [float(a) for a in args] or [0, 0.3, 0.45, 0.52, 0.6, 0.68, 0.85, 1.04, 1.3, 1.55]
arm, corps = atelier.ouvrir()
sc = bpy.context.scene
import os
NOM = os.environ.get("GESTE", "kame_lance_estoc")
atelier.preparer_geste(arm, NOM, atelier.gestes()[NOM])
for t in instants:
    sc.frame_set(int(t * 60), subframe=(t * 60) % 1)
    m = controle.mesures(arm)
    m.update({"dans_corps_" + k: v for k, v in intrus.intrusions(arm, corps).items()})
    print(f"DIAG t={t:.2f} " + " ".join(
        f"{k}={v:.3f}" if isinstance(v, float) else f"{k}={v}" for k, v in m.items()
        if not k.startswith("ecart_rot")))
