# Faune ambiante (lot F1)

_12 décembre 2026. Chantier n° 10 de `docs/design/a-voir-apres.md` : « les animaux s'entendent
mais ne se voient pas »._

Les lieux en plein air ont maintenant des bêtes visibles, qui vivent dans le décor et réagissent
à Kamé. Elles n'ont **aucune collision** et **aucun effet** sur le jeu, le guet ou le bot :
c'est du décor vivant. Seule trace : une bête ou un oiseau aperçu à 25 m s'inscrit au bestiaire
(`docs/tech/bestiaire.md`).

## Ce qu'on voit

| Genre | Ce que c'est | Réaction à Kamé | Corps |
|---|---|---|---|
| `bete` | bêtes au sol ou dans l'eau (béliers, sangliers, singes, varan, crocodile, hippopotames) | pâturent (pauses, petits pas) ; fuient au galop, se calment, reviennent ; une bête d'eau **plonge** et remonte quand Kamé est loin | modèle animé du bestiaire du combat (repos, marche, course) |
| `vol` | rapaces qui planent en cercle, calaos et hérons qui traversent, chauves-souris qui volettent | aucune (dans le ciel), penchés dans leurs virages | modèle ailé du bestiaire |
| `volee` | petits oiseaux posés en groupe (tisserins, choucas, aigrettes, pigeons, tourterelles) | s'envolent ensemble, tournent au-dessus du lieu, se posent à l'endroit le plus éloigné de Kamé | volume provisoire (MultiMesh, ailes qui battent) |
| `nuee` | papillons, libellules (près de l'eau), lucioles (la nuit) | s'écartent quand il passe | volume provisoire (MultiMesh) |
| `poissons` | ombres sous la surface des eaux | filent ; un saut de loin en loin, à intervalle fixe | volume provisoire (MultiMesh) |

## Données : `data/monde/faune.json`

- `especes` : chaque espèce, son genre et ses réglages (taille, distance de fuite, vitesses,
  trajet, hauteur, couleurs…).
- `regions` : qui vit dans chaque région, avec `moments` (jour/nuit), `milieux` (seulement dans
  ces milieux du climat) et `sauf_meteo` (la pluie chasse les papillons ; les lucioles du climat
  ne sont pas doublées).
- `lieux` : ajouts lieu par lieu (les hippopotames du gué, les béliers des bergeries) ou `false`.
  Un lieu peut aussi porter `"faune": false` dans ses propres données.
- `niveaux` : plafond par genre et par niveau de graphismes, et ombres portées (haut seulement).

Règle : **une bête que le lieu montre déjà en ennemi** (groupe posté par `EncounterField`) n'y
est pas reprise en faune, pour que le joueur ne confonde jamais un décor et une menace (les
singes de la lisière pendant le chapitre 8, les hippopotames du gué au chapitre 9). Les
prédateurs (hyène, lycaon, chacal, loup, léopard, chien sauvage) ne sont jamais en faune.

## Code

- `core/world/fauna_catalog.gd` — choix des groupes (région, milieu, moment, météo, niveau,
  ennemis du lieu), graine FNV-1a de l'identifiant du lieu : même lieu, même faune.
- `core/world/fauna_spots.gd` — endroits : au sol dans une bande autour du bord praticable
  (bêtes : 2 à 9 m hors du chemin ; petits vols : sur le chemin et ses bords), pente ≤ 0,55,
  loin de l'arrivée, hors de l'eau ; dans l'eau assez profonde (sol visible sous la surface).
- `core/world/fauna_mind.gd` (bête), `core/world/flock_mind.gd` (petits vols),
  `core/world/fauna_paths.gd` (trajets dans le ciel, insectes, poissons) — logique pure.
- `game/world/fauna/` — `FaunaLayer` (posé par `Place` après les rencontres), `FaunaBeast`,
  `FaunaFlier`, `BirdFlock`, `InsectSwarm`, `FishSchool`, `FaunaMeshes` et trois petits shaders.

## Perf (S21, niveau moyen)

Au plus 4 bêtes du bestiaire (12 000 triangles chacune, souvent moins), 2 oiseaux en vol
(4 000 à 7 000), 2 petits vols, 2 nuées et 3 bancs de poissons en MultiMesh (un appel de dessin
chacun, quelques centaines de triangles). Aucune ombre portée de la faune au moyen et au bas.
Une bête à plus de 55 m de Kamé n'est plus animée. Test : `tests/integration/test_fauna.gd`
(≤ 60 000 triangles au moyen, sans collision ni ombre) ; le budget de chaque lieu reste vérifié
par les tests des chapitres.

## Valeurs par défaut [D]

Tous les chiffres de `faune.json` ; pause de pâture 2,5 à 7 s, fuite bornée à 9 m de chez elle
(×1,2), calme 5 s ; plongée à 0,8 par seconde, remontée après 4 s sans Kamé à moins de 1,5 fois
la distance de fuite ; petits vols : montée 1,6 s, cercle de 7 m à 8 m de haut pendant 9 s ;
poissons en reflets clairs à 1,2 cm au-dessus de l'eau (lisibles sur une eau sombre et sous la brume), saut de 0,45 m en 0,8 s. Choix des espèces par région [D]
(à valider par Kevin).

Planche (bergeries, gué, Mbanda, lisière de nuit, aigle) : `docs/tech/captures/faune_f1.jpg`
(`tools/capture/capture_faune.gd`, rendu logiciel).

## Voix de la faune (lot F3, 14 décembre)

Les bêtes visibles donnent de la voix, en 3D depuis leur corps (on entend d'où vient le cri, et
l'oiseau qui passe emporte le sien). **Aucun nouveau son** : seulement des fichiers déjà dans le
jeu (ponctuels de l'ambiance du climat, deux bruitages du combat).

| Espèce | Ce qu'on entend | Son |
|---|---|---|
| aigle, milan | un cri de loin en loin en planant (portée 60 et 55 m) | `rapace` (milan un peu plus aigu) |
| héron | un cri de loin en loin | `grues`, un peu plus grave |
| singe | un cri de loin en loin, et quand il détale | `singes` |
| hippopotame | un grognement de loin en loin (jamais sous l'eau), un plouf quand il plonge et quand il remonte | `hippopotame`, `eau` du combat, grave |
| crocodile | un plouf quand il plonge | `eau` du combat |
| tisserins, tourterelles | un chant posé, de loin en loin ; un froissement d'ailes à l'envol | `oiseau_matin`, `esquive` du combat aigu |
| pigeons, choucas, aigrettes | le froissement d'ailes à l'envol | `esquive` du combat |
| poissons | un petit plouf quand le sauteur retombe (portée 18 m) | `eau` du combat, aigu |

Muets faute de son juste dans le jeu : bélier, sanglier, varan, calao, chauve-souris, insectes.
Un ponctuel de l'ambiance dont le fichier est porté par une bête visible du lieu n'est plus joué
« de nulle part » (`AmbiencePlayer.carried`) : aux bergeries, le rapace crie depuis l'aigle.

- Données : `data/monde/faune_voix.json` (sons, gestes permis par genre, voix par espèce),
  contrôlées par `tools/check_data_faune.py` (espèce connue, geste permis, fichier présent).
- Logique pure : `core/world/fauna_calls.gd` ([FaunaCalls]) décide qui parle et quand, sans
  hasard ; les gestes viennent des changements d'état des têtes ([FaunaMind], [FlockMind]) et des
  sauts retombés des poissons.
- Lecture : `game/world/fauna/fauna_voices.gd` ([FaunaVoices]), deux lecteurs 3D réutilisés.
- Perf : au plus **2 voix à la fois**, 2,5 s de silence entre deux, aucune voix au-delà de la
  portée (40 m par défaut) ; un geste qui tombe pendant une autre voix se perd (jamais en
  retard). Coût négligeable sur le S21 (deux lecteurs, sept petits fichiers déjà importés).
- Tests : `tests/unit/test_fauna_calls.gd`, `tests/integration/test_fauna.gd` (envol entendu
  aux bergeries, plongée de l'hippopotame au gué, rapace retiré de l'ambiance).
- [D] : tous les chiffres de `faune_voix.json` (intervalles, volumes, hauteurs, portées), le
  choix des sons par espèce. **À écouter sur le S24** avec le prochain lot joué.

## Suite

- **Lot F2 (modèles)** : remplacer les volumes provisoires et compléter le bestiaire paisible
  par TRELLIS sur Kaggle (gratuit) : antilopes et gazelles (savanes), zébus et chèvres (hautes
  terres, villages), pintades, aigrettes et tisserins posés, poissons, papillons. Les oiseaux
  du bestiaire n'ont que des clips en vol : un clip « posé » pour les hérons au bord de l'eau.
- Voix propres aux muets (bélier, sanglier, calao, zébu, pintade…) : à générer quand Kevin
  donnera son accord pour une génération payante (prix annoncé avant).
