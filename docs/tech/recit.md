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

## Bot

Un parcours (`data/bot/<parcours>.json`) liste `agir` (déclencheurs à activer quand le bouton les
offre) et `choix` (options à prendre, dans l'ordre). Le bot lit chaque réplique avec les mêmes
écrans que le joueur et échoue si un déclencheur n'a pas été joué.

## Tests

`test_story_runner.gd` (déroulé, choix, sauts, objectif, journal, validation),
`test_story_widgets_logic.gd` (texte qui s'écrit, validation des choix, bouton contextuel,
pagination), `test_story_data.gd` (toutes les données du récit), `test_story_director.gd`
(écrans dans la salle), bot `salle_du_trone`. Captures : `tools/capture/capture_recit.gd`.

## Pas encore là

Voix (marque « voix », ElevenLabs), rêves et visions, bouton PASSER des cinématiques, nom du lieu à
l'arrivée, Chroniques (le journal du menu du royaume). Ils viendront avec les scènes qui en ont
besoin.
