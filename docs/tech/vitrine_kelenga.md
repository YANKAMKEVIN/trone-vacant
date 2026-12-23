# Vitrine 3D : Kélenga au coucher du soleil

Plan accepté par Kevin le 22 décembre 2026 : amener **une** scène 3D au plus haut niveau (Kélenga le
soir, puis un combat dans la salle du trône) avant de décider de la suite de la 3D. Référence :
l'ambiance d'Expedition 33 (composition, lumière, couleurs), image `DA_CAPITALE`. 0 crédit.

| Étape | Contenu | État |
|---|---|---|
| 0 | quatre vues fixes (`tools/capture/capture_vitrine.gd`) et composition | fait |
| 1 | relief du village, bords, horizon | fait, validé par Kevin le 22/12 |
| 2 | cases variées, cours, traces de vie, végétation | fait, validé par Kevin le 22/12 |
| 3 | lumière du soir, lumière cuite, air vivant | fait, à juger par Kevin |
| 4 | cheveux, peau, tissu, contour des personnages | à faire |
| 5 | combat dans la salle du trône | à faire |
| 6 | mesure S24 / S21 et décision | à faire |

## Composition visée

Kamé entre par le sud. La grand-rue descend vers la place, contourne le grand arbre et remonte vers
le nord ; derrière l'arbre, le Grand Grenier sur sa butte, puis les tables rocheuses violettes sous le
ciel de feu. Trois plans de couleur : terre cuite, or de la savane, violet du lointain.

## Étape 1 : ce qui change

- **Relief** (`trace` de `kelenga.json`) : place à -0,5 m, une cour en palier par case (jusqu'à +0,95 m).
  `lissage` ([TrailField]) fond les paliers en pentes douces ; `bornes: false` : même espace jouable
  qu'avant, aucun point du récit déplacé.
- **Sol** : `usure` ([TrailBuilder], `trail_worn.gdshader`) peint la terre battue dans la prairie là où
  l'on passe, sans dalle ni ruban ; `prairie` ([Meadow]) sème les touffes au vent en un appel.
- **Horizon** : `data/lointain/hautes_savanes.json`. La section `plaine` ([FarPlain], [FarTrees])
  remplace la mer de nuages par un vrai relief jusqu'à 1,7 km, avec tables rocheuses (`forme: table`)
  et acacias parasols. `voile.fond` donne la couleur de la brume au loin, par moment.
- **Grand Grenier** vu du village : silhouette [D] en bâtisses courantes (`distinct` : il emprunte
  les matières de Kélenga sans être Kélenga).
- **Lumière** : premier étalonnage du soir et de la nuit (`climat.etalonnage` du lieu).

## Étape 2 : ce qui change

- **Bâtisses rondes** ([KitVillage], formes dans [KitRound], pièces peintes dans [KitPaint]) : `case_ronde`
  (toit conique à étages, porte cintrée, rideau), `grenier` (sur pierres, échelle taillée). La case de
  Dame Assiatou et une autre restent carrées, pour la variété.
- **Frises peintes** : `motif` (triangles, losanges, chevrons) et `couleurs` ; indigo et or pour Dame
  Assiatou [D]. Motifs géométriques d'invention, à valider par Kevin.
- **Cours** : `tas_bois`, `mortier`, `linge` (étoffes au vent, `cloth_sway.gdshader`), `cloture`, `enclos` ;
  jarres, nattes, marmites, bancs repris des objets du dépôt.
- **Végétation** : touffes au pied des murs (`prairie.pied_murs`), buissons, trois grands arbres dehors.
- **Grand Grenier** : tours rondes au lieu de boîtes ; encore trop pâle le soir (étape 3).
- Champ `dense` d'un objet sans collision : masqué au niveau bas.

Planche : `captures/vitrine_kelenga_etape2.jpg`.

## Étape 3 : ce qui change

- **Soleil du soir** placé derrière le Grand Grenier (`climat.etalonnage.soir` : azimut 205, élévation
  10) : Kamé entre face au contre-jour, les ombres viennent vers lui [D].
- **Foyers allumés** (`lueurs`, [VillageGlow]) : portes éclairées de l'intérieur et tache chaude au
  seuil, le soir et la nuit ; peint, sans vraie lumière. Deux feux de cuisine (`torches`).
- **Grand Grenier** : `voile` (part de brume fixe, par moment) remplace le brouillard du moteur, qui l'effaçait.
- **Matière** : les pièces peintes ont un grain et un relief partagés ([KitVillage] `paint_material`) ;
  la paille et l'herbe ne luisent plus à contre-jour.
- **Air vivant** : poussière dorée le soir (`meteo_visuelle`, aucun effet sur le jeu), béliers parqués
  dans l'enclos (`parc` d'une règle de `faune.json`), tourterelles qui s'envolent.
- **Lumière cuite** refaite pour les quatre moments sur le nouveau terrain.

Planche : `captures/vitrine_kelenga_etape3.jpg`.

## À savoir

- Essai sur téléphone : `tools/profile_device.sh --graphismes haut --depart kelenga_soir`.
- Une cuisson prend ≈ 10 min par moment sous Vulkan logiciel ; à relancer si le terrain change.
- Scène complète : 360 appels, 576 000 triangles au moyen et au haut (budget du moyen : 450 et
  600 000). **Fluidité non mesurée** : S21 et S24 à l'étape 6.
- Toutes les hauteurs, couleurs et places sont [D].

Planche : `captures/vitrine_kelenga_etape1.jpg`.

## Pièces de la science du vent (Blender)

- Formes : `tools/blender/pieces.py` (tubes, tours, pétales, matières), `savanes.py` (case, grenier),
  `vent.py` (anneaux, couronne de verre, tour, lampe). Image de style : `planche_savanes.py -- sortie.png`.
- Jeu : `python tools/blender/jeu_savanes.py` (module `bpy`) écrit `assets/decor/savanes/<pièce>_haut.glb`
  (S24) et `<pièce>.glb` (S21). `pieces.FINESSES` règle le détail ; l'occlusion est cuite dans les sommets.
- Pose : types `case_fleur`, `grenier_vent`, `tour_voiles`, `lampe_vent` des `batisses` ([KitWind]) ; une
  matière (`wind_kit.gdshader`) dont `energie` éteint tout le lieu ; mouvements par [WindMotion].
- Valeurs [D] : tailles, couleurs, vitesses des anneaux, places des lampes et de la tour.
