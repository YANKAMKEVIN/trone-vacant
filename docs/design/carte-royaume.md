# Carte du royaume d'Ekondo

**Validée par Kevin le 10 décembre 2026** (version 2). Page illustrée :
https://claude.ai/artifact/ACv8kaMwmrDfMfPhSda5AT — données : `data/monde/carte.json`
(contrôlées par `tools/check_data_monde.py`).

## L'idée

Le **Grand Fleuve coupe le royaume du nord au sud** et passe sous le palais. Il partage aussi
l'histoire : **rive ouest**, le parcours de Sika ; **rive est**, celui de Kamé. Les jumeaux sont
séparés au bord du fleuve la nuit du coup d'État, et se retrouvent au chapitre 11 au **Gué des
Deux Rives**, chacun arrivant par sa rive.

| Région | Chapitres | Héros | Place |
|---|---|---|---|
| La capitale et le palais | prologue, 12 à 14 | les deux | centre, sur le fleuve ; plaine du siège au sud des murs |
| Les Monts Voilés | 1, 2 | Kamé | nord-est |
| Le sanctuaire de la Source | 3, 4 | Sika | sud-ouest, sur un affluent ; Kossa dans la vallée |
| Les Hautes Savanes | 5 | Kamé | est, sous les Monts (col des vents) |
| Les Lacs de Brume | 6 | Sika | ouest, au-dessus de la Source |
| Les Collines de Fer | 7 | Kamé | est |
| La Forêt des Racines | 8 | Sika | nord-ouest |
| Le Grand Fleuve | 9 | Kamé | sud, en aval de la capitale, jusqu'à la mangrove |
| Les Hautes Terres | 10 | Sika | nord (« le nord » du dossier 11), clan de Ngono |
| Le Gué des Deux Rives, le camp de l'Aube | 11, 12 | les deux | sur le fleuve, au nord de la capitale |

## Ce qui vient des dossiers, ce qui a été décidé avec la carte

- **Des dossiers** : partage des provinces (dossier 05) ; Hautes Terres au nord, clan de Ngono
  (dossier 11, bible) ; séparation dans la forêt du fleuve, Fatou et Alma aux portes des
  Veilleuses à l'aube, Kamé seul vers les Monts (dossier 00) ; Kossa sous le sanctuaire
  (dossier 02) ; gué « entre les provinces », siège par la brèche sud et par le fleuve (dossier 11).
- **Décidé avec la carte (Kevin, 10 décembre)** : les deux rives ; le fleuve descend des plateaux
  du nord jusqu'à la mangrove et **la mer au sud** (au siège, Alma remonte le fleuve depuis le
  sud) ; la **Source est sur un affluent**, pas à la naissance du fleuve ; on **marche de lieu en
  lieu** par les routes jusqu'au chapitre 11, et la carte devient un choix de destinations au
  chapitre 12 (dossier 11) ; la place de chaque région et les noms des pistes de la carte.

## Ce que ça change pour les lieux

Chaque lieu jouable de `data/lieux/` est rattaché à sa région dans `data/monde/carte.json`
(vérifié). Les sorties d'un lieu pointent vers la bonne région : par exemple la fuite de Kamé
part de la forêt du fleuve vers le nord-est sans repasser par la capitale. Les tracés des
chapitres suivants (`docs/tech/traces.md`) suivent ces directions.
