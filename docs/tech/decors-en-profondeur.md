# Décors en profondeur — méthode réutilisable

Apprentissage de la cour d’Ekondo, PR #340, demandé par Kevin le 17 décembre 2026.
Les principes se réutilisent ; chaque région garde sa palette, son relief et son biome.
Les résultats artistiques doivent être vérifiés dans chaque scène, jamais supposés acquis.

## Composer par distance

1. Premier plan jouable : volumes détaillés, silhouettes soignées, collisions et ombres utiles.
2. Plan intermédiaire : reliefs en volume et quelques arbres qui apportent une vraie parallaxe.
3. Lointain : masses forestières continues et silhouettes peintes en profondeur. Espacer les
   strates, varier leur profil et refroidir les couleurs avec la distance ; garder les repères
   régionaux visibles. Les peintures sont des éléments du moteur, pas des captures retouchées.

`game/world/forest_layers.gd` regroupe les plans fixes en un seul maillage et matériau, éclairés par le lieu, sans collision
ni ombre. Configuration de référence : `data/decor/cour_ekondo.json`,
`vegetation.boisement.massif_peint` : texture, seuil alpha, puis position, taille, couleur,
orientation et miroir de chaque strate. Le module est réutilisable ; son branchement dans
les autres scènes sera fait et vérifié scène par scène.

Une peinture de lointain ne remplace pas un arbre qu’on approche, ni un bâtiment qu’on visite.
Éviter de montrer les panneaux de profil ; prévoir une couverture latérale au-delà du champ et atténuer les bords aux raccords ; vérifier la plage réelle de la caméra d’exploration
et de combat. Les plans restent dans le monde, avec une parallaxe entre eux. Si la caméra
peut les contourner, préférer des volumes ou un dispositif de panorama approprié.

## Fabriquer l’habillage

Définir d’abord les masses et les vides depuis la caméra jouée. Générer ou peindre une forêt
continue plutôt qu’une rangée d’arbres isolés. Conserver source, prompt, droits et empreinte.
Préserver l’alpha véritable ; ne pas inventer un détourage à partir de la couleur du ciel.
Réduire seulement aux contraintes de livraison. Vérifier les franges sur un fond clair et sombre.

Import 3D : compression VRAM (`compress/mode=2`), mipmaps, bord alpha corrigé. Utiliser une
découpe alpha plutôt qu’un grand voile translucide ; contrôler les crénelages et le coût par
pixel. Ne pas faire projeter une ombre de panneau géant sur le terrain jouable. La matière doit
suivre la lumière du lieu ; une peinture à lumière précuite ne garantit pas un bon résultat de
nuit. Vérifier les moments réellement montrés avant de les déclarer validés.

## Ce qui a échoué à Ekondo

- Une crête en deux versants raides lit comme une falaise herbeuse : élargir les pentes,
  varier les normales et le profil, pas seulement la texture.
- Répéter une texture d’herbe ne crée pas une forêt : composer la couverture végétale.
- Quelques couronnes lisses à bas nombre de faces produisent des losanges sur des tiges.
- Ajouter des arbres isolés ne crée pas une masse forestière continue.
- Un panneau trop étroit laisse un bord vertical près de la galerie : prévoir la couverture
  latérale et des bords atténués, puis vérifier un décalage de caméra.
- Une canopée hors champ peut supprimer la lumière du duel : contrôler son ombre séparément.
- Les couleurs de sommets sans conversion sRGB peuvent donner des aplats délavés.
- Les faces inversées peuvent fausser l’éclairage même si les deux côtés sont rendus.

Les essais refusés et leur provenance sont conservés dans les dossiers `native_v*` de la cour.
Ne pas réintroduire un procédé refusé sans une nouvelle preuve visuelle convaincante.

## Vérifier et décider

