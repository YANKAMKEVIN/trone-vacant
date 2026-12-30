# Premier soin de Sika — appuis et paumes

Sika utilise le modèle enfant `alma.glb` (12 ans), jamais la robe adulte du soin de Tamo. Aucun GLB, clip, squelette ou gain de jeu n’a changé.

`support_capture_probe.gd` est un SkeletonModifier3D d’atelier : il relève tous les sommets réellement skinnés des jambes, sans masque de couleur, leurs liaisons osseuses et les quatre points les plus bas. Attaché après `JeuCorps`, avec `model`, `place` et `requested=true`, son `result` permet de préparer une proposition pour `data/personnages/appuis_surface.json`. Les corrections en jeu restent ascendantes, opt-in. Une proposition doit ensuite passer les mesures complètes indépendantes de `test_gorge_surface_reference.gd` aux niveaux léger et haut.

`palms.py` propose les repères des paumes de Tano à partir de ses vrais sommets et des articulations des doigts, sans changer le modèle :

```sh
/Applications/Blender.app/Contents/MacOS/Blender -b --python tools/animation/gorge_soin/palms.py -- --project "$PWD" --output /tmp/tano-paumes.json
```

La normale est le sens entrant de la paume, aligné sur la normale sortante du receveur. Le profil de Tano ne s’active que pour `paume_surface`, pas pour ses prises d’armes. Les cibles finales se réfèrent au bassin et au genou mis en cache, sans lire un os de cuisse temporairement remis au repos par Godot. Elles sont mesurées sur la géométrie réelle du vêtement ; un simple centre d’os n’est pas sa surface.

Les tests contrôlent les vraies semelles, toutes les jambes et le tissu, la tête de Ndèye, les paumes et les intersections des arêtes des doigts avec le corps. Un signe extrapolé depuis un bord courbe éloigné n’est pas une preuve de pénétration : la distance locale et les traversées d’arêtes sont contrôlées séparément. Les deux tests unitaires de géométrie protègent cette distinction. Les captures et limites se trouvent dans `docs/qa/captures/campagne-2026-12-24/reference-premier-soin-surfaces/`.
