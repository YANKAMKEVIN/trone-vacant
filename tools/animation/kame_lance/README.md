# Animations de lance de Kamé enfant

Trois gestes originaux sur le squelette de `assets/personnages/kame/kame.glb` (1,35 m), faits
dans Blender en arrière-plan puis cuits sur les os `mixamorig:*` :

| Action | Technique | Durée | Contact |
|---|---|---|---|
| `kame_lance_estoc` | `frapper_lance` | 1,55 s | 0,60 s |
| `kame_lance_percee` | `percee` | 1,55 s | 0,60 s |
| `kame_lance_balayage` | `balayage` | 1,40 s | 0,67 s (image 40,2) |

Livrables : `assets/personnages/kame/kame_lance.glb` (Kamé d'origine intact + les trois
actions, 60 images/s, sans locomotion), `art/animation/kame_lance/` (`.blend` de travail,
manifeste, vidéo comparative sans son, poses clés et planches).

## Refaire

```bash
tools/animation/kame_lance/fabriquer.sh <python avec Pillow>
```

Tout tourne sans fenêtre ni son : Blender `-b -noaudio`, Godot `--headless`.

## Fonctionnement

- `gestes.json` : poses clés (une garde commune, puis ce qui change à chaque clé).
- `rig.py` : contrôleur de lance (`lance_ctrl`), mains en IK sur le manche, pieds en IK au sol.
  La main droite suit le manche par la prise `prise("D")`, la gauche glisse le long du manche
  (`glissiere_G`). La lance a la forme, l'échelle (1,35 / 1,70) et l'os d'attache du jeu.
- `poses.py` : clés des contrôleurs ; `cuisson.py` : pose image par image et relève la pose
  locale des os ; `export_glb.py` : GLB depuis un import propre de `kame.glb`.
- Contrôles : `comparer_glb.py` (nœuds, repos, maillage, pas d'échelle animée, racine fixe),
  `verifier_godot.gd` (réimport Godot, lance posée comme `BattleEquipment`, main gauche sur le
  manche), `manifeste.py`.

## Prise de la lance

Prises dans `prises.json`, une par geste (champ `prise` de `gestes.json`, « creux » par défaut) :
« creux » (percée, balayage : manche dans le creux des doigts, `rotation_deg` [0, -90, 90],
`position` [0.018, 0.052, 0]) et « poing » (estoc : voir `../kame_estoc/README.md`). Le jeu pose
aujourd'hui la lance sous RightHand avec [0, 0, -90] / [0, 0, 0] (le manche traverse le
poignet). L'attache de chaque prise est calculée par `verifier_godot.gd` et écrite dans le
manifeste (`lance.prises`).

L'estoc est généré par `../kame_estoc/estoc.py` ; le pagne est corrigé par `jupe.py`.
