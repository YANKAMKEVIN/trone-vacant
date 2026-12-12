# Lumière cuite et matières en relief

Lot de rendu tiré des deux premières pistes de `docs/tech/budget-s21.md` (réalisme stylisé, choix
de Kevin du 11 décembre : « surtout pour la lumière et les matières »). Commencé dans la salle du
trône ; s'étend lieu par lieu.

## 1. Lumière indirecte cuite (LightmapGI)

La lumière qui rebondit (la torche qui rosit le mur, l'ombre douce au pied des colonnes, les coins
qui s'assombrissent) est calculée une fois et lue en jeu comme une texture : presque rien à
calculer sur le téléphone. Les torches restent vivantes (vacillement, ombres en temps réel) :
seule leur part indirecte est cuite (`bake_mode` dynamique).

- **Données** : section `lumiere_cuite` du lieu (`fichier`, `qualite`, `rebonds`, `densite`,
  `remplissage`). Un éclairage du lieu (`eclairages.deuil`…) a sa propre cuisson.
- **Cuisson** : `tools/cuire_lumiere.sh <lieu> [éclairage]` (≈ 5 min sous Vulkan logiciel, bien
  moins sur le Mac). L'éditeur bâtit le lieu comme en jeu, l'extension `addons/cuisson_lumiere`
  presse « Bake Lightmaps », retire les objets peints des utilisateurs de la carte et écrit
  `assets/lumiere/<lieu>/<éclairage>.lmbake` + `.exr`. **À relancer** dès que l'architecture,
  les torches ou les objets du lieu changent (le test `test_baked_light` refuse une carte dont un
  chemin ne retrouve plus son volume).
- **En jeu** : [BakedLight] pose le nœud `LumiereCuite` à côté de la salle. Les volumes construits
  (sol, murs, plafond, marches, tapis, tentures) reçoivent la carte (UV2 des PrimitiveMesh).
  Les objets peints (colonnes, trône, braseros) **font de l'ombre pendant la cuisson** (copie
  dépliée en UV2), mais en jeu ils gardent la lumière ambiante, comme les personnages.
- **Remplissage [D]** : une surface cuite ne reçoit plus la lumière ambiante du lieu. Une grille
  de 2 × 4 lumières douces de la couleur de l'ambiance (énergie 2,2 = `force` 1,467 × l'ambiance, à 6,5 m), présentes seulement
  pendant la cuisson, rend la lueur bleue de la nuit (sans elle, la salle virait à l'orange et le
  tapis au noir).

