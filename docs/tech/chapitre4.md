# Chapitre 4 : la soigneuse de la vallée (dossier 02)

Le chapitre 4 du dossier 02 (« Sika, chapitres 3 et 4 », v1 validé par Kevin le 9 décembre,
https://claude.ai/artifact/AH9JfHr6bPXtZs8Jqn5jTq) : Sika à 19 ans, la fièvre de Kossa, la digue,
le Rempart, le tombeau sans nom, le siège du sanctuaire et le départ. Il ferme la partie I (fin de
l'essai gratuit). Construit sur le modèle du chapitre 1 : la mécanique d'abord, en volumes du
moteur et objets déjà payés (demande de Kevin du 10 décembre : avancer au maximum, un autre fil
peaufinera la 3D).

Partage avec les autres fils : le chapitre 3 construit le changement de héros (drapeau `heros`,
sauvegarde v6), Sika et ses compagnons en combat (`sika`, `ndeye`, `tano`, `ahou`, voies Soin et
Vision, Recueillement, fragments `fragment.<n>` qui ouvrent `deblocage.voie.<id>`) et les sept
lieux de la Source ; le chapitre 2 construit la Maîtrise (`data/progression/maitrise.json`).
Le chapitre 4 ajoute ce qui est à lui seul.

## Lot 1a : lieux neufs et bestiaire

| Lieu | Fichier | Ce que c'est |
|---|---|---|
| Kossa | `data/lieux/kossa.json` | le village de la vallée : maisons sur pilotis (`abri`), rizières de part et d'autre (zones `rizieres`), la place des palabres sous le fromager, la case de la cheffe ; la boue au nord vers la digue. Marais tant que `kossa.digue_reparee` n'est pas posé (milieu `kossa` du climat). |
| Le marais de la digue | `data/lieux/digue_kossa.json` | lieu tracé (`docs/tech/traces.md`) : la piste serpente de Kossa à la brèche ; deux postes de varans, contournement par les roseaux (hautes herbes), pirogue échouée au bout d'une fausse route (2 remèdes), talus de la digue en belvédère (60 cauris), clairière du grand varan. |
| La Chambre d'Aya | `data/lieux/chambre_aya.json` | la cellule de Mère Aya : natte, chevet, lampe, le coffre. |

Tous rattachés à la région `source` (`data/monde/carte.json`). Récolte : feuilles de nim
(`feuilles_nim`, matériau) à Kossa et au marais. Captures : `tools/capture/capture_chapitre4.gd`.

Bestiaire (`data/battle/combattants.json`, techniques dans `techniques.json`) : varan des marais
(morsure qui peut Ralentir, coup de queue), grand varan (mini-boss, morsure profonde), soldat
d'Ewané, porte-bouclier (mur de boucliers), archer de la Lance (flèche et volée sur toute
l'équipe), le capitaine Ewané (charge, brise-garde, mur de boucliers). Sœur Néné, remplaçante du
siège : paume (`frapper_mains`), onguent, tisane amère (soin de toute l'équipe).

Tests : `tests/integration/test_chapitre4.gd` (climat, marais, habillage, tracé, points de
passage, places de combat, budget), aides communes `tests/helpers/place_checks.gd`.

## Valeurs par défaut [D]

- Kossa en deux lieux (le village et le marais de la digue) au lieu d'un ; tailles, positions,
  textures reprises du prologue et du chapitre 1, teintes de la Source.
- Chiffres de tout le bestiaire, niveaux 8 à 12 ; faiblesse au feu des varans ; Ewané résiste à
  la Foudre. Sœur Néné sans arme (« mains »), niveau 10.
- Feuilles de nim : nom, texte, trois points au marais, deux au village.

## À venir

Lot 1b : les huit étapes en scènes (`ch4_*`), combats et placements, Rempart au fragment 3,
Sika à 19 ans (figure `sika19`), Ndèye compagne, Chroniques, bot du chapitre ; la branche des
voies dans la Maîtrise après celle du chapitre 2.
