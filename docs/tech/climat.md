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

## Lots suivants

1. Ciel, lumière et météo sur un banc d'essai en volumes neutres, aux trois niveaux
   (`--climat=<région>:<moment>`), mesure sur l'A53.
2. Zones de déplacement dans les lieux et guet des ennemis branché sur [ClimateMovement].
3. Ambiances sonores et musique qui écoute le climat.
4. Sauvegarde du moment et des drapeaux, **validée seule**.
5. Récolte légère et fabrication.

## Lancer et vérifier

```bash
tools/test.sh -f climate,battle_terrain
godot --headless --path . -s tools/sim/sim_combat.gd -- --combats=200 --terrain=tous
```
