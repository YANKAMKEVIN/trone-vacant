# Le Trône vacant 2D

Lancé par Kevin le 12 décembre 2026 : une version 2D du jeu **en parallèle de la 3D**, qui
continue. La 3D a du mal à atteindre un rendu net et parfait ; la 2D peinte doit sécuriser une
excellente version. Références de Kevin (`docs/design/apres-le-jeu.md`) : Octopath Traveler,
Sea of Stars, Unicorn Overlord. **Style choisi par Kevin le 12 décembre : peint HD (Vanillaware)**,
décors et personnages peints dans la DA déjà validée du Trône (images de `docs/design/reference/`).

## Où elle vit

Dans ce dépôt, comme une **seconde appli** : rien n'est copié.

| Partagé avec la 3D | Propre à la 2D |
|---|---|
| récit : 500 scènes, déclencheurs, acteurs (`data/recit/`) | cartes peintes `data/deux_d/lieux/<lieu>.json` |
| mise en scène : [StoryDirector], dialogues, choix, cartons, bannières | lieu [Place2D], héros [Hero2D], personnages [Figure2D] |
| sauvegarde (enveloppe, migrations, format v7) et `Saves` | emplacement `partie_2d` (jamais la partie 3D) |
| combat (`core/battle/`), équipe, progression, traduction | démarrage [Boot2D], bot [Bot2D] |

Le récit ne connaît plus le lieu 3D : il passe par [StoryHost] (`game/story/story_host.gd`),
que fournissent [PlaceStoryHost] (3D) et [Place2DStoryHost] (2D).

**L'appli Android 2D** : preset d'export « Android 2D » (`dev.kevin.tronevacant2d`, nom « Le Trône
vacant 2D ») avec la fonction d'export `deux_d`, qui choisit la scène principale
`game/deux_d/boot_2d.tscn` (`run/main_scene.deux_d` dans `project.godot`). Les modèles et décors
3D (`assets/personnages`, `assets/decor`, `assets/lumiere`, `assets/animations`) n'y entrent pas.
`PRESET="Android 2D" tools/build_android.sh build/trone-vacant-2d-debug.apk`.
Sur ordinateur : `godot --path . res://game/deux_d/boot_2d.tscn -- --depart=prologue`.

## Les cartes

Une carte = une peinture (couches), des murs (polygones en px) et un **plan** qui relie la carte
au lieu du récit : `px = origine + (x × echelle.x, z × echelle.y)`, où (x, z) sont les mètres du
récit. Tout ce que le récit place en mètres (déclencheurs, acteurs, voyages, bot) suit donc la
carte sans être réécrit ; quand la peinture ne suit pas le lieu 3D, la carte **replace** un
déclencheur ou un acteur par son id (`declencheurs.<id>.position`, en px ; `"absent": true` le
retire). Nom et contexte viennent du lieu du récit (déjà traduits). La partie garde la position
en mètres du récit : même format de sauvegarde que la 3D. Une position qui tombe dans un mur de
la peinture renvoie au départ de la carte.

- Taille des personnages : leur taille réelle (`data/deux_d/figures.json`, `hauteur_m`) × `echelle.x`.
- Caméra : suit le héros sans sortir de la carte ; une carte plus petite que l'écran reste
  centrée, posée dans le noir (diorama) [D].
- Vitesses [D] : marche 2,2 m/s, course 4,4 m/s (joystick au bout, ou `run`).

## Personnages peints

Recette de Pokemake (validée sur le S24) : une planche 4 × 4 par personnage, lignes bas, gauche,
droite, haut ; colonnes passage, pas gauche, passage, pas droit ; pieds sur la même ligne, fond
transparent. Ancre d'identité : les fiches `PERSO_01_JUMEAUX` (face, dos, profil) ; pour les
autres, une fiche tirée de leur modèle 3D (`tools/capture/fiche_2d.gd --perso=…`, face, profil,
dos sur fond gris → `docs/design/reference/fiches_2d/`), pour garder la tenue du jeu 3D. Découpe :
`tools/art/planche_2d.py` (fond blanc → transparent, pieds alignés ; `--gauche=miroir-droite`
quand la génération a peint deux fois le profil droit). Sans planche, une silhouette neutre
(validation technique seulement, règle 10).

