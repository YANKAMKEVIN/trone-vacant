# Le lointain (voie C, lots C1 à C3)

Étude « face à Expedition 33 », voie C (l'exploration et les routes). Remarque de Kevin du
11 décembre : chaque lieu se lit comme un conteneur, sans profondeur au loin. Le lot C1 met un
lointain autour des lieux en plein air du chapitre 1 (Monts Voilés), sans toucher au praticable.

## Ce qu'on voit

- **Anneaux de silhouettes** autour du lieu, sans collision ni ombre : pins (trois rangs de
  triangles à deux pans, sous-bois plus sombre), contreforts, crêtes (l'anneau des sommets
  enneigés est remplacé par le panorama peint). Chaque
  silhouette est éclairée par la lumière du moment puis voilée vers la couleur du brouillard selon
  sa distance ; ses pieds se fondent dans la mer de nuages (brouillard de hauteur peint dans les
  sommets, fondu horizontal).
- **Mer de nuages** sous les lieux, qui suit la caméra : sous l'horizon, la vue ne tombe jamais
  dans le vide.
- **Relief commun à la région** : massifs (cloches) sur un fond bosselé ; chaque lieu a sa place
  dans la région (section `lointain` du lieu : `origine` [x, z], `altitude`, `cap_deg`), si bien
  que les mêmes crêtes reviennent au même endroit d'un lieu à l'autre.
- **Repère des Monts** (choix de Kevin du 11 décembre) : la Forge du sommet, un pic au nord-est,
  sa fumée le jour, sa lueur le soir et la nuit. Entre 3 et 14° au-dessus de l'horizon depuis
  chaque lieu (test), là où la caméra de jeu le voit sans lever les yeux.
- **L'École vue de loin** : bâtie comme le décor courant ([KitBuildings], textures de
  `ecole_monts`) sur son éperon, sans collision ; visible du Sentier et de la Forêt, cachée dans
  l'École, la cour d'armes et le Cercle des rois. Fenêtres allumées le soir et la nuit.
- **Panorama peint** à 360° derrière tout, sur un cylindre qui suit la caméra, teinté par le
  moment, fondu dans la brume en bas et dans le ciel en haut : pics enneigés au-dessus de la mer de
  nuages, visibles au-dessus des crêtes. Trois images Higgsfield (GPT Image 2.6, 21:9, en illimité,
  0 crédit) fondues bout à bout (raccords adoucis sur 256 px) puis coupées en trois morceaux de
  2048 × 768 (`assets/decor/lointain/`) ; le shader choisit le morceau selon l'angle. Bande de
  -4 à 42° [D]. Les quatre essais Kling (60 crédits) n'ont pas pu être téléchargés (hôte refusé
  par le réseau de la session) et ne servent pas.
- Les panneaux « nuages » plats de l'École et du Cercle des rois sont retirés.
- Le Sentier des brumes s'ouvre à l'est : la ravine « vallée » est élargie et plonge jusqu'au bord
  du lieu, et le belvédère donne enfin sur la vallée au lieu d'un talus (seul changement de tracé ;
  chemin, combats et bot inchangés).

## Bords naturels (lot C2)

- **Bord naturel** autour de chaque lieu en plein air qui a un lointain ([EdgeCollar] → [FarEdge]) :
  le sol déborde en une pente d'herbe irrégulière (texture `bord_sol` du lieu, sinon `sol` des
  bords de la région ; aiguilles de pin pour la Forêt), puis une falaise de roche plonge jusque
  dans la mer de nuages. Vu de haut, la cour d'armes, l'École et le Cercle des rois sont posés sur
  une crête au lieu d'un rectangle ; à hauteur de joueur, le bord se lit comme un à-pic. Sans
  collision : les bords invisibles du lieu retiennent toujours le joueur.
- **Lieux tracés** : le talus redescend de `chute` mètres sur les `retombee` derniers mètres avant
  le bord du terrain (`docs/tech/traces.md`), au lieu d'y finir en plateau.
