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
  **Reprise à chaque étape clé** : après *chaque* sauvegarde réussie (drapeau, voyage, trouvaille), il
  relit le disque et exige l'état identique ([SaveCheck], avant et après reconstruction) ; le compte
  figure dans `BOT RÉUSSI` (« n sauvegardes relues »).
  Un lieu peut demander un passage écrit (`lieux.<id>` : `points` avec `attendre` et `agir`,
  `course`, `choix`), pour les passages discrets. En CI (job Bot).
- Passage discret : [StealthField2D] reprend la logique [Stealth] du 3D (`data/recit/discretion/`,
  en mètres) sur la carte peinte : gardes, regard au sol, SE CACHER, vu = repris, sortie.
- `tests/unit/deux_d/` : cartes (lecture, plan, replacements, murs, chemins) et, pour chaque carte,
  peinture présente, départ libre, déclencheurs atteignables, acteurs hors des murs.
- `tests/integration/deux_d/` : scène d'arrivée partagée, bouton contextuel, sauvegarde, voyage ;
  `test_reprise_2d.gd` : arrière-plan puis retour (ou arrêt de l'appli) au milieu d'un dialogue et
  d'un combat, rencontre ou lieu absent des données = message clair, partie intacte.
- `tests/unit/test_save_migration_chain.gd` : chaque témoin `tests/fixtures/save/vN.json` monte à la
  version courante, se réécrit et se relit à l'identique, contenu abîmé ou mal typé toléré.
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
droite), puis Sékou, Tidiane, loups et léopard peints (encore des silhouettes).
Écran titre 2D (`Boot2D.show_title`, `TitleBackdrop2D`, `data/deux_d/titre.json`) : mêmes cartes que le 3D sur la salle du trône peinte ; nouvelle partie = intro peinte puis prologue ; le menu du royaume (`MenuLayer`, lieu 3D ou 2D) ramène au titre.

## Chapitre 3 (lot 7)

Gorge aux échos (1143 × 2048, plan 33 px/m, zoom 2,1), Chemin des pèlerins (idem ; sert aussi au siège du chapitre 4 : `siege`, `ewane`, `ndeye_siege`) et Terrasses de la Source (idem). Chaque lieu : `fond.webp`, `tools/art/cartes/<lieu>.json` → `carte_murs.py --ecrire`, `verifie_carte.py`, ambiance (eaux, brumes, souffles), entrée dans `sons.json` et dans `PLACES`. Les trouvailles du lieu 3D sont replacées en px (`trouvailles.<id>.position`) : sans cela le bot échoue (« aucun chemin vers trouvaille_… »).

## Chapitre 2 (lot 6)

Les huit lieux sont peints : Sentier des brumes, École, cour d'armes, Cercle des Rois, Forêt des brumes (chapitre 1), puis **Crêtes** (1143 × 2048, plan 65 × 33 px/m, zoom 2,1), **Forge du sommet** (2400 × 1792 d'après une peinture de 2048, plan 130 × 35, zoom 1,3) et **Passe basse** (1143 × 2048, plan 65 × 33). Le bot 2D `chapitre2` (en CI) joue le chapitre entier jusqu'au départ vers la Cour des novices (`chapitre2.fini`).

Fabrication d'une carte : peinture (prompt de tronc commun + composition du lieu, cible `docs/design/reference/CH2_*.webp` en référence) ; zones praticables et pieds des objets solides dans `tools/art/cartes/<lieu>.json` ; `python3 tools/art/carte_murs.py <lieu> --ecrire` produit `murs` (polygones sans trou, îlots reliés au bord par une fente de 2 px) et `--apercu image.png` montre le solide en rouge ; `python3 tools/art/verifie_carte.py <lieu>` dit si le corps atteint chaque déclencheur, poste et acteur. Déclencheurs, acteurs et postes sont replacés en px dans le JSON du lieu ; le plan fixe l'échelle des corps et l'arrivée d'un voyage.