Pour les arbres proches, conserver un tronc et des branches en volume : courbes interpolées,
normales radiales lissées et écorce répétable avec relief. Des rameaux détourés sur des cartes
pliées donnent plusieurs feuilles par instance ; réduire les quantités en conséquence et
contrôler l’alpha sur le GPU réel. Le lissage des tubes reste optionnel : ne pas arrondir
involontairement les poutres et les pierres des autres décors.

Au pied des murs, préférer une bande de terre de largeur variable et à bord fondu, complétée
de quelques pierres et pousses groupées. Garder les détails hors de la zone du duel et des
passages, sans collision ni ombre supplémentaire. Vérifier les hauteurs sur le vrai sol :
une bande enterrée ou des pierres flottantes échappent facilement à une revue de code.
Adapter matériaux et végétation au biome avant réemploi ; cette passe ne modifie pas les
autres scènes.

Comparer concept, avant et après à caméra, résolution et niveau graphique identiques :
- formes naturelles et raccords de relief ;
- végétation groupée en masses crédibles, sans répétition évidente ;
- plans distincts par forme, couleur et brume ;
- personnages, attaques, ombres et commandes lisibles.

Écrire un verdict par critère, avec les insuffisances. Un résultat techniquement vert peut
rester artistiquement refusé. Les tests contrôlent les accès, le budget, l’orientation des
faces, les matières, l’alpha et les ombres ; ils ne prouvent pas la beauté. Revoir aussi la
caméra en mouvement et les raccords latéraux avant de généraliser la méthode.

Les chiffres de `SceneStats` sont des estimations d’ensembles précis, pas des FPS. Distinguer
la salle seule du banc complet avec acteurs et ciel. Conserver les budgets des trois niveaux.
Tests locaux headless/Dummy ; captures réelles sur Xvfb/Dummy distant si aucune fenêtre locale
n’est autorisée. Les validations non réalisées (nuit, déplacement, téléphone) restent explicites.

Le banc `tools/capture_duel_vivant.sh --apercu-cour` conserve les deux vues principales à
caméra de jeu inchangée et produit deux contrôles statiques décalés de ±2 m. Ces vues ne
constituent pas un parcours complet de la caméra d’exploration et ne le remplacent pas.

Preuve de référence : `docs/qa/cour-ekondo-massif-peint.md`, `native_v8/`. Intégration du
lointain acceptée sur le cadrage du duel et les deux décalages contrôlés. Les autres scènes,
les moments de nuit et les parcours complets de caméra ne sont pas validés par cet exemple.

## Autour d'un petit lieu de nuit : `dehors` (jardins et forêt du fleuve)

Un lieu à ciel ouvert sans climat s'ouvre par ses données seules, sans toucher au jeu :

- **limites** : `murs.invisibles` (les murs retiennent sans se voir) et `murs.ouverture_nord` (baie
  de toute la hauteur, `centre` et `largeur` ; la collision du mur reste entière) ;
- **`dehors`** ([PlaceOutside]) : terres, `bosquets` (pièces modelées des régions, un appel de dessin
  par ligne), `touffes`, `arbres` ([EkondoVegetation] `plant`), bancs de `brumes`, `lucioles`,
  `foret_peinte` ([ForestLayers]) ; l'eau reste dans `nappes` ;
- **ciel** : `ciel.peint` ([PlaceSky]) prend une peinture de [SkyPaint] et place la lune
  (`astre_deg` : hauteur, cap), plus basse que la lumière qui fait les ombres [D] ;