- **Ouvertures** : la Forêt des brumes s'ouvre à l'est au belvédère (ravine « vallée » élargie
  jusqu'au bord, comme le Sentier) ; la cour, l'École et le Cercle voient le lointain par-dessus
  leurs murets.
- **Chapitre 2** (place posée pour la voie B, qui peint ces lieux) : Crêtes au nord à +118 m, le
  plus haut ; Forge du sommet sur son plateau (600, -880) à +84 m, sous le repère, qui ne s'y
  dessine pas de loin (`masque`) ; Passe basse au sud (40, 330) à -36 m, entre deux flancs, d'où
  l'École se voit au nord.
- Le repère est déplacé en (600, -900), sur un plateau ajouté au relief (il reste entre 10 et 12°
  au-dessus de l'horizon depuis chaque lieu du chapitre 1).

Reste : les lieux tracés gardent un plateau un peu rectangulaire vu de très haut (la texture du
terrain diffère de celle du bord) ; à revoir si Kevin le remarque, la caméra de jeu ne le montre pas.

## Arrivées et seuils (lot C3)

- **Plan d'arrivée** à la première venue dans un lieu en plein air ([ShotPlan] → [PlaceShots]) :
  la caméra part d'un point haut qui regarde le paysage (École et crêtes, vallée, forêt) et descend
  se poser derrière Kamé (3 à 3,5 s [D]). Drapeau `vu.<lieu>` dans la partie : une seule fois.
- **Plan de seuil** avant le fondu d'un voyage : la caméra quitte Kamé pour regarder là où l'on va
  (du Sentier, la porte de l'École ; de l'École, le Cercle au nord ou la Forêt en contrebas ; de la
  Forêt, l'École sur son éperon) en 2,2 s [D].
- Kamé attend, l'interface se cache, un toucher passe le plan. Jamais pour le bot, les tests, les
  captures ni avec « mouvements réduits ».
- Données : section `plans` du lieu, `arrivee` et `seuils.<lieu suivant>` (`depuis`, `vise` en
  coordonnées du lieu, `duree`). Capture : `tools/capture/capture_plans.gd`.
- L'éperon des bâtiments vus de loin a des flancs irréguliers éclairés d'un côté, un plateau
  d'herbe et un pied fondu dans la brume ; un lieu ne se voit jamais lui-même de loin.

## Rencontres de route et répliques en marchant (lot C4)

Chaque route entre deux villages a au moins deux moments où s'arrêter, et des répliques dites
en marchant, sans couper le pas. Tout le contenu est [D], à valider par Kevin (il ne touche pas
l'histoire : objets de soin et paroles de compagnons).

- **Répliques en marchant** : section `en_marchant` des déclencheurs du lieu (`id`, `dit`,
  `texte`, `x`/`z`, `rayon` 3 m [D], `si`). En passant dans le rayon, la ligne s'affiche en
  sous-titre au bas de l'écran (3,5 s + 0,045 s par caractère au-delà de 40 [D]), une seule fois
  (drapeau `dit.<id>`), et entre dans l'historique. [WalkingLines] (logique), [WalkingSubtitle]
  (affichage), branché dans [StoryDirector].
- **Moments de route** : déclencheurs ordinaires (`EXAMINER` / `PARLER`) dans des fichiers
  `data/recit/declencheurs/<lieu>.route.json`, scènes `route_*` (un baume ou un remède [D]).

| Route | Moments | Répliques |
|---|---|---|
| Sentier des brumes | stèle (toujours), berger au retour (ch. 2) | vallée, pont, murs (montée) ; éboulis, crêtes (retour) |
| Forêt des brumes | offrande (après le ch. 1), marchand (pendant le ch. 2) | silence, noir, souche, l'École qui flotte |
| Passe basse | berger à l'abri, borne au départ | parois, provinces |
| Crêtes | — | nuages, cairn |

Tests : `tests/unit/test_walking_lines.gd` (≥ 2 moments et ≥ 2 répliques par route, scènes
existantes, positions dans le lieu, modèles peints), `test_lointain.gd` (la réplique s'affiche
sans arrêter Kamé).

## Données et code

| Où | Quoi |
|---|---|
| `data/lointain/<region>.json` | relief, anneaux, voile, lumière, mer de nuages, repère, bâtiments vus de loin, panorama |
| `data/lieux/<id>.json` → `lointain` | place du lieu dans la région |
| `core/world/far_layout.gd` | [FarLayout] : relief, profils des anneaux, arbres, repère, bâtiments (logique pure) |
| `game/world/far_scenery.gd` | [FarScenery] : anneaux, mer, panorama, suivi de la caméra, couleurs du moment |
| `game/world/far_landmarks.gd` | [FarLandmarks] : pic, fumée, lueur, École |
| `game/world/far_panorama.gdshader` | bande peinte |
| `core/world/edge_collar.gd`, `game/world/far_edge.gd` | bord naturel : tour du lieu, anneaux, maillage (lot C2) |
| `core/world/shot_plan.gd`, `game/world/place_shots.gd` | plans d'arrivée et de seuil (lot C3) |
| `core/story/walking_lines.gd`, `game/story/walking_subtitle.gd`, `data/recit/declencheurs/*.route.json` | répliques en marchant et moments de route (lot C4) |
| `tools/capture/capture_lointain.gd`, `capture_plans.gd` | vues à la caméra de jeu (6 m derrière Kamé), plans de voyage |
| `tests/unit/test_far_layout.gd`, `test_edge_collar.gd`, `test_shot_plan.gd`, `tests/integration/test_lointain.gd` | critères des lots |

Ajouter le lointain à un lieu : une section `lointain` (origine, altitude, cap) ; à une région :
un fichier `data/lointain/<region>.json` (copier celui des Monts, régler relief et couleurs).

Réglages d'un seul lieu (`lointain.reglages`) : `voile`, `panorama`, `mer_nuages`, `repere`, `pied_brume`, `pics`, et
chaque entrée d'`anneaux` ou de `reperes_lieux` par son `id`. Détail et exemples : `decors-en-profondeur.md`.

## Coût

Environ 7 000 triangles opaques sans lumière et 41 appels de dessin (dont l'École), aucune ombre,
aucun calcul par image hormis le suivi de la caméra. Budget des trois niveaux tenu dans les six
lieux (test). La caméra suiveuse voit à 2 400 m quand le lieu a un lointain (80 m sinon).

## Valeurs [D]

Distances des anneaux (45, 190, 400, 760 m au-delà du bord), voile (portée 500 m, entre 0,15 et
0,68), mer de nuages à -52 m, place des lieux dans la région (École au centre, cour d'armes à
l'ouest, Cercle au nord à +10 m, Sentier au sud à -4 m, Forêt plus bas à -16 m), Forge du sommet
à 740 m au nord-est.

## À valider sur le S24

Depuis le Sentier : l'École en haut, les crêtes, la vallée au belvédère ; aucune vue sur un bord
vide ; 60 images/s au niveau haut ; plans d'arrivée et de seuil lisibles ; répliques en marchant
lisibles et pas gênantes, moments de route trouvables (contenu [D] à valider).
