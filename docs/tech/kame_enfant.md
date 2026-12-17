# Kamé enfant de référence (niveau commercial)

Demande de Kevin du 17 décembre : refaire Kamé enfant (12 ans, 1,35 m), fidèle à `DA_KAME`, en
viser plus haut que Kamé adulte. Chaîne gratuite en sept étapes (carte des outils :
`ressources_libres_3d.md` dans la bibliothèque du projet). Le travail vit dans `essais/kame_enfant/`
et ne remplace rien dans le jeu avant que Kevin ait validé le rendu.

| Étape | État |
|---|---|
| 1. Corps MPFB2 (CC0), rig Mixamo complet, yeux | **fait** (ébauche, à retoucher à l'œil) |
| 2. Tunique, pagne, ceinture séparés ; poids transférés | à faire |
| 3. Cheveux (boucles serrées) | à faire |
| 4. Textures de peau et de tissu ; visage HD (prix annoncé avant tout crédit) | à faire |
| 5. Expressions du visage (ARKit) | à faire |
| 6. Dans le jeu : os de tissu, shader de peau, avant/après, version S21 | à faire |
| 7. Recuisson des animations de lance | à faire |

## Étape 1 : le corps

`blender -b --factory-startup -noaudio --python tools/assets/mpfb/kame_enfant.py -- essais/kame_enfant`

- Réglages dans `tools/assets/mpfb/kame_enfant.json` : homme, âge 0,21 (12 ans sur l'échelle MakeHuman,
  11 ans = 0,1875, 25 ans = 0,5), race africaine 1,0, muscle 0,62, poids 0,5 ; tête agrandie, nez plus
  large, lèvres pleines, sourcils bas (regard froncé de la planche), bras et mollets plus forts [D].
  `*-` dans un nom de cible = même cible à gauche et à droite.
- Taille mise à 1,35 m avant le rig (échelle appliquée au maillage, pas à l'objet).
- Rig `mixamo` de MPFB : **52 os** (les 34 du Kamé actuel, mêmes noms, plus les doigts). Le
  reciblage du jeu (`ClipRetarget`, `CombatClips.retarget`) passe par les noms et les repos : les
  clips existants s'appliquent sans refaire Mixamo. Vérifié dans Godot 4.7.2 : aucun des 34 os
  absent. Hanches au repos à 0,726 m contre 0,654 m pour l'ancien modèle (jambes plus longues).
- Yeux : `tools/assets/mpfb/yeux.py`, globes posés sur les assistants `helper-?-eye`, texture d'iris
  générée (bande de la texture, exportable en glTF), suivent l'os de la tête.
- Mesures : 26 756 triangles, 13 380 sommets (corps seul), `essais/kame_enfant/mesures.json`.
- Vues : `tools/assets/mpfb/vues_enfant.py` (Eevee, face, trois quarts, profil, visage).
  Planche : `docs/tech/captures/kame_enfant_etape1.jpg` (haut : `DA_KAME` ; bas : corps MPFB).

Reste à reprendre à l'œil : visage encore générique (pommettes, front, menton), jambes un peu longues
par rapport à la planche, peau provisoire unie.
