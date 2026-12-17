# Kamé enfant de référence (niveau commercial)

Demande de Kevin du 17 décembre : refaire Kamé enfant (12 ans, 1,35 m), fidèle à `DA_KAME`, en
viser plus haut que Kamé adulte. Chaîne gratuite en sept étapes (carte des outils :
`ressources_libres_3d.md` dans la bibliothèque du projet). Le travail vit dans `essais/kame_enfant/`
et ne remplace rien dans le jeu avant que Kevin ait validé le rendu.

| Étape | État |
|---|---|
| 1. Corps MPFB2 (CC0), rig Mixamo complet, yeux | **fait** (ébauche, à retoucher à l'œil) |
| 2. Tunique, pagne, ceinture, sandales, bijoux séparés ; poids sur le rig | **fait** (formes de base, couleurs unies) |
| 3. Cheveux (boucles serrées) | **fait** (géométrie ; à densifier sur le dessus) |
| 4. Textures de peau et de tissu ; visage HD (prix annoncé avant tout crédit) | **textures faites** ; visage HD en attente de l'accord sur le prix |
| 5. Expressions du visage (ARKit) | à faire |
| 6. Dans le jeu : os de tissu, shader de peau, avant/après, version S21 | à faire |
| 7. Recuisson des animations de lance | à faire |

## Étape 1 : le corps

Chaîne entière : `tools/assets/mpfb/chaine_kame_enfant.sh <sortie> <préfixe_des_vues>` (corps, tenue,
cheveux, textures, vues ; environ 4 minutes).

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

Retouche du 17 : jambes raccourcies et torse allongé (`*-upperleg/lowerleg-scale-vert-decr`,
`torso-scale-vert-incr`) pour les proportions de la planche.

Reste à reprendre à l'œil : visage encore générique (pommettes, front, menton), jambes un peu longues
par rapport à la planche, peau provisoire unie.

## Étape 2 : la tenue

`blender -b --factory-startup -noaudio essais/…/kame_enfant.blend --python tools/assets/mpfb/tenue.py -- <sortie>`

Chaque pièce est un objet séparé, pondéré sur les 52 os (poids copiés des sommets du corps les plus
proches ; bijoux rigides sur l'avant-bras ou le haut du torse). Outils dans `tools/assets/mpfb/formes.py` :
anneau d'enveloppe d'un groupe de sommets autour d'un axe, loft d'anneaux avec UV (u autour, v le long,
prêt pour les bandes dorées des ourlets), copie décalée d'une zone du corps (épaules et manches justes).

- Tunique : haut copié du corps (torse, épaules, moitié du bras) à 12 mm, bas en loft évasé jusqu'à
  85 mm sous la hanche ; pagne plissé (14 plis) jusqu'à 6 cm au-dessus du genou ; ceinture bombée,
  nœud et deux pans sur le côté gauche de Kamé ; sandales (semelle, bride, coup-de-pied, cheville) ;
  bracelet au poignet gauche, cordon et pendentif. Réglages [D] dans `kame_enfant.json` (« tenue »).
- 46 340 triangles en tout (corps 26 756) : à réduire pour le S21 à l'étape 6 (faces du corps cachées
  sous la tenue retirées, décimation de la version allégée).
- Les vues baissent les bras de 38° par la pose : la tenue suit le rig (planche
  `docs/tech/captures/kame_enfant_etape2.jpg`).

## Étape 3 : les cheveux

`tools/assets/mpfb/cheveux.py` (après `tenue.py`, même fichier). Calotte sombre = zone de la tête
au-dessus d'une ligne des cheveux dessinée (haute au front, descend sur les tempes et la nuque,
oreilles exclues ; réglages « cheveux.ligne » [D]) poussée de 6 mm ; touffes = boules allongées
(rayon 6,2 à 8,5 mm, allongement 1,5) posées par tirage de Poisson à 10,5 mm d'écart, graine fixe.
Couleur de sommet `ao` : creux sombres entre les touffes. **315 touffes, 12 092 triangles**, rigides
sur la tête. Pour le S21 : cuire les touffes en carte de relief sur la calotte (étape 6).
Planche : `docs/tech/captures/kame_enfant_etape3.jpg`.

## Étape 4 : les textures

`tools/assets/mpfb/textures.py` : on **cuit en espace UV** (Cycles CPU, `cuisson_uv.py`) la position
monde, la normale et un attribut de sommet de chaque pièce, puis on **compose les motifs en numpy**
(`motifs.py`) à partir de la géométrie : un motif défini en 3D (galon à 3 cm d'un bord, soleil sur la
poitrine, sourcils au-dessus des yeux) tombe juste quel que soit le découpage UV.

- Peau 2048 px : cannelle `8e5236` (palette d'Ekondo), variations douces, lèvres, ongles, paumes et
  plantes plus claires (attribut `groupes`), sourcils froncés peints d'après les centres des yeux.
- Tunique : UV refaites (cylindre du torse avec couture dans le dos, un cylindre par manche ;
  la carte du corps MakeHuman se recouvre en miroir), 2048 px ; galons dorés à triangles au col
  et aux manches (distance aux bords libres gardés par `tenue.py`) et à l'ourlet ; soleil levant
  à rayons sur la poitrine (moitié avant seulement : la doublure a ses normales inversées).
- Pagne à chevrons indigo et fils verticaux, ceinture et pans à losanges, pans finis d'or ;
  cuir et or en matières unies. Réglages [D] dans `kame_enfant.json` (« textures »).
- GLB texturé : 6,4 Mo (`essais/kame_enfant/kame_enfant_texture.glb`). Planche :
  `docs/tech/captures/kame_enfant_etape4.jpg`.