- **eau de nuit** : `ciel`, `reflet` et `lune` d'une nappe (traînée de lune, [RunningWater]) ;
- **lumière** : `moon.remplissage`, lumière d'en face sans ombre, contre les aplats noirs à contre-jour ;
- **sentier** : `trace.usure` avec `retrait` (l'herbe mange le bord).

Règles apprises : la caméra de jeu ne voit pas au-delà de 80 m, tout le fond tient en deçà ; une
version `_loin` vue à moins de 25 m montre ses triangles ; deux bancs de brume larges qui coupent un
panneau peint laissent une arête droite. Contrôle : `tools/capture/capture_decor_prologue.gd`.

Réglages de nuit du second tour (tous [D], par défaut sans effet ailleurs) : `ciel.peint` accepte
`astre_rayon`, `astre_eclat` et `halo` ; une nappe, `eclat` et `lune.demi_angle_deg` (traînée
étroite) ; `trace.usure`, `sourde` (mousses moins vives) et `au_dela` (terre
prolongée hors du lieu, pour l'œil seul) ; un objet teinté, `reflet` (feuilles
mates sous la lune) ; une terre, `rive` (bord d'eau irrégulier) ; un bosquet, `ecorce`
(`bark_kit.gdshader`) ; `dehors.pieux`. Un arbre d'[EkondoVegetation] a ses propres `reglages`.
Appris : le reflet spéculaire de la lune blanchit l'eau, les terres et les fougères vues à contre-jour ;
le baisser avant de toucher aux couleurs.

## Objets modelés et pins des Monts (chapitres 1 et 2)

- **Objet modelé** ([ModeledProp]) : une ligne de `props` dont `model` est `data/decor/pin_monts.json` ou
  `mannequin_corde.json` est bâtie dans le moteur, à la même pose et avec la même collision qu'un `.glb`.
  `forme` (`tordu`, `droit`) est facultatif ; la silhouette (quatre par forme) vient du nom de l'objet.
- **Pin** ([PineMesh], `pine.gdshader`) : une surface, un appel de dessin ; écorce déroulée sans étirement, nappes de
  rameaux détourés, normales de la nappe entière. **Option par lieu** : seuls les lieux qui nomment
  `pin_monts.json` changent (liste tenue par `test_modeled_props.gd`) ; les autres gardent `pin_tordu.glb`.
- **`dehors.pins`** ([PineGrove]) : pins hors du lieu, par `points` ou en `couronne` (terrain qui plonge, percées),
  un appel de dessin par quartier ; `leger` et `dense` pour les rangs éloignés (masqués au niveau bas).
- **Cour d'armes** ([MountainYard], `data/decor/cour_monts.json`) : sable ratissé (`raked_sand.gdshader`), pierre
  sèche ([DryStone]), dojo, resserre, portail. L'ancienne cour (`cour_ekondo.json`) reste constructible : le champ
  `architecture` du lieu choisit.
- **Lointain réglé pour un seul lieu** : `lointain.reglages` (`voile`, `panorama`, `anneaux.<id>`) ; un anneau
  accepte `boise` ([FarWoods], versant de pins) et `fondu` (part de brume au bas du versant).

## Crêtes, sentier et forêt des brumes (chapitres 1 et 2, second lot)

Toutes ces options sont inactives par défaut : seuls les lieux qui les écrivent changent.

- **Arête au-dessus des nuages** (`trace.arete`, [RidgeGround], `ridge_ground.gdshader`) : herbe projetée selon la
  pente, roche à deux échelles, brume qui monte des nuages ; le bord naturel ([FarEdge]) prend la même matière.
  `arete.brume` [bas, haut] en hauteur du lieu : au-dessous, rien ne pousse et la paroi est noyée.
- **Arête étroite** : `trace.talus.hauteur` très négative (Crêtes : −26 m sur 10 m). Le praticable, sa collision et
  les bords invisibles ne bougent pas ; seuls les objets posés hors du praticable sont à rapprocher (quatre pins).
- **Mer de nuages en relief** (`mer_nuages.bancs`, [CloudSea] ; `horizon` : où elle se perd dans la brume) et **pics** qui la percent (`pics`, [MountainMesh]),
  dans `lointain.reglages` du lieu ; `mer_nuages.altitude` la remonte sous un lieu élevé.
- **Repère et éperon modelés** : `repere.forme` et `reperes_lieux.<id>.eperon.forme` = `massif`. Un groupe lointain
  accepte `torches` (halos) et `foyer` (une lumière sans ombre), allumés aux moments de ses fenêtres.
- **Anneau `absent`** : remplacé par des pins modelés (`dehors.pins` avec `semis`, posés sur le terrain hors des voies).
- **Panorama** : `entier` (toute la peinture), `brume` (part noyée à son pied), `ciel` [début, fin] (parts de la hauteur où
  la bande cède au ciel peint, à la lune et aux étoiles).
- **Lumière d'un lieu** (`climat.etalonnage.<moment>`) : `diffusion` (part de l'astre dans le brouillard) et `astre`
  (`deg` [hauteur, cap], `rayon`, `eclat`, `halo`), pour l'œil seul : les ombres suivent toujours `azimut`.
- **`dehors.brumes.accord`** : la couleur des bancs suit le brouillard du moment.
- **Stèle gravée** ([RuneStele], `data/decor/stele_sommet.json`) : dalle de roche, signes creusés, filet turquoise.

- **Relief retouché** (`trace.reliefs` : [{centre, rayon, hauteur}]) : hors du praticable seulement ; dégage une vue
  (refuge vu dès le bas du Sentier) ou comble une encoche (cairn des Crêtes). `arete.finesse` 2 : lèvre courbe, sans dents.
- **Chemins fondus** (`trace.bords_fondus`, m ; [SoftPath]) : lisières et bouts effacés dans le terrain.
- **Brumes** : `dehors.brumes.pres` [début, plein] (m) ne les laisse pas passer devant le héros ; `brume_altitude`
  basse évite que le brouillard de hauteur blanchisse un lieu en creux. `ombre_opacite` : ombres de nuit moins bouchées.
- **Groupe lointain** : `visible_des` (m) l'efface de près ; `fenetres.halo` et `facade` règlent ses lueurs ;
  `repere.forme` `fumee` : la montagne est celle de la peinture. `lointain.reglages.brumes.<moment>` : couleur du voile.

Appris : le panorama peint ne montrait que sa **moitié haute** partout (un `CylinderMesh` n'a que v = 0 à 0,5 sur son
flanc). `panorama.entier` la montre en entier et remplace les anneaux en aplat ; Crêtes, Sentier, Forêt des brumes et Cour
d'armes l'utilisent. Les autres lieux gardent l'ancien cadrage tant qu'on ne les a pas relus un par un.

Appris : les « arbres blancs » de nuit venaient de la lumière de lune diffusée par le brouillard (0,15, commun à tous
les lieux), multipliée par l'exposition 1,75 ; `diffusion` à 0,02 leur rend le bleu de la brume.

Appris : dans un lot [EkondoMesh], un volume sans couleur de sommet fondu avec un bloc arrondi sort noir
(`painted` lui donne du blanc) ; une peinture sombre et contrastée (falaise) ne fait pas une bonne pierre taillée.

## Gorge, stèles et talus (chapitres 1 et 2, troisième lot)

Toutes ces options sont inactives par défaut ; valeurs [D].

- **Parois d'une gorge** (`dehors.falaises`, [CliffWall]) : falaise modelée le long de `points`, hors du praticable et
  sans collision. `envers` retourne la face, `hauteur`, `saillie`, `corniche`, `recul` et `graine` font la forme,
  `ombre` et `mousse` la peinture des fentes. Elle partage la matière de l'arête et la brume du moment.
- **Signes creusés** (`gravure`, m, dans la description d'une stèle) : entaille en V à la place du signe posé à plat.
- **Dalles** : `clarte` éclaircit une image trop sombre ; elle multiplie en sRVB, donc 2,6 fait déjà environ huit fois
  plus de lumière. `plages` {albedo, tile_m} : seconde image multipliée, plus large, qui casse la répétition.
- **Talus sans herbe étirée** (`trace.arete.incline`) : l'herbe est aussi lue sur deux plans à 45°. Vers 35 à 50°, les
  trois axes seuls l'allongent et la seconde lecture, vue de dessus, étire les cailloux. Deux lectures de plus.
- **Crête plantée** (`dehors.touffes[].crete`, [CrestTufts]) : touffes là où le sol est bombé, jamais sur une voie.
- **Pins lointains** (`dehors.pins[].voile`, 0 à 1) : part de la brume du moment, à la place du brouillard du moteur qui
  en faisait des aplats roses. **Groupe lointain** : `teintes` {matière: couleur}, pour accorder un chaume seul.

Appris : une couleur de brouillard presque neutre (`#1f2736`) vire au mauve sous l'exposition de nuit ; `#14293c` reste
bleu-gris. Au niveau bas, `dense` masque les touffes de crête et les pins du rebord (budget de 250 000 triangles).

## Pierre posée, salle haute, bords adoucis (chapitres 1 et 2, quatrième lot)

Toutes ces options sont inactives par défaut ; valeurs [D].

- **Salle haute des Monts** (`architecture` genre `salle_monts`, [GreatHall], `data/decor/salle_haute.json`) : bâtisse
  du point focal de l'École, soubassement et terrasse de pierre sèche, enduit, chaume, portique et bannières.
- **Pierres autour d'un lieu** ([StoneWork], matière `galet` du lieu, sans ombre portée) : `dehors.pierres` (rochers sur
  une lèvre ou une corniche), `dehors.dallages` (cercles de dalles presque au ras du sol, sans collision) et
  `dehors.enclos` (muret bas qui suit un rectangle aux coins ronds ; seuls ses coins arrêtent le héros).
- **Murets en galets** (`galets` sur une bâtisse `muret`) : une seule matière avec les murs voisins.
- **Zone au bord fondu** (`fondu`, m) : le pavage s'efface dans l'herbe ; la dalle d'origine reste, cachée, pour sa
  lumière cuite. `meandre` (m) : larges avancées et reculs du bord.
- **Lèvre propre à un lieu** (`lointain.reglages.bords`) : mêmes clés que `bords` de la région. Un petit lieu rond a
  besoin d'un `bruit` faible, sinon son bord d'herbe s'ouvre d'une encoche.
- **Pins lointains sobres** (`dehors.pins[].sobre`, 0 à 1) : retire le bleu de la brume, cobalt de nuit.

Appris : un éperon lointain en aplat se lit comme un panneau translucide derrière les cases ; en `forme` `massif`, abaissé
par `altitude`, l'École redevient un village sur sa colline. Un rocher posé sur la crête d'un ravin semble flotter vu de
côté : le reculer d'un mètre vers le sol plat, ou l'enfoncer dans la pente.

Appris : des joints effacés au milieu d'un pavage venaient de la texture, dont les bords avaient été fondus l'un dans
l'autre (pierres dédoublées). `tools/assets/raccord_texture.py` recoud le centre net de l'image, sans génération.

## Chute dans une vasque (`chutes`, `game/world/basin_fall.gd`)

Une chute a un départ et une arrivée : `{id, faite, vasque, rayon, largeur, couleur, pierre, surface, bruine, filets}`. Trois
voiles bombés dans un seul maillage (`basin_fall.gdshader`, filets sans image), nappe à cercles (`basin_pool.gdshader`),
vasque tournée sur sa console, rochers de part et d'autre de l'encoche. Les rubans `cascades` ne changent pas.
`dehors.roches {objets, roche, mousse, pente, relief}` donne à un objet modelé la roche des parois voisines ([CliffWall]).
`regard_arrivee` d'un lieu `{deg, depuis: [x, z], rayon}` : qui arrive là, tourné vers le nord, a les yeux levés de `deg` ; le
cadrage d'exploration revient après 2 m, ou dès que le pouce bouge la caméra ([FollowCamera].look_up). `maille` et `crete` d'une
falaise : maille fine et faîte dentelé pour une paroi vue de près.
