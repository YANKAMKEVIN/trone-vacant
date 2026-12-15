# Blender : pièces uniques sculptées et cuites haut → bas

Blender 4.5 (gratuit) pilote par script Python, sans interface : `blender -b -P tools/blender/<pièce>.py -- <sortie.glb> [--rapide]`.
Pièces : `tools/blender/falaise_portes.py` (falaise des Portes veilleuses) et `tools/blender/rocher.py -- <sortie.glb> <graine>` (rochers à facettes, ~2 000 triangles, trois graines posées en bordure de cour).

## Méthode
1. Relief calculé en numpy (strates, fissures, contreforts, niche du portail), maillage **haute définition** (~270 000 triangles) par `from_pydata`.
2. Maillage **léger** par décimation (~8 000 triangles), UV planaires.
3. Cuisson Cycles CPU (`use_selected_to_active`) : **normale** et **occlusion** haute → basse.
4. Albédo calculé en numpy depuis l'occlusion (grès, mousse dans les creux).
5. Export GLB, textures JPEG, haute définition retirée. Pièce debout : x largeur, y hauteur, z profondeur.

## Pièges appris
- Une image cuite (normale) s'exporte **noire** en glTF : la recopier dans une image neuve et ne pas la passer en Non-Color.
- Rotation X de 90° appliquée avant l'export (Blender est Z haut, glTF Y haut).
- Chaque jpg doit avoir `compress/mode=2` dans son `.import` (la CI `check_budget` le refuse sinon).
- Le raccord avec les pièces voisines se règle dans Godot (position z du prop, cascade devant le roc).

## Budget et droits
Pièce légère ≤ 10 000 triangles, textures 1024 × 896. Calcul local, 0 crédit : ligne dans `docs/droits/registre.md`.
Non vérifié : performance sur S21, rendu sur téléphone.

## Blender sans le Mac (conteneur de session)
`pip install bpy` (module Python, Blender 5.x) tourne dans le conteneur sans carte graphique :
Cycles CPU seulement (le rendu Workbench/EEVEE exige EGL). `tools/blender/planche_perso.py` rend un
personnage GLB de face (~3 s) pour les avant/après. Godot 4.7.2 s'installe par `tools/ci/install_godot.sh`.
