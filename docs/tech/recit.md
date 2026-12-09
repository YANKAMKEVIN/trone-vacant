# Récit : dialogues, choix, cinématiques (phase 2, lot 1 du prologue)

Le récit est **en données** (`data/recit/`) et sa logique est **pure** (`core/story/`), testable
sans écran. La mise en scène (`game/story/`) applique la bible UI/UX.

## Écrire une scène

`data/recit/scenes/<id>.json` : `{"id", "lieu", "une_fois", "etapes": [...]}`. Une étape a une
clé principale :

| Étape | Effet |
|---|---|
| `{"dit": "alma", "texte": "…"}` | réplique ; le locuteur doit exister dans `personnages.json` |
| `{"choix": [{"texte", "engage", "pose", "aller"}], "serment": false}` | 2 ou 3 cartes ; `pose` écrit des drapeaux, `aller` saute à une étiquette |
| `{"pose": {"drapeau": valeur}}` | drapeaux d'histoire (sauvegardés avec la partie) |
| `{"aller": "x", "si": "condition"}` / `{"etiquette": "x"}` | saut, conditionnel ou non |
| `{"objectif": "…"}` | bannière OBJECTIF (4 s) ; gardé dans le drapeau `objectif` |
| `{"notification": "…", "ton": "info\|progres\|perte"}` | bannière fine (2,5 s), après le dialogue |
| `{"cinematique": true}` | bandes de cinéma 2,35:1 (400 ms) |
| `{"attendre": 0.6}` | pause |
| `{"evenement": "nom"}` | crochet pour la mise en scène du lieu ; la scène attend `StoryDirector.resume()` |
| `{"fin": true}` | fin |

Condition : `drapeau`, `!drapeau`, `drapeau=valeur`. Une scène `une_fois` pose `recit.<id>` à
la fin et ne se rejoue plus. Chaque fin de scène sauvegarde (`Place.flag_set`).

## Déclencher une scène

`data/recit/declencheurs/<lieu>.json` : `{"id", "position": [x, z], "rayon", "verbe", "recit",
"si", "auto"}`. Sans `auto`, le **bouton contextuel** (168 px, bas droite) s'offre quand Kamé est
à moins de 1,5 m + `rayon` et regarde l'élément (60° de part et d'autre [D]) ; le verbe vient de
la bible (PARLER, EXAMINER, PRENDRE, OUVRIR, MONTER, SE CACHER). Avec `auto`, la scène part en
entrant dans le rayon. Départ direct : `--recit=<scène>`.

## Ce que fait la mise en scène ([StoryDirector])

Panneau NUIT en bas (70 %, 64 px du bord), nom gravé + chevron, texte à 45 car./s, trois lignes
par page, › turquoise qui pulse ; toucher achève puis avance ; appui long 0,6 s = historique des
10 dernières répliques. Choix à droite au-dessus du panneau : premier toucher allume, second
valide ; hors serment, le premier suffit après 300 ms. Pendant une scène : joystick et bouton
contextuel cachés, Kamé arrêté, caméra en plan sur l'épaule (`dialogue` de `camera.json`),
bannières en attente.

## Prologue (lot 2) : lieux, voyages, discrétion

Le prologue se joue d'un bout à l'autre en volumes neutres (`--depart=prologue`) : neuf scènes,
sept lieux (`data/lieux/` : appartements de l'Aube, grande cour, salle du trône, couloir des
servantes, jardins du fleuve, forêt, portes des Veilleuses). Drapeaux : `prologue.en_cours`,
`prologue.manche` (cache-cache), `prologue.main` (choix de la scène 7), `prologue.fini`.

- **Arrivée** : à chaque entrée dans un lieu, son nom (Marcellus 64 en haut à gauche, 2,5 s,
  fondu de 0,6 s) puis la première scène `arrivee` disponible.
- **Voyage** : l'étape `{"lieu", "eclairage", "position", "orientation"}` finit la scène ; le jeu
  fond au noir, pose le lieu sous son éclairage (`eclairages.<fete|nuit|aube>` du lieu remplace
  ses clés ; drapeau `eclairage`), sauvegarde, rouvre.
- **Discrétion** (`data/recit/discretion/<lieu>.json`, [Patrol], [Stealth], [StealthField]) :
  gardes en ronde, cône de vue tracé au sol (BRAISE), cachettes au bouton SE CACHER, bouger = sortir.
  Vu : bannière, retour au départ, rondes du début. La sortie pose son drapeau ; un déclencheur
  `auto` y lance la scène suivante.
- **Événements** : `titre` affiche le titre du jeu ; `combat` ([StoryBattle]) lance sur place le
  groupe `groupe` du lieu (`data/battle/placements/<lieu>.json`, [EncounterField]) et reprend la
  scène à la fin ; `moments` donne une réplique à un moment écrit du combat (l'étincelle d'Alma),
  affichée 1,8 s pendant que le combat attend.
- **Personnages** : un déclencheur `pnj` pose un volume temporaire (capsule et collision) en
  attendant les modèles du fil des personnages 3D.

## Bot

Un parcours sur plusieurs lieux a des `etapes` (une par visite, `attendre_voyage` quand une
scène emmène au lieu suivant) ; un point peut être `{"position", "attendre"}` (pause, caché ou
devant un déclencheur). `tools/bot.sh prologue` joue tout le prologue (en CI). Un parcours (`data/bot/<parcours>.json`) liste `agir` (déclencheurs à activer quand le bouton les
offre) et `choix` (options à prendre, dans l'ordre). Le bot lit chaque réplique avec les mêmes
écrans que le joueur et échoue si un déclencheur n'a pas été joué.

## Tests

`test_story_runner.gd` (déroulé, choix, sauts, objectif, journal, validation),
`test_story_widgets_logic.gd` (texte qui s'écrit, validation des choix, bouton contextuel,
pagination), `test_story_data.gd` (toutes les données du récit), `test_story_director.gd`
(écrans dans la salle), `test_stealth.gd` (rondes, cachettes, et les deux passages se font comme
prévu), `test_prologue.gd` (arrivée, voyage, cour, titre, couloir), bots `salle_du_trone` et `prologue`. Captures : `tools/capture/capture_recit.gd`.

## Pas encore là

Voix (marque « voix », ElevenLabs), rêves et visions, bouton PASSER des cinématiques, Chroniques (le journal du menu du royaume). Ils viendront avec les scènes qui en ont
besoin.
