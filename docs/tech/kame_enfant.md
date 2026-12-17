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
| 4. Textures de peau et de tissu ; visage HD (prix annoncé avant tout crédit) | **fait** : textures, proportions stylisées, visage HD repeint (20 crédits Kling) |
| 5. Expressions du visage (ARKit) | à faire |
| 6. Dans le jeu : os de tissu, shader de peau, avant/après, version S21 | en cours : clips repris, masque par matière, version allégée (21 778 triangles) |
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

## Étape 4 bis : les formes de la DA et le visage HD

Retour de Kevin : « il ne semble pas avoir les bonnes formes ». Trois écarts avec `DA_KAME` :

1. **Proportions de dessin animé** (`stylisation.py`, réglages « stylisation ») : tête ×1,14,
   mains ×1,15, pieds ×1,10 en plan, grossis autour de leur articulation, os compris, avec un fondu
   par les poids de peau (cou et poignets sans cassure) ; yeux plus grands, pommettes et menton
   marqués (cibles MPFB). Le corps passe à 1,376 m [D] (la tête monte) ; le jeu le remet à sa
   `taille`.
2. **Tissu** (`tenue.py`, « plis_tunique ») : plis du bas de tunique toujours vers l'extérieur,
   serrés à la ceinture et ouverts vers l'ourlet, ourlet qui descend dans les creux ; pans de la
   ceinture plus larges et ondulés.
3. **Visage HD** : `visage_vues.py` rend la tête de face et à ±40° en lumière uniforme (16:9) ;
   Kling (`gemini-3-pro-image`, 2K, 20 crédits, accord de Kevin du 17 décembre) la repeint d'après
   la planche (`art/personnages/kame_enfant/visage_repeint.jpg`) ; `visage_recolle.py` la reprojette
   sur la peau, passée à 4 096 px : chaque texel de la tête prend le **rapport** repeinture / rendu
   d'origine (lumière et occlusion s'annulent) dans les vues où il est visible, pondéré par cos³ et
   par la part de l'os de la tête (fondu vers le cou) ; recalage par corrélation de phase (3 à 5 px).
   La chaîne refait les vues à l'identique, puis recolle : aucun nouveau crédit à chaque passe.

## Étape « tête » : sculpture de la DA plaquée (17 décembre)

Décision de Kevin : refaire Kamé pièce par pièce, tête d'abord, chaque pièce jugée sur sa planche
(`planche_tete.py`, argile, face / trois quarts / profil sous la DA). Les curseurs MPFB plafonnent
(visages humains moyens) ; la forme vient donc d'une sculpture **TRELLIS** (gratuite, MIT) générée
sur Kaggle depuis les recadrages de la DA (`art/personnages/kame_enfant/trellis/`).

`sculpte.py` (appelé par `kame_enfant.py`, réglage `tete_sculptee`) :
1. repères du visage pointés à l'œil sur des vues quadrillées (`reperes_vues.py` puis
   `reperes_points.py` : coins des yeux, nez, ailes, commissures, menton, glabelle, oreilles) ; côté
   MPFB, des indices de sommets (stables), côté sculpture, des points dans le repère du GLB ;
2. similitude sculpture → tête, puis déformation par spline (r, partie affine) qui amène chaque repère
   MPFB sur celui de la sculpture, pondérée par la part de l'os de la tête (rien sous le cou) ;
3. affinage : point le plus proche de la sculpture sur le visage (≤ 6 mm, hors orbites), écarts
   diffusés sur le maillage (paupières, narines et commissures de MPFB gardées).

Squelette, poids, UV et assistants des yeux sont conservés. Leçons : sans repères, le plaquage au
point le plus proche déplace la bouche et le menton (traits mal appariés) ; des repères sur les
paupières attrapent l'intérieur de l'orbite et font saillir les yeux. Planche :
`docs/tech/captures/kame_enfant_tete_sculptee.jpg`.

## Changement de méthode : générer depuis la DA, puis intégrer (17 décembre)

Le corps MPFB réaliste tordu vers la DA plafonne (planches argile ci-dessus). Kamé est désormais
**généré depuis la DA** par TRELLIS (gratuit) : corps entier depuis les trois vues réunies (bonne
silhouette, tenue et couleurs, visage flou à cette échelle) + buste depuis la vue de face (visage net),
posés l'un sur l'autre et coupés au cou par `tools/assets/trellis/compose_kame.py`. Planche :
`tools/assets/trellis/planche_kame.py`, `docs/tech/captures/kame_enfant_trellis.jpg`. 

Chaîne complète (tout en `blender -b`, aucun crédit) :
1. `compose_kame.py` : corps (`trellis_corps/multi.glb`) + buste (`trellis/tete_face.glb`), coupés au cou ;
2. `rig_kame.py` sur le corps MPFB riggé (`kame_enfant.blend`), articulations pointées sur la vue de
   face (`tools/assets/trellis/kame_articulations.json`) : le squelette Mixamo et le corps MPFB sont
   recalés sur la sculpture, qui reçoit ses poids ; sommets soudés aux coutures UV (sinon la peau se
   fissure en marchant) ; mains, pieds et tête gardent leur direction ;
3. `atlas_kame.py` : décimation, carte UV neuve (îles de la tête agrandies ×2,5), couleur cuite en une
   texture (par l'émission : TRELLIS exporte metallic = 1) ; S21 21 392 triangles, 2048 ; haute
   57 709, 4096 ;
4. `tools/assets/mpfb/reprendre_clips.py … jpeg` : clips du Kamé du jeu, GLB à textures JPEG ;
   `tools/assets/masque_peau.py` : masque de peau (mesurée `612e1f`).

Candidat dans le jeu : `kame_enfant_gen` (`assets/personnages/kame_enfant_gen/`), à la place de
`kame_enfant_ref` dans la planche des peaux. Le Kamé du jeu n'est pas remplacé sans l'avis de Kevin.
Limites connues : raccord du cou visible au col, carte UV morcelée (boucles), genoux et coudes qui se
plissent à la course.
