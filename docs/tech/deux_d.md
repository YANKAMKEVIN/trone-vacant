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
transparent. Ancre d'identité : les fiches `PERSO_01_JUMEAUX` (face, dos, profil). Sans planche,
une silhouette neutre (validation technique seulement, règle 10).

## Fabrication des images

Higgsfield **illimité sur le site** (Nano Banana Pro, 0 crédit), dans le Chrome de Kevin, une
génération à la fois (deux places pour tout le compte). Les images se récupèrent par l'historique
du connecteur (`show_generations`, lien brut). Les références (fiches de personnage) passent par
la bibliothèque du site.

- Appartements de l'Aube : `assets/deux_d/lieux/appartements_aube/fond.webp` (2048 px).

## Bot et tests

- `tools/bot2d.sh <parcours>` (`data/deux_d/bot/`) : le bot va de lui-même au déclencheur
  disponible le plus proche (chemin de [WalkGrid]), agit, lit, prend le premier choix ; il réussit
  quand le drapeau but est posé, puis relit la sauvegarde. En CI (job Bot).
- `tests/unit/deux_d/` : cartes (lecture, plan, replacements, murs, chemins) et, pour chaque carte,
  peinture présente, départ libre, déclencheurs atteignables, acteurs hors des murs.
- `tests/integration/deux_d/` : scène d'arrivée partagée, bouton contextuel, sauvegarde, voyage.
- Capture au ratio S24 : `xvfb-run -a godot --path . --rendering-driver opengl3 --resolution
  2340x1080 -s tools/capture/capture_2d.gd -- --depart=prologue`.

## Où on en est

**Lot 1 (socle)** : tout ce qui précède ; les appartements de l'Aube peints et jouables jusqu'au
départ vers la grande cour (cache-cache du prologue). Un voyage vers un lieu sans carte 2D
s'arrête là, sauvegardé.

À suivre : Kamé et Alma enfants peints ; les six autres lieux du prologue (grande cour, salle du
trône, couloir des servantes, jardins, forêt, portes) et son combat en 2D ; puis le chapitre 1.
Écran titre 2D et intro à brancher (aujourd'hui : partie neuve directe, ou on reprend).

## Valeurs par défaut [D]

Plan des appartements (170 × 120 px/m), positions des cachettes et des acteurs sur la peinture,
vitesses, caméra en diorama, case de [WalkGrid] 24 px, rayon du corps 20 px, 8 images/s de marche.