## Fabrication des images

Higgsfield **illimité sur le site** (Nano Banana Pro, 0 crédit), dans le Chrome de Kevin, une
génération à la fois (deux places pour tout le compte). Les images se récupèrent par l'historique
du connecteur (`show_generations`, lien brut). Les références (fiches de personnage) passent par
la bibliothèque du site.

- Appartements de l'Aube : `assets/deux_d/lieux/appartements_aube/fond.webp` (2048 px).
- Grande cour : `assets/deux_d/lieux/grande_cour/fond.webp` (2048 px, carte 2400 × 1792).
- Sentier des brumes (chapitre 1) : `assets/deux_d/lieux/sentier_brumes/fond.webp` (1143 × 2048,
  zoom 2 : la peinture étroite remplit l'écran ; `zoom` de la carte, 1 par défaut).
- Refuge des Maîtres : `assets/deux_d/lieux/refuge_maitres/fond.webp` (2048 px, carte 2400 × 1792).
- Cour d'armes : `assets/deux_d/lieux/cour_armes/fond.webp` (2048 px, carte 2400 × 1792).
- École des Monts : `assets/deux_d/lieux/ecole_monts/fond.webp` (2048 px, plan 130 × 60 px/m, zoom 1,3 [D]).
- Cercle des Rois : `assets/deux_d/lieux/cercle_rois/fond.webp` (2048 px, plan 130 × 75 px/m, zoom 1,2 [D]).
- Forêt des brumes : `assets/deux_d/lieux/foret_brumes/fond.webp` (1143 × 2048, plan 49 × 37 px/m, zoom 2,3 [D]) ; postes des éclaireurs, des loups et du léopard replacés en px.
- Planches : `assets/deux_d/figures/kame.webp`, `alma.webp`, `fatou.webp`, `garde_essomba.webp`, `essomba.webp`, `ndoumbe.webp`, `awa.webp`, `yao.webp`, `koffi.webp`, `kouassi.webp` (1200 × 1920, cases 300 × 480).

Références des lieux : les images `docs/design/reference/PROLOGUE_*` (ouvertes depuis le dépôt
public dans un onglet, puis versées dans la bibliothèque du site). Une seule génération à la fois
pour tout le compte, et deux minutes de pause après chacune pour laisser la place aux autres fils.

Une même peinture sert plusieurs éclairages du récit : `eclairages.<eclairage>` de la carte
teinte la scène (CanvasModulate) [D].

## Bot et tests

- `tools/bot2d.sh <parcours>` (`data/deux_d/bot/`, défaut `prologue`) : le bot va de lui-même au
  déclencheur disponible le plus proche (chemin de [WalkGrid]), agit une fois par visite, lit,
  prend le premier choix ; il réussit quand le drapeau but est posé, puis relit la sauvegarde.
  Un lieu peut demander un passage écrit (`lieux.<id>` : `points` avec `attendre` et `agir`,
  `course`, `choix`), pour les passages discrets. En CI (job Bot).
- Passage discret : [StealthField2D] reprend la logique [Stealth] du 3D (`data/recit/discretion/`,
  en mètres) sur la carte peinte : gardes, regard au sol, SE CACHER, vu = repris, sortie.
- `tests/unit/deux_d/` : cartes (lecture, plan, replacements, murs, chemins) et, pour chaque carte,
  peinture présente, départ libre, déclencheurs atteignables, acteurs hors des murs.
- `tests/integration/deux_d/` : scène d'arrivée partagée, bouton contextuel, sauvegarde, voyage.
- Capture au ratio S24 : `xvfb-run -a godot --path . --rendering-driver opengl3 --resolution
  2340x1080 -s tools/capture/capture_2d.gd -- --depart=prologue [--lieu=grande_cour
  --drapeaux=recit.prologue_02 --heros=x,y]`.

## Où on en est

**Lot 1 (socle)** : tout ce qui précède ; les appartements de l'Aube peints et jouables jusqu'au
départ vers la grande cour (cache-cache du prologue). Un voyage vers un lieu sans carte 2D
s'arrête là, sauvegardé.

**Lot 2 (prologue, en cours)** : Kamé et Alma peints ; grande cour, salle du trône, couloir des
servantes, jardins, forêt du fleuve et portes des Veilleuses peints et jouables : le bot 2D joue
**tout le prologue** (prologue_09, départ vers le Sentier des brumes), couloir et forêt traversés sans être vu, combat des soldats de la porte gagné
(l'IA joue l'équipe) ; `prologue_couloir` et `prologue_foret` jouent chaque passage seul.

**Combat en 2D (lot 3, commencé)** : [EncounterField2D] (nœud « Rencontres » du lieu 2D, mêmes
`data/battle/placements/` que le 3D) lance le combat du récit ; [BattleScene] et sa logique, son
interface et ses tours d'attaque et de défense sont ceux du 3D, joués sur [BattleStage2D] :
corps peints debout (une image de la planche, vue de profil : alliés à droite, ennemis à
gauche), ombre au sol, caméra fixe de côté, et le lieu peint lui-même en fond (canevas 2D sous
la 3D), voilé. Kamé, les personnages du lieu et les commandes s'effacent le temps du combat.
Capture : `--combat=<groupe>` (capture_2d). **Ennemis visibles** ([GuardPosts2D]) : chaque
groupe posté (ni « sur_demande » ni battu) monte la garde à son terrain, figures peintes et
regard en éventail BRAISE au sol, avec le guet du 3D ([EncounterWatch]) : dans son dos sans être
vu → avantage, vu → combat (embuscade si Kamé tourne le dos) ; victoire : le poste disparaît,
fuite : répit (`repit` du guet, 4 s [D]). La portée ne suit pas encore le climat du lieu.
Reste : gestes peints (frappe, coup reçu, chute) au lieu des seuls bonds et éclats.
**Fonds de combat peints** (`fond_combat` de la carte : image 2048 px vue à hauteur des corps, caméra, regard, champ ; Higgsfield illimité, carte du lieu en référence) : jardins du fleuve (nuit), cour d'armes, forêt des brumes (jour ; la nuit, la teinte du lieu le bleuit). Ombre portée couchée en biais (pieds sur la ligne du corps). Profil « immobile » (poteau, mannequin) : frappe sans quitter sa place.

**Chapitre 1 (lot 4, jouable de bout en bout)** : sentier, refuge, cour d'armes, École des Monts,
Cercle des Rois et Forêt des brumes (jour et nuit) sont peints et jouables ; le bot 2D `chapitre1`
(en CI) joue tout le chapitre jusqu'au saut des sept ans : poteau, duels, trois groupes
d'éclaireurs, loups, léopard, la veine et le secret (`attendus`). Comme le bot 3D, il pare chaque
coup ennemi (`bot_defense` = parade : sans elle, le combat de la gorge était perdu à tous les coups).
Une arrivée est posée hors de portée de la porte qu'on vient de passer (test des cartes) ; une
carte teinte par moment de la journée (`moments.soir`, `moments.nuit`). Bot : `lieux.<id>.eviter`.
À suivre : portraits des dialogues avec l'humeur (demande de Kevin : Kamé à gauche, les autres à
droite), puis Sékou, Tidiane, loups et léopard peints (encore des silhouettes). Reporté : la forêt
du fleuve (prologue) garde ses bandes noires (zoom 1) tant que sa discrétion n'est pas reréglée.
Écran titre 2D (`Boot2D.show_title`, `TitleBackdrop2D`, `data/deux_d/titre.json`) : mêmes cartes que le 3D sur la salle du trône peinte ; nouvelle partie = intro peinte puis prologue ; le menu du royaume (`MenuLayer`, lieu 3D ou 2D) ramène au titre.

