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
Écran titre 2D et intro à brancher (aujourd'hui : partie neuve directe, ou on reprend).

## Valeurs par défaut [D]

Plan des appartements (170 × 120 px/m), de la grande cour (130 × 85 px/m), du couloir (130 × 70), de la salle du trône (120 × 50), des jardins (100 × 56) de la forêt (86 × 47 ; caché 16,2 s au fourré pour le bot) et des portes (90 × 50), positions des cachettes et des acteurs sur la peinture,
vitesses, caméra en diorama, case de [WalkGrid] 24 px, rayon du corps 20 px, 8 images/s de marche ; combat : caméra (0 ; 3 ; 6) vers (0 ; 0,8 ; 0), champ 42°, voile 45 %, ombre 1 × 0,42 m.
