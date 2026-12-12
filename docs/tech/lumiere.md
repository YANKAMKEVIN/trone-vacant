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
| 3 | grenier, cœur du fourneau, geôles, salle du péage, tour de Mvondo, mine, chambres scellée et de la foudre |
| 4 | villages : Kelenga, Kossa, Sombe, Ekok, Itondo, Mbanda, Mbehla (matin, jour, soir, nuit) |
| 5 | plein air, Hautes Terres : Vallée, bergeries, crêtes des feux, falaises des aigles, fort du col, pierre du serment, sentier des falaises, tour du feu-signal (quatre moments, densité 0,5) |
| 6 | plein air, Grand Fleuve : gué des hippopotames, île aux palétuviers, îles basses, mangrove, péage de la pointe, piste du limon, salines, vannes, tour de la chaîne |
| 7 | plein air, Forêt des Racines : bois sacré, camp rebelle, clairière des armes, couvert, lisière, lisière brûlée, montée, ravin rouge, vieux fromager |
| 8 | plein air, Lacs de Brume et gué : chenal des roseaux, colonne du puits, grand puits, îlot des pêcheurs, puits éteints, rizières en terrasses, gué des deux rives, rive est, rive ouest, camp de l'Aube |
| 9 | plein air, Hautes Savanes et Collines de fer : abords du grenier, camp des déserteurs, col des vents, falaises du vent, piste des termitières, toit de la tour, crête des paratonnerres, mines en pente, piste des scories, grand fourneau |
| 10 | plein air, Monts voilés et Source : cercle des rois, cour d'armes, crêtes, école des monts, forêt des brumes, forge du sommet, passe basse, sentier des brumes, bassin de la Source, chemin des pèlerins, cour des novices, digue de Kossa, gorge des échos, terrasses de la Source |
| 11 | plein air, Capitale : brèche sud, faubourg des teinturiers, plaine du siège, porte du fleuve, toits d'Ekondo |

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

## 4. Villages (lot 4)

Le soleil et le ciel changent avec le moment : un village cuit **une carte par moment**
(`"fichier": "res://assets/lumiere/<lieu>/{moment}.lmbake"`, [BakedLight] `file_of(layout,
moment)`), et le lieu pose celle du moment de la partie. Cuisson :
`tools/cuire_lumiere.sh <lieu> "" <moment>` (≈ 4 min chacune sous Vulkan logiciel).

- **Ciel** : pas de remplissage. Le ciel de la cuisson est une couleur uniforme, l'ambiance du
  moment ([SkyProfile] au niveau haut), **convertie en linéaire** (la cuisson la lit telle quelle
  alors qu'en jeu elle est en sRGB : sans conversion, la nuit sortait trois fois trop claire).
  Un sol à découvert reçoit donc la même lumière qu'avant ; le pied des murs, le dessous des
  auvents et les ruelles entre les cases s'assombrissent doucement.
- **Soleil et lune** : la lumière du moment (`bake_mode` dynamique) : seul son rebond est cuit
  (le sol rouge qui rosit le mur), sa lumière directe et ses ombres restent en temps réel.
- **Terrain tracé** (Ekok, Itondo, Mbanda, Mbehla) : [TrailBuilder] donne au terrain et aux
  voies des UV2 vus du ciel (un texel pour 0,2 m) ; [BakedLight] les reconnaît à leurs UV2.
- [D] : qualité moyenne, 2 rebonds, densité 0,8 ; la météo (pluie, brume) ne change pas la carte.

Coût : quatre cartes par village, compressées sur le téléphone (≈ 0,1 à 0,5 Mo chacune une fois
allégées, section 5) ; aucun calcul de lumière en plus en jeu. Planche :
`docs/tech/captures/lumiere_villages.jpg`.

## 5. Poids des cartes

Une carte sortie de la cuisson remplit tout son atlas, mais le jeu n'en lit qu'une petite part :
les objets peints (herbes, arbres, colonnes…) y ont leur place pendant la cuisson, puis sont
retirés de ses utilisateurs (ils gardent la lumière ambiante). Dans la Vallée, 96 % des texels
n'étaient plus jamais lus. `tools/lumiere/alleger.sh` (lancé par `tools/cuire_lumiere.sh` après
chaque cuisson, sans danger relancé sur une carte déjà allégée) :