## Chapitre 2 (lot 5, en cours)

Lieux du récit : Sentier des brumes (matin), École, cour d'armes, Cercle des Rois, Forêt des
brumes (chasse libre) ont déjà leur carte (chapitre 1) ; **Crêtes, Forge du sommet et Passe
basse n'en ont pas**. Le bot 2D `chapitre2_monts` (en CI) joue le chapitre jusqu'au départ vers
les Crêtes : loups et sanglier du Sentier (points écrits jusqu'aux deux postes), « Montre-moi »,
Ramata ; `chapitre2` (pas encore en CI) jouera tout le chapitre dès que les trois cartes
existeront (but `chapitre2.fini`, `attendus` comme le bot 3D ; à l'École, `en_dernier` :
l'alerte de Sékou après la quête des apprentis et les trois indices de Tidiane).

**Peintures à générer** (Nano Banana Pro sur le site, illimité ; le connecteur Higgsfield
facture 2 crédits, donc rien n'a été lancé par l'agent). Joindre en référence la cible du lieu
(`docs/design/reference/CH2_*.webp`, DA et objets) et une peinture 2D existante pour la main
(`assets/deux_d/lieux/foret_brumes/fond.webp` pour les cartes en hauteur, `ecole_monts` pour la
Forge). Échelle demandée : un personnage de 1,7 m ≈ 110 px de haut sur la peinture (portes
≈ 140 px, sentier ≈ 3 personnages de large), pour des corps lisibles à l'écran. Ensuite :
`fond.webp` ≤ 2048 px, JSON (plan, murs, arrivée depuis `ecole_monts`, déclencheurs et postes
replacés en px), et ajouter le lieu au bot `chapitre2` puis `chapitre2` en CI.

Tronc commun (en tête de chaque prompt) : `Hand-painted HD 2D game map, Vanillaware style
(Odin Sphere, 13 Sentinels), same painter and palette as the reference map: soft gouache
brushwork, warm light, clean readable shapes. High three-quarter top-down view (about 60°),
orthographic feel, no perspective vanishing point, the whole playable ground visible, no
characters, no text, no UI. Objects at human scale: a 1.7 m person would be about 110 px tall
in this image; doorways about 140 px; the walkable path is about three people wide. West
African mountain culture of the Monts Voilés (thatched mud-brick huts, carved stelae with
faint turquoise glyphs, indigo and ochre pennants).`

| Lieu | Format | Composition (haut de l'image = nord) | À replacer ensuite (récit, mètres) |
|---|---|---|---|
| Crêtes (jour) | 9:16, 1143 × 2048 | `A narrow windswept stone ridge path climbing in an S from the bottom center (arrival) to a small summit plateau at the top with a low dry-stone wall and standing stones (duel ground, open and flat). Both sides fall away to a sea of white clouds. Mid-left: a rope bridge crossing a chasm to a rock needle with a small stele. Mid-right: a narrow ledge through wind-bent golden grass leading to a stone cairn with indigo and ochre ribbons and, above it, a big eagle nest on a rock spur. Lower right: a small lookout point over the clouds. Golden grass, lichen-covered grey rock, bright morning sky light.` | arrivée `cretes` (0 ; 28) en bas ; aigles_1 (−1 ; 6) sur l'arête, aigles_2 (4 ; −12) près du nid ; sommet (2,4 ; −22,4) et Ramata (0 ; −30,2) en haut ; cairn (8,2 ; −4,6) |
| Forge du sommet (jour, soir, feu) | 4:3, 2048 × 1536 | `A high mountain plateau. Top center: Ngando's forge yard on sooty ground: a tall conical stone-and-clay furnace (cold, unlit), an anvil on a tree stump, a leather bellows, a tool rack, a heap of charcoal, a thatched mud-brick house with an open shed. The path comes in at bottom center and reaches a crossroads in the middle. Two ravines branch off and go down toward the top-left and top-right corners, each with a small clearing and, at its far end, a little black pile of charcoal. Tall dry grass along the approach of the left ravine. Near the bottom-left, a short dead-end to an old charcoal pit. Clouds beyond the cliff edges.` | arrivée `forge` (0 ; 28) en bas ; charbons (−16 ; −19,4), (18,2 ; −22,8), (−12,4 ; 11,4) ; Ngando (−1 ; −24,2) et mannequins du Feu (0 ; −21) dans la cour ; sangliers (−13 ; −9) et (13,5 ; −10) dans les ravines |
| Passe basse (matin, soir) | 9:16, 1143 × 2048 | `A deep mountain defile seen from above, descending from the top (a wooden gate of the school, small huts, arrival) down to the bottom. High ochre cliffs on both sides, red grass and scree. The path winds down in an S with two widened clearings (hunters' posts) on the way. Right side: a narrow ledge through tall grass running behind the second clearing. Left middle: a short scree dead-end to an abandoned hide tent with a horned post and a stake barricade. Bottom: a round flat stone arena with low walls, a carved boundary stone beside it, and the green province plains far below in the haze.` | arrivée `passe` (0 ; −28) en haut ; chasseurs (−1 ; −8) et (3 ; 10) ; arène (2,8 ; 20,2), Tchami (0,6 ; 30,2), fin (0 ; 26) en bas ; berger à l'abri (−14,6 ; 1) ; borne (−5,9 ; 26,4) |

Reportés (cartes du chapitre 1, à reprendre par leur fil) : le Sentier n'est peint que de nuit
alors que le retour du chapitre 2 se joue au matin (teinte `moments.matin` ou seconde peinture) ;
loups et sanglier du Sentier sont encore des silhouettes.

## Valeurs par défaut [D]

Plan des appartements (170 × 120 px/m), de la grande cour (130 × 85 px/m), du couloir (130 × 70), de la salle du trône (120 × 50), des jardins (100 × 56) de la forêt (86 × 47 ; caché 16,2 s au fourré pour le bot) et des portes (90 × 50), positions des cachettes et des acteurs sur la peinture,
vitesses, caméra en diorama, case de [WalkGrid] 24 px, rayon du corps 20 px, 8 images/s de marche ; combat : caméra (0 ; 3 ; 6) vers (0 ; 0,8 ; 0), champ 42°, voile 45 %, ombre 1 × 0,42 m.

## Environnement vivant (règle de Kevin, 2026-12-14)

Chaque fois que c'est possible, le décor bouge. `Ambience2D` (et `AmbienceAir2D`) lit `data/deux_d/ambiances/<lieu>.json`, positions en px de la peinture ; `<lieu>_combat.json` anime le fond de combat. Tous les lieux peints et les trois fonds de combat ont leur fichier (`test_ambiance_2d.gd` refuse un lieu sans vie).

| Clé | Effet | Réglages |
|---|---|---|
| `eaux`, `cascades` | eau qui ondule et scintille ; chute, écume, ondes | polygone au ras de l'eau : il ne doit jamais toucher la berge |
| `flammes` | lueur, braises ; `feu` [demi-largeur, hauteur] : la flamme peinte danse | `position` = pied de la flamme ; arrêter la zone sous ce qui la coiffe (marmite) |
| `nuees` | la nuée déjà peinte coule, sans couture | `couleur` + `tolerance` : seuls ces pixels bougent (0,27 garde les sapins nets) ; `fondu` : rectangle où elle s'apaise si le polygone coupe en pleine nuée |
| `brumes` | nappe ajoutée qui dérive | `densite`, `vent` ; `masque` + `tolerance` : seulement sur la brume peinte, donc derrière rochers et murs |
| `souffles` | tissu (`plis` > 0) ou feuillage qui respire, immobile sur ses bords | `ampleur` 3 à 4 px |
| `lucioles` | lucioles ou poussières de lumière | `nombre`, `taille`, `couleur` |

Niveau bas : nuées, brumes et souffles coupés. Relire un lieu : filmer la peinture seule et regarder la différence entre deux images (les bords qui bougent à tort y sautent aux yeux). Reste : fluidité à mesurer sur le S24.

## Son des lieux (2026-12-14)

`PlaceSound2D` joue en 2D ce que `Place` joue en 3D : musique du lieu ou de sa région, ambiance (`AmbiencePlayer`), feux qui crépitent (chaque flamme `feu` de l'ambiance peinte), eaux et pas du héros. `data/deux_d/sons.json` donne le sol, le climat des lieux que le récit 3D laisse sans climat, et les eaux posées dans la peinture. Pas sur terre, herbe et bois : `tools/audio/pas_sols.py`. Limiteur à −1 dB sur la sortie (`default_bus_layout.tres`). Contrôler sans haut-parleur : `godot --write-movie son.avi --fixed-fps 30 … -- --bot=prologue`, puis mesurer la piste.

## Le décor répond aux personnages (2026-12-14)

`Reactions2D` : grains soulevés à chaque pas (terre, herbe), herbe peinte qui s'écarte (`grass_2d.gdshader`, coupée au niveau bas), brume qui s'ouvre puis se referme (`walker` de `mist_2d.gdshader`), corps éclairés par les flammes proches (`Ambience2D.light_at`) avec leur ombre couchée à l'opposé. Les flammes gardent leur couleur sous la teinte du moment (`Ambience2D.set_ambient`).

### Le fond de combat répond aux coups

`BattleEcho2D` (posé par `Ambience2D.attach_backdrop`) : chaque effet d'impact de `BattleFx2D` fouette
feuillages et tissus (`souffles`), ouvre la brume, ride l'eau, couche les flammes ; un coup lourd
décroche feuilles ou poussière (`chutes` de `data/deux_d/ambiances/<lieu>_combat.json` : zone, genre,
couleurs, taille, nombre) ; feu et foudre éclairent la peinture. La secousse de la caméra emporte le
fond (marge de 2 %, jamais de bord vide). Mouvements réduits : la lueur seulement. Forces [D].
`BattleStage2D` garde tous les corps dans l'écran (`EDGE`, `BODY_GAP`), de 16:9 à 20:9.

### Aides des premières minutes

`CoachLayer2D` : les aides du jeu 3D (`data/tutoriel/aides.json`, `docs/tech/premieres_minutes.md`) et
le sceau de sauvegarde, lus sur `Place2D`. `CoachLayer` ne lit le lieu que par ses méthodes du bas,
redéfinies ici. Caméra fixe en 2D : `TutorialCoach.drop_anchor("camera")` retire son aide.

### Météo

`Weather2D` : les conditions et réglages de la 3D (`PlaceClimate`, `SkyProfile`,
`data/climat/rendu.json`) dessinés sur la vue : pluie et ronds au sol, nappes de brume devant les
corps, fumée, grains du vent, lucioles, éclairs. L'éclair relève la teinte du lieu (`CanvasModulate`)
et celle des feux peints. La nuit du récit (`eclairage=nuit`) l'emporte sur le moment de la fiche 2D.
En combat : tout sauf les nappes (déjà sur le fond peint). Rien en intérieur ; niveau bas : ni nappe ni fumée.

### Foyer, récolte et trouvailles

`CampLayer2D` ouvre les écrans du foyer et de la forge (`docs/tech/artisanat.md`) ; `Pickups2D` pose
les points de `recolte` et `trouvailles` du lieu 3D : scintillement au sol et bouton PRENDRE. La carte
les replace en px (`recolte.<id>.position`, `trouvailles.<id>.position`) ; `test_acces_2d.gd` vérifie
qu'on les atteint.

### Murs : fidèles à la peinture

Un mur (`murs`, en pixels de la peinture) suit le pied de ce qui est peint : rocher, tronc, pot, socle
de brasero, rampe. On ne marche sur rien de solide, et aucun mur n'enferme une porte.
`test_acces_2d.gd` fait avancer le corps de Kamé depuis le départ de chaque lieu et vérifie qu'il
atteint chaque déclencheur et chaque poste ennemi (lieu neuf : l'ajouter à `PLACES`).

## Compagnons et animaux (2026-12-14)

`PartyFollowers2D` : l'équipe active marche sur les pas de Kamé (`FollowTrail`, réglages du jeu 3D) ; un acteur du récit avec `"suit": true` l'accompagne aussi. `Fauna2D` + `data/deux_d/faune.json` : vols d'oiseaux qui picorent et s'envolent à l'approche (`Flock2D`, `Bird2D`), papillons, phalènes autour des flammes, feuilles, pétales et poissons (`Drift2D`) ; jour et nuit. Tout est dessiné par le moteur, sans image ni crédit.

## Effets et textes du combat (2026-12-14)

- `BattleFx2D` (effets du `BattleStage2D`) : feu, poussière et projectiles **peints**, posés par transparence. L'addition de lumière du 3D donnait un disque jaune et des taches blanches.
- « flamme » d'une planche de combat (`figures.json`) : centre de la flamme peinte par geste ; les boules de feu en partent et aucune seconde flamme ne s'ajoute sur le corps.
- En combat, la réplique en marchant, l'objectif et le nom du lieu quittent l'écran ; l'objectif revient après. Hors combat, l'objectif attend que le nom du lieu s'efface.
- Faiblesses sur leur propre ligne ; compteur « Jusqu'à l'aube » masqué pendant les consignes de défense ; une plaque croisée par le bandeau du centre s'efface.

## Corps qui vivent à l'arrêt

`BodyLife2D` (shader `body_life_2d.gdshader`) : souffle (la tête et les épaules descendent depuis la
pose peinte, jamais au-dessus, pour ne pas sortir de la case) et clignement. Les yeux de chaque
planche sont relevés dans `data/deux_d/yeux.json` (px de la case, image à l'arrêt) : **une planche
neuve ou repeinte se relève**, `test_vie_2d.gd` le contrôle. En combat, `BattleBreath2D` soulève le
corps depuis les pieds. « Mouvements réduits » coupe le souffle et garde le clignement.

## Lumière selon le moment (2026-12-14)

`PlaceLight2D` éclaire un lieu au moment du récit, réglages dans `data/deux_d/lumiere.json` [D]. Chaque
lieu dit le moment que sa peinture montre déjà (`peint`) ; la teinte posée est le rapport entre les deux
lumières, ou une teinte choisie à la main (`teintes`). `eclairages` et `moments` de la carte l'emportent.
« Air » ajoute la lueur, le côté sombre et les ombres de nuages (coupées au niveau bas). Les corps ne sont
jamais éclaircis au-dessus de leur peinture. Un intérieur peint sous la lune (`lune`) change son bleu en
lumière du jour, porte et fenêtre comprises. Les lieux du prologue gardent leur seul éclairage, la nuit.

## Transitions et caméra de scène (2026-12-14)

- `Curtain2D` : trait d'encre qui couvre l'écran pendant que le combat se construit ; `BattleLoader2D`
  charge ses peintures d'avance.
- Un lieu se dessine quelques images sous le noir avant de s'ouvrir (`Boot2D`).
- `SceneCamera2D` cadre celui qui parle et le héros au-dessus du panneau. Au bas d'une carte, la caméra
  descend sous la peinture et une ombre cache le bord. `voix` de `figures.json` : la figure d'une voix
  anonyme (soldat).

## Visages des dialogues (2026-12-14)

`DialoguePortrait` montre le visage de celui qui parle dans un cadre posé sur le panneau (Kamé à gauche,
les autres à droite), en combat aussi. Les bustes viennent des planches peintes des personnages :
`tools/assets/portraits_2d.gd` et `portraits_2d.json` les découpent. Une voix du prologue ou des
chapitres 1 et 2 sans visage fait échouer `test_portraits_2d.gd`, sauf celles de `sans_visage`
(griot, Mère Aya, Ngando), à peindre. Une planche de six expressions se branche avec `planche: true`.