Reporté : le Sentier n'est peint que de nuit alors que le retour du chapitre 2 se joue au matin ; loups et sanglier du Sentier sont encore des silhouettes ; fonds de combat peints des trois lieux.

## Chapitres 4 et 5 (fil « chapitres 4 et 5 », terminé)

Lieux peints et jouables : **Kossa** (2400 × 1792, fromager dont la canopée est une couche devant Kamé, `z` 5) et **le marais de la digue** (1143 × 2048, postes des varans et du grand varan en px). Chambre d'Aya (nuit, 2400 × 1792, corps à 0,65 [D]). Gorge, Chemin et Cour sont ceux du chapitre 3 (positions 2D du retour, du siège, de `soldats_kossa`, `soir` et `tombeau` ajoutées). Chapitre 5 : col des Vents, Kélenga, piste, camp, falaises du Vent, abords, Grand Grenier, toit de la tour ; Bassin de la Source et Maison des soins pour le chapitre 3.

**Fonds de combat** : un fond peint par lieu à combats (`fond_combat` du lieu, `assets/deux_d/combat/<lieu>.webp`, `data/deux_d/ambiances/<lieu>_combat.json`), fabriqué par `tools/art/fond_combat.py <lieu> <image> [--brume RRGGBB] [--flamme x,y,r]…` (sol plat et stable, personne dans le vide). **Bots** : `chapitre4`, `chapitre5_justice`, `chapitre5_pardon` (`data/deux_d/bot/`), en CI ; clé `position` du parcours pour un départ propre au repère 2D ; `tools/art/trace_bot.py` calcule les `points` (chemin libre, en mètres) vers un poste. Les quêtes d'habitants de Kossa sont laissées par le bot du chapitre 4.

Outils : `tools/art/carte_marche.py` fabrique les `murs` d'une carte à partir de zones de marche dessinées à la main (`tools/art/marche/<lieu>.json`, coordonnées lues sur l'aperçu quadrillé `--grille`) : des rectangles fusionnés, sans polygone creux. `tools/art/verifie_acces.py data/deux_d/lieux/<lieu>.json` rejoue sans Godot le test d'accès (corps de 20 px depuis le départ jusqu'à chaque déclencheur, poste et acteur). Les murs suivent ce qui se marche : piste, place, planches ; eau, rizières, roseaux et huttes sont interdits.

Valeurs [D] : plan de Kossa 70 × 45 px/m, zoom 1,4 ; plan du marais 47 × 32 px/m, zoom 2.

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

