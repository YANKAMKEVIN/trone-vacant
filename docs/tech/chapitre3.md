# Chapitre 3 : l'enfant de la Source (dossier 02)

Le chapitre 3 du dossier 02 (« Sika, chapitres 3 et 4 », v1 validé par Kevin le 9 décembre,
https://claude.ai/artifact/AH9JfHr6bPXtZs8Jqn5jTq) : Sika, 12 ans, chez les Veilleuses de la
Source. Le chapitre 4 (Sika à 19 ans) est construit par un autre fil sur ce socle.

## Le héros joué (lot 1)

- **Drapeau `heros`** (absent = Kamé, `"sika"`) : une scène passe à Sika avec
  `{"pose": {"heros": "sika"}}`, de préférence juste avant un voyage (le modèle change au
  chargement du lieu). [HeroSwitch] (`core/party/hero_switch.gd`) fait suivre l'équipe ; il est
  appelé à la construction de chaque lieu.
- **Une équipe par héros** (sauvegarde **v6**) : `party.chef` dit qui mène l'équipe de la
  partie ; l'équipe de l'autre héros (compagnons, sac, Cauris, expérience, rangs) attend dans
  `equipes`. La première fois, Sika part de son équipe de `data/partie/heros.json` (son bâton,
  deux baumes [D]). Témoin `tests/fixtures/save/v6.json` ; v5 → v6 donne l'équipe à Kamé.
- **Modèle** : `data/partie/heros.json` → `locomotion` (Sika : `data/player/locomotion_sika.json`,
  modèle `alma`, foulées mesurées par `tools/assets/mesurer_foulees.gd -- sika`).
- **Menu du royaume** : la plaque de Sika (`menu` de `heros.json`) : « Novice de la Source »,
  « Demi-clé, sous la tunique » [D]. Jamais « Alma » ni « Aube » (test).

## Sika et les siens en combat

`data/battle/combattants.json` : `sika` (figure et portrait d'`alma`, bâton, voies, Recueillement),
`ndeye` (14 ans, fronde [D] en attendant l'arc de ses 21 ans, « Pierre de veille » : frappe au
second rang), `tano` (pilon, lourd, « Coup de pilon »), `ahou` (Sœur Ahou, invitée, bâton ferré,
« Garde de la Source » : Bouclier sur tous les alliés). Chiffres [D], rencontre d'essai
`essai_source`.

**Voies fermées par l'histoire** : clé `voie.<voie>` dans `data/recit/deblocages.json`
(BattleRules.voie_key) ; une voie fermée est refusée (« Pas encore appris. ») et absente du menu
VOIES. Soin s'ouvre au fragment 1 (`deblocage.voie.soin`), Vision au fragment 2, Rempart au
fragment 3 (chapitre 4) ; la Foudre reste fermée jusqu'au chapitre 11. Le prologue garde son
combat (rien n'est fermé avant `prologue.fini`). Tests : `test_hero_switch`, `test_sika_voies`.

## Les lieux de la Source (lot 2, volumes neutres)

Six lieux sous le climat `source` (chapitre 3 : fin des pluies), rattachés à la région `source`
dans `data/monde/carte.json`. Objets et textures repris du prologue et du chapitre 1 en attendant
le lot peint (règle 10 : on y valide la mécanique, pas le rendu).

| Lieu | Ce que c'est | Rôle |
|---|---|---|
| `cour_novices` | terrasse : dortoir, salle commune, foyer (0, 3), terrain d'exercice, petit autel | hub ; portes vers le Bassin (nord), la Maison des soins (est), la Gorge (sud), le Chemin (sud-est), les Terrasses (ouest) |
| `maison_soins` | longue salle de nattes et de lampes | le calme (ét. 5), le vieux pèlerin |
| `bassin_source` | bassin rond (solide), bornes et piliers aux glyphes éteints | la clé (ét. 2), les grandes scènes avec Mère Aya |
| `terrasses_source` | trois paliers en gradins, ruches (tracé) | cueillette et quêtes courtes (surtout ch. 4) |
| `gorge_echos` | défilé qui descend de 6 m (tracé) : trouée des chiens, fougères, grotte de la cascade, passerelle de bambou, belvédère sur Kossa, clairière du fond | aventure, le premier Soin (ét. 4) |
| `chemin_pelerins` | sentier de 8 m de dénivelé, trois autels, belvédère, pont emporté vers Kossa (tracé) | les chercheurs (ét. 6) ; la route du départ (ch. 4) |

Les Portes sont le lieu du prologue `portes_veilleuses`. Vérifier un tracé :
`godot --headless --path . -s tools/traces/verifier.gd -- gorge_echos` ; captures :
`xvfb-run godot --path . --rendering-driver opengl3 -s tools/capture/capture_chapitre3.gd`.

## Lieux peints (lot B2, avec Kossa du chapitre 4)

Neuf lieux, à comparer aux images cibles `docs/design/reference/CH3_*.webp` et `CH4_*.webp` :

| Lieu | Sols et murs | Pièces (`assets/decor/chapitre3/`, `chapitre4/`) |
|---|---|---|
| Cour des novices | terre ocre, murs ivoire, falaise moussue | autel d'offrandes, trois frangipaniers, lampe à huile |
| Maison des soins | murs ivoire | deux étagères de remèdes, lampe à huile |
| Bassin de la Source | dalles moussues, roche moussue | bassin sacré, quatre pierres à glyphes, autel, frangipaniers, fougères |
| Terrasses | herbe, terre ocre | trois ruches de paille, frangipaniers, pierre à glyphes |
| Gorge aux échos | herbe sombre, roche moussue | fougères, pierre à glyphes au belvédère |
| Chemin des pèlerins | herbe, dalles moussues | trois autels, pont emporté, tour de guet, frangipaniers |
| Kossa | herbe, boue, rizières | cinq cases sur pilotis, jarres, filets, passerelles sur les rizières |
| Digue de Kossa | roseaux, boue | pirogue, tour de guet, filets |
| Chambre d'Aya | terre, murs ivoire | coffre indigo |

**Étalonnage** : le bloc `climat.etalonnage` d'un lieu retouche la lumière de sa région
([PlaceClimate.calibrated] : clé `tous`, puis celle du moment ; le `brouillard` se fusionne champ
par champ ; ignoré si `--climat` change la région). Production : images (cibles, objets,
textures) de l'illimité Higgsfield (0 crédit) ; modèles TRELLIS sur Kaggle (gratuit, MIT,
`tools/image3d/kaggle/lancer.sh`, carnet propre au lot) ; `tools/assets/objets_chapitres3_4.sh`,
`tools/assets/textures_chapitres3_4.py`. Sources dans les fichiers du projet,
`trone-vacant/b2/` (cibles, objets, textures, objets_3d).

[D] : teintes (mur d8ccb4, terre de la cour b0906c, dalles du chemin a8a088, boue a89480,
rizière 7fa088, roseaux a8a078) ; étalonnage par lieu (brume 0,006 à 0,014, ciels plus bleus,
ambiance plus sombre à Kossa et sur la digue) ; frangipaniers 4,2 à 4,9 m ; bassin sacré 0,8 m de
haut, eau réduite à 4,4 m ; cases sur pilotis 3,8 à 4 m (collision à 55 %) ; tours de guet 6 m.

### Lieu témoin : le Bassin (relief, densité, lumière)

Le Bassin sert de témoin pour rapprocher un lieu de sa cible sans crédit :
- **relief** : une falaise moussue en rochers du kit (8 à 13 m) qui ferme le fond et les côtés ;
- **eau vive** : une cascade de 10,5 m dans le fond ([Waterfalls], section `cascades` : un ruban
  d'eau dans le shader, de la bruine en particules masquée au niveau bas) ;
- **densité** : 72 fougères en semis ([SceneryScatter], section `semis` : un seul appel de dessin
  par modèle, fougère allégée `chapitre3/fougere_semis.glb` à ~1 100 triangles, masquée au niveau
  bas), mousse au sol (zones `herbe`) ;
- **lumière** : trois rayons dorés (`light_shafts`) et l'étalonnage du lieu.

[D] : brume 0,009 d8e0b8, ciel 7fa0a0 / c8d4b0, ambiance 5e6a58 ; dalles b4ac94 à 2,4 m.
Recette étendue (Kevin : « beaucoup mieux ») : falaise au nord de la cour, cascade de 11,5 m
dans la gorge, fougères en semis dans la cour, les terrasses, la gorge, le chemin et Kossa,
roseaux (fougère teintée d8d090) sur la digue. Les plantes sont enfoncées d'un huitième de leur
hauteur pour que leur motte ne flotte pas sur les pentes [D].

### Eau vive, relief et fleurs

Ce qui manquait encore pour rejoindre les images cibles, sans crédit :
- **eau vive** ([RunningWater], `game/world/running_water.gd` ; géométrie pure [WaterRibbon]) :
  section `ruisseaux` (ruban qui suit une courbe de l'amont vers l'aval ; un point sans hauteur
  prend le sol visible, fond des ravins compris, plus `niveau` ; l'eau ne remonte jamais vers
  l'aval) et section `nappes` (rectangle d'eau posée). Shader `running_water.gdshader` : rides qui
  suivent le courant, reflet, écume des rives et filets d'écume (selon `vitesse` et `ecume`), ronds
  de pluie (`pluie`, et la météo du moment : une averse les allume partout). Un appel de dessin par
  ligne, sans texture ni lecture de l'écran ; décor seul, sans collision ;
- **relief** : murets d'enceinte de la cour (ouverts aux portes), murets de soutènement au bord
  des paliers des terrasses, rochers dans le lit de la ravine ; ravine de la gorge élargie
  (3,6 → 5 m) ; talus de la digue négatif (le marais est sous l'eau, la digue émerge) ;
- **végétation** : buisson fleuri, deux touffes de fleurs et herbe verte (Quaternius CC0, lot 4 de
  `tools/assets/nature_quaternius.py`) en semis : terrasses fleuries, bords de la cour, gorge,
  chemin, pousses de riz dans les rizières de Kossa, roseaux (herbe haute) dans le marais.

| Lieu | Eau | Relief, végétation |
|---|---|---|
| Cour | ruisseau au pied de la falaise, bordé de pierre, dalle à la porte du Bassin | murets d'enceinte, buissons fleuris, fleurs au sud |
| Bassin | filet de la vasque au bassin sacré | — |
| Terrasses | rigole le long de l'allée, du palier haut au bas | 13 murets de soutènement, massifs de fleurs, herbe verte |
| Gorge | torrent au fond de la ravine (sous la passerelle), rivière de la vallée | ravine élargie, rochers dans le lit, herbe, fleurs |
| Chemin | torrent boueux sous le pont emporté, rivière de la vallée | herbe verte, fleurs |
| Kossa | quatre rizières noyées, canal sous les passerelles, plaine inondée autour du village | pousses de riz |
| Digue | marais des deux côtés, fleuve en crue au pied de la brèche | roseaux dans l'eau |

[D] : couleurs de l'eau (claire 6aa69a à 8ec4bc, fond 1c3e3a à 2e6460 ; boue a08c6a / 9a8a6c),
vitesses 0,35 m/s (canaux de Kossa) à 2,8 m/s (torrent du chemin), rizières à 55 % d'opacité,
marais à -0,47 m (sous la piste la plus basse, -0,4), talus de la digue -1,1 m, ronds de pluie =
gouttes de la météo / 900. Captures : `tools/capture/capture_eau_vive.gd` (cadrages des images
cibles et vues de haut).

## Le chapitre jouable (lot 3)

`--depart=chapitre3` lance le chapitre depuis le rêve ; `tools/bot.sh chapitre3 --depart=chapitre3`
le joue de bout en bout (CI). Étapes (`ch3.etape`) :

| Étape | Lieu | Scène | Ce qui s'y joue |
|---|---|---|---|
| `reve` | Cour | `ch3_01_reve` | le rêve (lucioles), Ndèye (allégeance 10) |
| `bassin` | Bassin | `ch3_02_cle` | Mère Aya et la demi-clé, Sika parle |
| `exercice` | Cour | `ch3_03_exercice` | duels contre Ndèye et Tano, Sika et Ndèye contre Sœur Ahou (entraînement) |
| `gorge` | Gorge | `ch3_04_gorge`, `ch3_04_soin` | chiens et singes sur le sentier ; au fond, la meute, Ndèye tombe, **fragment 1 → Soin** ; revenir (+3) ou attendre ; la meute revient |
| `calme` | Maison des soins | `ch3_05_calme` | Sœur Néné, le Recueillement ; le pèlerin (partager : `trace.compassion`) |
| `chercheurs` → `fouille` | Chemin, Cour | `ch3_06_chemin`, `_soldats`, `_retour`, `_fouille` | les soldats sur le Chemin ; la Cour fouillée en discrétion (`data/recit/discretion/cour_novices.json`, cachettes A et B) |
| `fouille` | Cour | `ch3_06_autel` | **fragment 2 → Vision** ; se montrer (+4, combat plus dur) ou rester cachée ; Owona |
| `mensonge` → `fin` | Cour | `ch3_07_mensonge` | le mensonge de Mère Aya ; carton, Sika au niveau 7, `chapitre3.fini` |

**Moteur ajouté** : événement `reve` (calque `StoryDream`, lucioles, voix du fragment ;
`fragment: n` pose `fragment.<n>`) ; événement `niveau` (PartyProgress.raise_to, gain fixe d'une
ellipse) ; coup préparé des ennemis (`cycle` : `{tous, technique}`, joué par l'IA à chaque N-ième
tour) que Vision révèle (« Prépare : … dans N tours ») ; clé `verrous` des rencontres (voies
fermées dans la simulation) ; niveaux visés 7 (chapitre 3) et 12 (chapitre 4).

**Combats** (`ch3_*`, simulés sur 200 combats) : Ndèye 84 %, Tano 67 %, Sœur Ahou 28 %
(entraînement), chiens 100 %, singes 96 %, meute 100 %, meute et meneur 94 %, Owona 94 %,
Owona quand Sika s'est montrée 71 %.

**[D] du lot 3** : répliques hors dossier provisoires (gestes entre parenthèses) ; habillage du
rêve (fond bleu nuit, lucioles, 2,6 s par ligne) ; 9 combats au lieu de la douzaine du dossier ;
les singes ne volent pas encore d'objet ; « Chien sauvage », « Meneur de la meute », « Chercheur
de la Lance », « Owona, le Traqueur » et leurs chiffres ; Owona a le corps du capitaine d'Essomba
en attendant son modèle ; titre du chapitre « L'enfant de la Source » ; textes des Chroniques.
Tests : `test_chapitre3` (intégration), `test_chapter3_story`, `test_chapter3_battle`.

## Quêtes d'habitants facultatives [D]

Ajoutées le 11 décembre pour la durée de jeu, hors dossier 02 (répliques, récompenses et personnages
provisoires, à relire avec Kevin) ; l'histoire principale n'y touche pas. Ouvertes après l'exercice
et fermées à l'arrivée sur le Chemin (`ch3_06_chemin`). Données : scènes `ch3_q_*`, déclencheurs
ajoutés aux lieux, drapeaux `quete.<id>` (`en_cours` → étape → `finie`), lignes des Chroniques.

| Quête | Donneur | Tâche | Récompense |
|---|---|---|---|
| L'eau du porteur | le porteur d'eau, père de Tano (Cour) | rapporter la jarre vide de la Maison des soins | 30 Cauris |
| Les ruches des Terrasses | la Veilleuse des Terrasses | enfumer le rucher du haut | 2 baumes |
| Les fougères de Sœur Néné | Sœur Néné, après la veille | cueillir des fougères dans la Gorge | 1 remède, 1 baume |

Le bot `chapitre3` les joue toutes (Terrasses avant la Gorge ; jarre, porteur et fougères après la
veille). Test : `tests/unit/test_village_quests.gd`.

## Combats et coins facultatifs [D]

Ajoutés le 11 décembre pour la durée de jeu, sans toucher à l'histoire (`data/battle/placements/chemin_pelerins.json`,
visibles à l'aller vers les soldats comme au retour) :

| Coin | Lieu | Groupe | Trouvaille |
|---|---|---|---|
| La source cachée (fausse route neuve, depuis l'autel du haut) | Chemin des pèlerins | `ch3_source_chiens` : chien meneur, deux chiens | 1 remède |
| Le belvédère (replat neuf) | Chemin des pèlerins | `ch3_belvedere_singes` : un chien, deux singes | sel de réveil (déjà là) |

Simulation : 95 % et 99 % de victoires (visé 75 à 100 %). Le bot `chapitre3` les livre tous les
deux. Test : `tests/integration/test_coins_facultatifs.gd`.
