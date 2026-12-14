# Climat et milieux

Application de « Climats et milieux » v1, validé par Kevin le 9 décembre
(https://claude.ai/artifact/S8tsZVZQJewVazMvqmH3oH) : un climat par province, un milieu par
lieu, cinq familles d'effets (lumière et ciel, son, déplacement, ressources, combat), jamais une
punition, jamais au hasard.

## Architecture

| Couche | Fichiers | Rôle |
|---|---|---|
| Données | `data/climat/regions.json` | dix régions : saison de chaque chapitre, palette, lumière, météo et ambiance des quatre moments, ressources, milieux (zones, intérieur, feu proche, état propre) |
| Données | `data/climat/etats.json` | les onze états de terrain en combat et leurs nombres |
| Données | `data/climat/deplacement.json` | zones de déplacement (vitesse, course, guet) et effet de la météo sur le guet |
| Logique | `core/climate/` | [ClimateCatalog], [ClimateClock] (moments, « Attendre »), [ClimateResolver] (région + lieu + moment + chapitre + drapeaux → conditions), [ClimateMovement] (vitesse, course, guet), [BattleTerrain] (l'état dans le combat) |
| Données | `data/climat/rendu.json` | rendu en plein air : course du soleil, effet de chaque météo à l'écran (famille, quantité, couleur, assombrissement, brouillard), ce que garde chaque niveau de graphismes |
| Logique | `core/climate/sky_profile.gd`, `place_climate.gd` | [SkyProfile] (conditions + niveau → ciel, soleil, brouillard, effets) ; [PlaceClimate] (bloc `climat` d'un lieu, `--climat=`) |
| Scène | `game/world/climate_sky.gd`, `climate_weather.gd` | [ClimateSky] : ciel procédural, soleil ou lune, brouillard de profondeur et de hauteur, éclairs ; [ClimateWeather] : pluie, nappes, volutes, grains, lucioles autour de Kamé |
| Combat | `core/battle/` | `Battle.set_terrain()` avant `start()` ; crochets neutres sans état dans le résolveur, les effets et le ciblage |

## Décisions de Kevin (9 décembre)

- Les moments (Matin, Jour, Soir, Nuit) sont fixés par l'histoire ; « Attendre » au foyer passe
  au suivant. Pas d'horloge en temps réel.
- Récolte légère : quelques points PRENDRE par lieu, qui reviennent après un repos ; remèdes et
  torches au foyer, rangs d'arme à la forge (lot à venir).
- Onze états de terrain ; la Brume sans jet de précision (tirs −25 %, pas de tir sur le second
  rang sauf cible connue, Voilé une action de plus).
- Calendrier : partie II sur environ un an ; chapitre 3 en fin des pluies ; épilogue sous les
  premières pluies.

## Règles appliquées [D]

- Un seul état par combat ; aucun en intérieur ; l'état d'un lieu remplace celui de la province.
- Un **tour de table** = autant de tours que de combattants au début ; les pulsations
  (Harmattan, Crue) tombent tous les 3 tours de table.
- **Tir** : étiquette `"tir": true` d'une technique à projectile (aucune pour l'instant ; la
  lance a de l'allonge, `portee`, ce n'est pas un tir).
- Un feu à 8 m au plus annule Froid et Nuit glacée (`feu_distance`).
- Pénombre : la faiblesse se révèle au deuxième coup qui la touche, ou par Vision.

## Équilibrage

`godot --headless --path . -s tools/sim/sim_combat.gd -- --terrain=tous` joue chaque rencontre
sous chaque état. Une rencontre de province porte `"etat_terrain"` dans `rencontres.json` :
`test_battle_terrain_balance` la garde dans sa fourchette et à 8 points au plus de la même
rencontre sans état. Mesure du 9 décembre sur les rencontres d'essai (200 combats, hors
province, pour information) : la plupart des états bougent de 0 à 3 points ; **Orage** donne
+15 points à l'équipe d'essai (Alma porte la Foudre) et **Marais** −14 sur le capitaine. D'où la
règle du document : le bestiaire de chaque province se conçoit avec son état.

## Rendu en plein air (lot 2)

Un lieu qui porte un bloc `"climat": {"region", "lieu", "moment", "chapitre"}` et n'est pas un
intérieur prend son ciel, son soleil, son brouillard et sa météo du climat ; ses torches restent.
`"plein_air": true` retire plafond et murs visibles (des bords invisibles retiennent Kamé).
Le banc d'essai `data/lieux/banc_climat.json` (volumes neutres, bornes à 8, 16, 26 et 38 m)
sert à valider la technique, jamais à juger le rendu (règle 10).

Règles [D] :
- Rendu mobile : ciel procédural, brouillard exponentiel (densités des régions × 0,5) et de
  hauteur sous les nappes ; aucun brouillard volumétrique.
- Familles de météo : pluie (traits), nappes (bancs de brume à 9 m au moins de Kamé, pour ne
  jamais passer devant la caméra), volutes (fumée, vapeur), grains (poussière, givre, vent,
  moustiques), lucioles, éclairs (lueur à intervalle fixe, adoucie à 25 % avec « mouvements
  réduits »), voile (brouillard seul).
- Niveaux : particules ×1 / ×0,6 / ×0,3 ; nappes ×1 / ×0,5 / aucune ; brouillard de hauteur
  et ombre du soleil coupés au niveau bas. Une météo **essentielle** (brume, brume froide,
  fumée) garde son brouillard au niveau bas : elle change le guet, donc ce que l'on doit voir.
- Les particules qui passent à moins de 1,5 à 4 m de la caméra s'effacent.
- Lisibilité : la lumière ambiante ne descend pas sous une luminance de 0,2 (même teinte) ;
  sans ce plancher, la nuit de la Forêt des Racines rendait Kamé invisible.
- Le moment le plus chargé (`lacs_de_brume:jour`, l'averse) tient le budget estimé des trois
  niveaux (`test_climate_bench`) ; la mesure réelle se fait sur le S21.

## Déplacement et guet (lot 3)

Un lieu pose ses zones dans `zones_climat` (rectangle `centre` + `taille`, ou disque `centre` +
`rayon`, sur le plan x, z ; `couleur` de l'aplat neutre) ; les zones du milieu entier viennent
du climat. [ZoneMap] dit où est Kamé, [ClimateGround] applique à chaque image vitesse et droit
de courir ([PlayerMotor] : `allow_run`, `scale`) et règle la portée du guet de chaque groupe
d'ennemis ([EncounterField] : `Place.watch_range(portee)`). Banc d'essai : hautes herbes,
boue, gué, pont de corde, lit à sec ; `--depart=banc_climat_guet` y ajoute un groupe de gardes
au bord des herbes. Pas encore : la rafale de la crête ventée (poussée annoncée), avec les
Monts Voilés.

## Ambiances sonores (lot 4)

`data/climat/sons.json` : 16 boucles (vent, ville, eau, forêt, savane, insectes, grenouilles,
pluies, forge, camp) et 8 sons ponctuels (oiseau, rapace, chouette, tonnerre lointain, tambour
lointain, singes, grues, hippopotame) ; pour chaque région et chaque moment, trois couches
(fond, milieu, vie) et ses ponctuels ; la météo ajoute la quatrième (pluie, grand vent, qui
remplace le vent de fond) et ses ponctuels (tonnerre de l'orage sec). [AmbienceMix] (logique
pure) dit ce qui sonne ; [AmbiencePlayer] le joue sur le bus des effets, en fondu de 3 s pour
les seules couches qui changent, et tire les ponctuels de loin en loin. Rien en intérieur. Un
fichier absent laisse sa couche muette. Sons générés avec Higgsfield (Mirelo SFX, 90 crédits
validés par Kevin le 10 décembre), sources dans `art/audio/higgsfield/climat/`, boucles sans
couture de 18 s (fondu de 2 s) et ponctuels coupés net par `tools/audio/climat.py`, à -24 LUFS
avant le volume de chaque couche. Personne ne les a encore écoutés : le jugement à l'oreille
revient à Kevin.

## Lots suivants

1. Mesure sur le S21 au niveau moyen :
   `tools/profile_device.sh --graphismes moyen --climat lacs_de_brume:jour`.
2. Récolte légère et fabrication : faites (`docs/tech/artisanat.md`).

## Sauvegarde (lot 5)

Format v3 : `moment` dans [GameState] ("" = le moment du bloc `climat` du lieu). L'étape
« lieu » d'une scène peut porter `"moment": "<moment>"` (vérifié par [StoryScene]) ;
[PlaceClimate].with_saved_moment le passe au lieu, l'option `--climat` l'emporte. Les drapeaux
qui lèvent un état (`etat_jusqu_a`, `aussi_si`) sont des drapeaux d'histoire, déjà sauvegardés.
« Attendre » au foyer écrit ce même champ ([Hearth], `docs/tech/artisanat.md`).

## Coller aux images cibles (14 décembre) [D]

Une lumière de moment (région, ou `etalonnage` d'un lieu) accepte aussi : `exposition`,
`ciel_energie` (éclat de la peinture du ciel), `brume_basse` (densité du brouillard au ras du sol,
0,6 par défaut : trop blanche pour les Monts et la Source, réglées à 0,12 à 0,15) et
`meteo_visuelle` (météo montrée sans effet sur le jeu). Le lointain d'une région accepte
`lumiere.moments` (part de la lumière par moment).

## Lancer et vérifier

```bash
tools/test.sh -f climate,battle_terrain,sky_profile
godot --path . -- --climat=lacs_de_brume:matin          # le banc d'essai sous ce climat
xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 1920x1080 \
  -s tools/capture/capture_climat.gd -- [--regions=a,b] [--graphismes=haut]   # planches
godot --headless --path . -s tools/sim/sim_combat.gd -- --combats=200 --terrain=tous
```

## Étalonnage des couleurs (14 décembre) [D]

`data/climat/etalonnage.json` donne à chaque région une saturation, un contraste et une luminosité
(de l'étape de tonalité, sans passe en plus sur mobile), que chaque moment multiplie : la nuit
désature, le soir réchauffe. Discret par construction (test : saturation 0,75 à 1,25, contraste
0,9 à 1,15). Posé par `ClimateSky._apply_grading` ([ColorGrading]). Valeurs à juger sur téléphone.