[D] : qualité moyenne, 3 rebonds, densité 1 (texel des volumes : 0,2 m), carte non
directionnelle, sans sondes (les sondes assombrissaient trop les objets peints : la colonne de
l'entrée devenait presque noire).

Coût : une texture de 2 Mo (exr ; compressée ASTC/ETC2 sur le téléphone) par éclairage, une
lecture de texture de plus par pixel des volumes. Aucun appel de dessin ni triangle en plus.

## 2. Matières en relief

`tools/assets/relief.py <texture>` tire de chaque peinture une carte de relief (normal map,
convention OpenGL) et une carte de rugosité, sans crédit : la hauteur est lue dans la peinture
(joints et creux sombres, reliefs clairs) sur trois échelles, en boucle pour que la texture se
répète sans couture. [SurfaceMaterial] trouve tout seul `<texture>_normal.jpg` et
`<texture>_rugosite.jpg` ; `relief` dans la surface du lieu règle la profondeur (0 : lisse).

Salle du trône [D] : murs `--force 2.5`, sol `--force 1.2 --ecart 0.3`, tapis `--force 1.5
--ecart 0.1`. La carte de rugosité (moyenne 0,8) module la `roughness` du lieu : les joints sont
plus mats, l'or des incrustations plus brillant.

Coût : deux textures 1 024 px de plus par matière (compressées, mipmaps).

## Comparaison

`build/captures/` : `godot --path . -s tools/capture/capture.gd -- --graphismes=haut
--vue=3.5,4.5,12,-1,2,-9` (la nef) et `--vue=-2.5,1.8,-3.5,-6.5,1.6,-8` (colonne et mur sous une
torche). Planche avant/après : `docs/tech/captures/lumiere_salle_du_trone.jpg`.

## Lieux cuits

| Lot | Lieux (éclairages) |
|---|---|
| 1 | salle du trône (nuit, deuil) |
| 2 | antichambre ; appartements de l'aube et de Ngono (base, nuit ; la fête reprend la base) ; couloirs des servantes et sans lune ; chambre d'Aya ; refuge des maîtres ; maison des soins |

Lot 2 [D] : remplissage de la couleur de l'ambiance du lieu, `force` 1,5 × l'énergie de l'ambiance,
une lumière tous les ~6 m, à 72 % de la hauteur. Relief sur 15 textures du prologue et du
chapitre 1 (murs `--force 2`, sols `1.2`, nattes, tapis et chaume `1.2 --ecart 0.1`, bois `1.5`) :
elles servent aussi en plein air (falaises, terre, pierre sèche), qui gagnent donc le relief.
Cartes en JPG (≈ 1 Mo la paire au lieu de 3 en PNG ; compressées pour le GPU de toute façon).

Vues d'ensemble : `godot --path . -s tools/capture/capture_lumiere.gd -- <lieu>[:<éclairage>]…`.
Planche du lot 2 : `docs/tech/captures/lumiere_interieurs.jpg`.

L'éditeur sous Vulkan logiciel tombe parfois au démarrage : `tools/cuire_lumiere.sh` le relance
(trois essais) et réessaie la cuisson si un import concurrent la fait échouer.

Lot 3 : grenier, cœur du fourneau, geôles, salle du péage, tour de Mvondo, mine, chambres scellée
et de la foudre ; relief sur l'herbe, le sol de forêt et le sable. **Correctif** : beaucoup de
salles couvertes prennent leur ciel du climat (nuit bleutée des Hautes Terres…), pas de leur
`ambient`. [BakedLight] `fill_light` donne au remplissage la lueur que le lieu a vraiment en jeu
(climat, sinon ambiance ; `remplissage.couleur` l'impose) ; antichambre, appartements de Ngono et
chambre d'Aya recuits. Moment du climat : celui du lieu (un moment sauvegardé différent garde la
même cuisson) [D]. Planche : `docs/tech/captures/lumiere_interieurs_lot3.jpg`.

Perf : le S21 tient 35 images/s au niveau moyen dans la salle du trône ; cible choisie par Kevin
le 11 décembre : 30 images/s tenues, visuels gardés. La lumière cuite n'ajoute aucun calcul de
lumière en jeu. Levier gardé en réserve si la chaleur fait passer sous 30 : torches cuites en
entier (`bake_mode` statique) sur les murs et les sols, au prix de leur vacillement sur les murs.

## 3. Reflets locaux (ReflectionProbe)

Piste 3 de `docs/tech/budget-s21.md`. [RoomReflections] pose une sonde de reflets dans chaque
salle intérieure cuite (`lumiere_cuite`) : elle couvre toute la salle (projection en boîte, marge
0,2 m [D]), regarde depuis le centre à 1,6 m [D] et n'est rendue **qu'une fois**, à l'arrivée
(sans ombres). Les métaux et les sols cirés reflètent alors la salle chaude des torches au lieu de
la lueur bleue unie de l'ambiance : bronze des colonnes et des braseros, or des lions du trône,
reflets des flammes sur les dalles. Effet discret, voulu.

- **Données** : section `reflets` du lieu (`centre`, `taille`, `origine`, `intensite`) ; `false`
  l'écarte ; une section seule en donne une à une salle non cuite.
- **Niveau** : clé `reflets` de `data/graphics/tiers.json`, **haut seulement** ; une sonde masquée
  n'est jamais rendue. Essai sur téléphone : `--reglages reflets:true`.
- **Mesuré sur le S21** (12 décembre) : 4,6 ms de carte graphique dans la salle du trône et 130 Mo
  de mémoire vidéo avec l'atlas par défaut ; sous 30 images/s à chaud au moyen, d'où le retrait.
  Atlas réduit à 4 sondes (`rendering/reflections/reflection_atlas/reflection_count`).
- **Coût** : aucun appel de dessin ni triangle en plus, mais la lecture de la sonde sur chaque pixel
  coûte cher sur le S21 (ci-dessous).

Planche avant/après (niveau haut, rendu logiciel) : `docs/tech/captures/reflets_salle_du_trone.jpg`
(`tools/capture/capture.gd -- --reglages=reflets:false` pour l'avant).

## Suite

Les villages et les lieux en plein air couverts. À mesurer sur le S21 au niveau moyen
(`tools/profile_device.sh --graphismes moyen`).