L'**état de terrain** d'un lieu se voit ([TerrainMark2D], `data/deux_d/terrains.json`, mêmes
conditions qu'en 3D) : Pénombre en voile sombre, crue en nappe d'eau (bandes par lieu, et bas du
fond de combat). Une carte `"interieur": true` n'a pas de météo, même si la 3D l'ouvre au ciel. Une
réplique toute entre parenthèses ([StageDirection]) n'a ni nom ni visage.

## Transitions et caméra de scène (2026-12-14)

- `Curtain2D` : trait d'encre qui couvre l'écran pendant que le combat se construit ; `BattleLoader2D`
  charge ses peintures d'avance.
- Un lieu se dessine quelques images sous le noir avant de s'ouvrir (`Boot2D`).
- `SceneCamera2D` cadre celui qui parle et le héros au-dessus du panneau. Au bas d'une carte, la caméra
  descend sous la peinture et une ombre cache le bord. `voix` de `figures.json` : la figure d'une voix
  anonyme (soldat).

- **Kélenga** (chapitre 5, village d'arrivée) : peinture 4:3, baobab du conseil en couche `canopee` (devant Kamé), sorties nord (col), est (piste), ouest (falaises), sud (abords). z du plan 3D retourné : le col est au nord de l'écran [D]. Murs : `tools/art/marche/kelenga.json`.

## Visages des dialogues (2026-12-14)

`DialoguePortrait` montre le visage de celui qui parle dans un cadre posé sur le panneau (Kamé à gauche,
les autres à droite), en combat aussi. Les bustes viennent des planches peintes des personnages :
`tools/assets/portraits_2d.gd` et `portraits_2d.json` les découpent. Une voix du prologue ou des
chapitres 1 et 2 sans visage fait échouer `test_portraits_2d.gd`, sauf celles de `sans_visage`
(griot, Mère Aya, Ngando), à peindre. Une planche de six expressions se branche avec `planche: true`.

## Identité des personnages (2026-12-14)

Kevin a refusé le premier Kamé adulte peint (« ce n'est pas kamé du tout ») : la planche venait d'une
ancienne planche 2D, jamais comparée au modèle 3D. Règle : **la référence d'une planche est le modèle
3D officiel**, rendu par `tools/assets/fiche_3d.py` (face, profil, dos, tête), jamais une autre
planche 2D. Avant l'entrée dans le jeu, on pose 2D et 3D côte à côte, puis on inscrit le personnage
dans `data/deux_d/identite.json` (`conforme` ou `a_refaire`). `test_figures_identite_2d.gd` refuse
une planche non comparée.

## Planches des personnages du chapitre 2 et des compagnons (2026-12-14)

Faits (Higgsfield en illimité, 0 crédit) : `tidiane_adulte` (lance), `ela` (couteau), `boue` (fronde), marche et gestes.
À faire, dans l'ordre : Kamé adulte (lance, sabre, masse, puis marche), `eleve_ecole`, `tchami`, `chasseur_archer`,
`chasseur_pieges`, `chasseur_bouclier`, `aigle_cretes`, `alma_adulte` (bâton), `nafi` (fronde), `abena` (marteau).
Ndèye, Coumba, Ekwalla, Tamo et Yandé n'ont pas de modèle 3D : look de `docs/design/looks-provisoires.md`, à montrer à
Kevin avant la planche. Références : `tools/capture/fiche_2d.gd --perso=<id>` (vue de face seulement : les textures 3D
sont noires dans le dos, sauf `alma_adulte`).

**Marche** : image 1:1, 5 colonnes (debout, puis le cycle) × 3 rangées (face, profil gauche, dos), fond blanc, avec la
planche d'Éla en modèle de poses. `tools/assets/monter_planche.py` (recette `planches_2d/<x>.json`, droite en miroir) puis
`nettoyer_planche.py --trous --fins`, yeux dans `yeux.json`.

**Gestes de combat** : image 16:9, deux rangées de trois (garde, élan, frappe ; parade, touché, victoire), corps tourné à
droite, **fond magenta uni** (#FF00FF ; vert #00FF00 pour une tenue violette) : sur gris ou blanc, l'acier et le linge
clair se percent. Référence : le corps seul sur blanc (face, profil, dos), jamais une planche de même disposition (il en
reste des fantômes). `bande_gestes.py` détoure, `planche_combat.py --lignes=2` range trois gestes par ligne et deux lignes
par côté (champ `lignes` de `figures.json`, `CombatPoses2D`) : corps de 420 px même avec une lance.

En combat comme en exploration, la figure suit l'âge du héros (`CharacterAge`).

**Cour des novices** (2400 × 1792 d'après une peinture de 2048, plan 85 × 60 px/m, zoom 1,3) : hub du chapitre 3, peint et jouable (portail du Bassin, autel, terrain d'exercice, maison de soins, foyer, arche de la Gorge, porte du Chemin, chemin des Terrasses). Carte `tools/art/cartes/cour_novices.json`, ambiance (vapeur, braises, feuillages). Fond de combat peint `assets/deux_d/combat/cour_novices.webp` (arène stable, feu et vapeur animés). Bassin de la Source et Maison des soins : autre fil.

**Bot 2D du chapitre 3** (`data/deux_d/bot/chapitre3.json`, en CI, ≈ 210 s) : la Cour sert de carrefour, `eviter_tant_que` ordonne ses portes (soins à l'étape du calme, Gorge avant, Chemin après), `points_si` ne joue la traversée discrète (cachée à la jarre, course à l'autel, `discretion` de la carte) qu'à l'étape de la fouille ; `choix: [1]` prend l'autel qui épargne la Cour. Quêtes d'habitants laissées.

## Chapitres 6 et 7 (fil « 6 et 7 », en cours)

Fonds de combat des chapitres 6 et 7 : treize images de Codex (≈ 1820 × 860, recadrées à 2048 × 869 par `fond_combat.py` après un recadrage haut 60 % / bas 40 %), brume au sol et flammes sur les lanternes et fourneaux [D].

Second lot (rizières, Grand Puits, colonne du puits, piste des scories, mines de la Pente, crête des Paratonnerres, Grand Fourneau, chambre de foudre) : peintures générées par Codex sur le Mac de Kevin (son coupé), 941 × 1672 ou 1448 × 1086 puis agrandies à la taille des cartes (même méthode, mêmes plans). Dans la peinture des mines de la Pente le village est au sud et la mine au nord, à l'inverse de la 3D : arrivée et porte de Sombe en bas, porte de la mine profonde et éboulement en haut, posés en px. `tools/art/pose_histoire.py <lieu>` pose sur la carte les déclencheurs et acteurs que les parts du récit (`<lieu>.chN.json`) placent sans position propre, et écarte les arrivées des portes (miroir de `test_cartes_2d.gd`) ; il est à relancer après un changement de carte.

Peintures 9:16 (1143 × 2048, plan 32 px/m, zoom 2) pour l'îlot des Pêcheurs, le chenal des Roseaux, les puits éteints et le cœur du Fourneau ; 4:3 (2400 × 1792 d'après une peinture de 2048, plan 60 × 45, zoom 1,4) pour Mbanda, Sombe et la mine profonde. Prompt de tronc commun : « Hand-painted 2D game environment, top-down three-quarter view looking down at about 55 degrees, Vanillaware-style painterly HD illustration… » + composition du lieu + « No characters, no animals, no text ». Higgsfield n'accepte que **deux générations illimitées à la fois pour tout le compte** (message « You can generate 2 unlimited image generations at a time ») : on relance quand une place se libère ; vérifier que l'interrupteur « Unlimited » est vert avant de cliquer (sinon 2 crédits partent).

Les murs sont tracés à la main sur l'aperçu quadrillé (`carte_marche.py --grille`), en polygones de marche (routes en bandes épaisses) moins des obstacles ; `verifie_acces.py` dit tout de suite si un déclencheur, un poste ou une trouvaille est hors d'atteinte. Les cartes de nuit ont `moments: {}` (la peinture est déjà de nuit).

## Chapitres 8 et 9 (fil « 8 et 9 », en cours)

Les 21 lieux (forêt des Racines : lisière, ekok, couvert, camp rebelle, vieux fromager, ravin rouge, montée, bois sacré, clairière d'armes, lisière brûlée ; Grand Fleuve : piste du limon, itondo, mangrove, îles basses, gué des hippopotames, île des palétuviers, salines, péage de la pointe, tour de la chaîne, salle du péage, vannes) sont peints (Codex sur le Mac de Kevin, 4:3 ou 9:16) et jouables.
- Cartes : `python3 tools/art/nouveau_lieu.py <lieu> [--grille | --apercu x.jpg]` lit `brut/ch89/<lieu>.png` (hors dépôt) et le tracé à la main `tools/art/lieux89/<lieu>.json` (polygones marchables lus sur la grille), écrit `fond.webp` (≤ 400 Ko) et `data/deux_d/lieux/<lieu>.json` ; vérifié par `tools/art/verifie_acces.py`. [D] : 43 × 27 px par mètre, zoom 2.
- Ambiances : `python3 tools/art/ambiances89.py` (brumes, souffles, lucioles, eaux, feux, cascades). Sons et lumière : `sons.json` / `lumiere.json` ([D], moment peint choisi d'après l'image).
- Accès testés : `PLACES_CH89` dans `test_acces_2d.gd`.
- Fonds de combat : 18 peintures (Codex) en bandeau 2048 × 869 comme les autres (`tools/art/fond_combat.py <lieu> brut/combat89/<lieu>.png --bande 0.24 --brume RRGGBB`, puis `recompresse.py`) ; les nuits sont déjà peintes de nuit.
- Bots : `chapitre8_bois` et `chapitre9` (Briser) en CI ; `tools/art/bot89_ch8.py` / `bot89_ch9.py` calculent les points (R = 20 px, comme le héros) ; les postes de combat injoignables ont été ramenés dans la zone atteignable.
- Budget : l'appli 2D a son propre plafond (`assets_2d_max_mb` = 200 Mo, `data/perf/budget.json`) ; `assets_max_mb` (400 Mo) ne compte plus que le 3D, puisque l'APK 3D exclut `assets/deux_d`.

## Chapitres 10 et 11 (fil « 10 et 11 »)

Les 13 lieux (Hautes Terres : sentier des falaises, Mbéhla, vallée, bergeries, falaises des Aigles, Pierre du serment, crêtes des feux, fort du col, tour du Feu-signal, tour de Mvondo ; le gué : rive est, rive ouest, gué des Deux Rives) sont peints (Higgsfield, site, Nano Banana Pro, illimité, 0 crédit) et jouables.
- Cartes : `LOT=1011 python3 tools/art/nouveau_lieu.py <lieu> [--grille | --apercu x.jpg]` lit `brut/ch1011/<lieu>.png` (hors dépôt) et `tools/art/lieux1011/<lieu>.json` (polygones marchables lus sur la grille ; `place` pose à la main déclencheurs, trouvailles, récolte et postes en px de la peinture). Il lit aussi les déclencheurs du chapitre 12 (`<lieu>.ch12.json`). Puis `tools/art/recale1011.py <lieu>` écarte des murs ce qui les frôle, et `verifie_acces.py` **et** `verifie_grille.py` (miroir de `WalkGrid` : cases de 24 px, corps à cinq points) disent ce que le héros ou le bot ne rejoint pas : un passage de moins de ~70 px se ferme pour le bot même si le test d'accès passe. [D] : 43 × 27 px par mètre, zoom 2.
- Ambiances : `python3 tools/art/ambiances1011.py <lieu>…`. Sons et lumière : `sons.json` / `lumiere.json` ([D]). Accès testés : `PLACES_CH1011` dans `test_acces_2d.gd`.
- Fonds de combat : 21:9 générés sur le site (« battle arena backdrop », sol plat dans les deux tiers du bas), posés par `tools/art/fond_combat.py <lieu> brut/combat1011/<lieu>.png --brume RRGGBB --chute genre` (le 21:9 de 3168 × 1344 donne tout de suite le bandeau 2048 × 869). La tour de Mvondo (intérieur, sans combat) n'en a pas.
- Bots : `chapitre10` (Hospitalité, ~800 s de jeu) et `chapitre11` en CI ; `tools/art/bot1011.py` écrit les points (R = 20 px) à travers les postes de combat et les `eviter_tant_que` qui ordonnent les quêtes (couplets de Bilong, feux à éteindre, lettres d'Ayissi).
- Planches de marche brutes (Codex, 5 × 3, `tools/art/brut_figures/<id>_marche.webp`, à découper avec une recette `tools/assets/planches_2d/`) : frère Tamo, collecteur du clan, capitaine Ngambi (d'après les fiches 3 vues), Tamo, Ayissi, Mvondo, Bilong, veuve (aspects [D]).
- Personnages : planches de marche peintes (Codex, `tools/art/brut_figures/`, recettes `tools/assets/planches_2d/`) pour Tamo, Ayissi, Mvondo, Bilong, une veuve, le frère de Tamo, le collecteur du clan et Ngambi (figure `ngambi`, femme [D] ; le modèle `capitaine_essomba` est un homme, peint d'après sa fiche), messager, réfugié et geôlier [D]. Aspect [D] de Tamo, Ayissi (un peu jeune), Mvondo, Bilong, veuve, Ngambi. Clignement : Tamo, Ayissi, Mvondo, Bilong sans (yeux non relevés). Bélier, lycaon et chacal : carte et six gestes de combat peints (Higgsfield, 0 crédit, d'après les rendus de leurs modèles 3D ; recettes `tools/assets/planches_2d/<id>_combat.json`, `bande_gestes.py` puis `planche_combat.py --hauteur=250`). Marche peinte aussi pour Nanga (homme âgé, tunique ocre, d après sa fiche 3D), Tchakounté, Kalla et Tano (19 ans, costaud) d après leurs fiches 3D et le porte-brandon (d'après sa fiche), yeux non relevés. Gestes de combat peints (Codex, fond magenta ; vert pour le Grand Aigle) pour Tamo (`tamo_baton`), le collecteur (`collecteur_clan_baton`), Ngambi (`ngambi_sabre`, femme ; le combat utilise encore la figure `capitaine_essomba`, homme, car `figure` est partagé avec la 3D) et le Grand Aigle d'ardoise. Colosse de fer et treuil de la chaîne peints d'après leurs fiches 3D (rendues avec `fiche_3d.py`), carte et six gestes. Restent : serpent des racines, héron, anguille (autre fil).


## Chapitre 14 (fil « chapitre 14 », 15/12)

Quatre lieux peints (Higgsfield illimité depuis le Chrome de Kevin, 0 crédit, Nano Banana, 4:3, une image à la fois : le site refuse une troisième génération) : **plaine du siège** (2400 × 1792 → 2048 × 1529, plan [D] 36 × 20 px/m, zoom 2,4 ; camp de l'Aube en bas, murs et pont-levis au nord, Modou replacé en px sur le pont), **brèche du mur sud** (32 × 22, zoom 2,2 ; la rue monte par la brèche, les torches sont des murs), **porte du fleuve** (30 × 22, zoom 2,3 ; plate-forme et passerelle vers l'est) et **antichambre du trône** (60 × 26, zoom 2,0 ; tapis et colonnes). Même chaîne que les chapitres 8 et 9 : `LOT=14 python3 tools/art/nouveau_lieu.py <lieu> --grille | --apercu x.jpg` (peinture dans `brut/ch14/<lieu>.png`, hors dépôt ; polygones de marche dans `tools/art/lieux14/<lieu>.json` ; `LOT=14`), `verifie_acces.py`, ambiances `tools/art/ambiances14.py`, sons et lumière `tools/art/ajoute_lieu14.py` (ajoute une ligne sans reformater les fichiers). Accès testés : `PLACES_CH14` de `test_acces_2d.gd`.

Fonds de combat peints (21:9, `fond_combat.py --bande 0`) : plaine, brèche, porte du fleuve et **salle du trône** (le duel d'Essomba, qui se jouait sur le lieu même). L'antichambre n'a aucun combat.

**Conseil de guerre et bataille en 2D** : `ArmyLayer` ne demandait qu'un lieu avec `state` et `story` ; il s'attache maintenant aussi à `Place2D` (`army`). Le bot 2D lit `lieux.<id>.armee` (« unité:place » au conseil, « couloir:ordre » à la bataille) et valide le conseil.

Bots : `chapitre14_plaine` (`--depart=chapitre14_plaine`, après le conseil : bataille de la plaine, Modou, brèche, porte du fleuve, jonction, 185 s) et `chapitre14_breche` (73 s), tous deux en CI. Le départ complet `chapitre14` passe par le camp de l'Aube (lieu du fil des chapitres 12 et 13) : à ajouter quand il est peint (`lieux.camp_aube.armee: ["kossa:camp"]`). Restent : planches d'Ebongué, de Ngono et du capitaine d'Essomba (Bakary rallié), sans peinture.
## Chapitres 12 et 13 (fil « 12 et 13 »)

- Sept lieux peints (Higgsfield, site, 0 crédit) : camp de l'Aube, faubourg des teinturiers, toits d'Ekondo, geôles du palais, appartements de Ngono, couloir sans lune, chambre scellée. Spécifications `tools/art/lieux89/<lieu>.json` (murs dessinés à la main, `manuel`), construction `tools/art/nouveau_lieu.py`, déclencheurs `pose_histoire.py` (aussi relancé sur neuf lieux existants pour leurs déclencheurs ch12 à ch14), accès `verifie_acces.py` (`PLACES_CH1213` dans `test_acces_2d.gd`).
- Ambiances, sons, lumière : `python3 tools/art/ambiances1213.py [lieu…]` (insère les lignes sans reformater `sons.json` / `lumiere.json`). Valeurs [D].
- Discrétion : toits d'Ekondo, jardins du fleuve, couloir sans lune ; rondes en mètres du récit, seules cachettes, départ et sortie en px (`extra.discretion`).
- Fonds de combat : camp, faubourg, toits, geôles, couloir, salle du trône (`tools/art/fond_combat.py`, bandeau 2048 × 869). À refaire après un nouveau `nouveau_lieu.py` (la clé `fond_combat` du lieu est réécrite).
- Voyage par la carte : `JourneyLayer2D` (table de la carte du chapitre 12 en 2D, même écran `JourneyScreen` qu'en 3D) ; le bot choisit `route.destinations[i]`.
- Bots : `chapitre12` (depuis `chapitre12_camp`) et `chapitre13`, écrits par `tools/art/bot1213.py` (points seulement pour les lieux discrets ; ailleurs le bot va au déclencheur le plus proche, `eviter_tant_que` impose l'ordre des quêtes). En CI.
- Reste : figures d'`issa` et de `fille_sage_femme` (silhouette neutre en attendant), bannières animées du camp (peintes, fixes).

## Chapitres 12 à 14, fin (fil « 12 à 14 », 16/12)

Bots 2D joués pour de vrai et en CI : `chapitre12`, `chapitre13`, `chapitre14` (conseil au camp de l'Aube, `lieux.camp_aube.armee: ["kossa:camp"]`, jusqu'à la fin du prix fort) et `chapitre14_palais`, `chapitre14_palais_couronnement`, `chapitre14_palais_exil` (départs directs, mêmes attendus que les bots 3D). Le palais réutilise grande cour, antichambre et salle du trône (fond de combat du duel) : aucun lieu neuf. `CampLayer2D` laisse la scène à `JourneyLayer2D` sur l'événement `carte` (elle la reprenait aussitôt). `Figure2D.is_masked` : une figure sans planche et marquée `masque` n'est pas dessinée (Ebongué, Ngono, Issa, la fille de la sage-femme) ; un acteur de ces chapitres sans planche ni masque fait échouer `test_figures_painted_2d.gd`. Contrôle visuel : `tools/qa/qa_parcours.gd --bot=<parcours>` puis relire `build/qa/<parcours>/`.

Planches de marche d'Ebongué, de Ngono, d'Issa et de la fille de la sage-femme : générées par Kling (image-à-image, gabarit = planche de Nafi, 5 poses × face/profil/dos), puis montées par `monter_planche.py` et nettoyées (`nettoyer_planche.py --trous`). `masquees` (`figures.json`) cache un personnage sans planche au lieu d'un bloc bleu ; il est vide aujourd'hui.

## Éclair d'un moment écrit

`data/deux_d/eclairs.json` (clé : identifiant du moment de `rencontres.json` → `script`) fait jaillir un éclair d'une personne hors de l'équipe ([StrayBolt2D]) : elle paraît derrière les alliés après sa réplique, la foudre part de ses mains vers la cible (`cibles: tous` : chaque ennemi encore là), et des arcs courent sur les corps touchés ([ParalysisArcs2D]). Premier usage : l'éclair involontaire d'Alma au combat des jardins (prologue).