- met à zéro les texels hors des rectangles des utilisateurs, avec une marge de 4 texels [D]
  (filtrage, blocs 4 × 4 de la compression) ;
- ôte les tranches de la fin que plus personne ne lit (moins de mémoire vidéo aussi) ;
- arrondit la mantisse des demi-flottants (6 bits gardés sur 10 [D] : 0,8 % d'écart au plus,
  moins que la compression BC6H/ASTC du téléphone) ;
- réécrit l'EXR en ZIP (Godot le lit ; la cuisson écrit du PIZ).

Effet : les 50 cartes déjà cuites passent de 118 à 9 Mo, à l'écran rien ne change (captures
identiques hors flammes, rayons et eau animés : `docs/tech/captures/lumiere_allegee.jpg`).
Garde-fous : `tools/lumiere/test_alleger.py` (CI), `test_every_user_reads_an_existing_slice`.

`tools/cuire_lumiere.sh --plein-air <lieu>…` cuit les quatre moments de chaque lieu dans une seule
séance de l'éditeur (le démarrage de l'éditeur sous Vulkan logiciel coûtait autant que la
cuisson).

## Suite

Les autres lieux en plein air (routes, campements, sanctuaires) suivent la même méthode, en
densité 0,5 [D] (2,5 fois moins de texels que les villages, demande du 12 décembre). Lot 5
(Hautes Terres, 8 lieux) : 32 cartes, 1,6 Mo en tout une fois allégées (20 à 70 Ko chacune) ;
≈ 2 min de cuisson par carte sous Vulkan logiciel. Planche avant/après (soir au fort du col,
jour aux crêtes des feux, matin aux bergeries, nuit à la pierre du serment) :
`docs/tech/captures/lumiere_plein_air_lot1.jpg` : ombre douce au pied des murs, des enclos et
des pierres, sol un peu plus riche ; rien d'autre ne bouge. Lot 6 (Grand Fleuve, 9 lieux, plus
étendus) : 36 cartes, 5,9 Mo ; planche `docs/tech/captures/lumiere_plein_air_lot2.jpg`. La nuit,
le sol à découvert loin des feux est un peu plus sombre qu'avant (il prend le ciel cuit au lieu de
l'ambiance), comme dans les villages : à juger sur le téléphone. Lot 7 (Forêt des Racines, 9
lieux) : 36 cartes, 2,1 Mo ; effet discret sous le couvert (planche
`docs/tech/captures/lumiere_plein_air_lot3.jpg`). Lot 8 (Lacs de Brume et gué, 10 lieux) : 40
cartes, 5,7 Mo (`docs/tech/captures/lumiere_plein_air_lot4.jpg`). Lot 9 (Hautes Savanes et
Collines de fer, 10 lieux) : 40 cartes, 2,2 Mo (`docs/tech/captures/lumiere_plein_air_lot5.jpg`).
Lot 10 (Monts voilés et Source, 14 lieux) : 56 cartes, 4,1 Mo (`lumiere_plein_air_lot6.jpg`).
Lot 11 (Capitale, 5 lieux) : 20 cartes, 1,2 Mo (`lumiere_plein_air_lot7.jpg`).

**Bilan** : les 65 lieux en plein air qui ont un climat sont cuits, 260 cartes pour ≈ 23 Mo.
Restent sans cuisson les lieux sans climat (forêt du fleuve, grande cour, jardins du fleuve, portes
des veilleuses : ils ne prennent pas le ciel du moment) et les bancs d'essai. Le test
`test_every_baked_user_is_found_in_the_built_room` bâtit chaque lieu une fois pour ses quatre
moments puis le libère (sinon plafond de corps physiques de Jolt dépassé). À mesurer sur le S21 au niveau moyen
(`tools/profile_device.sh --graphismes moyen`).
