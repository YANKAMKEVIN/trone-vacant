# Chapitre 12 : rallier

Dossier 11 (partie III, validé le 9 décembre), section 4. Le seul chapitre ouvert du jeu : les
jumeaux ont un camp, une carte et une liste de gens à retrouver ; le joueur choisit l'ordre, le
chapitre se ferme quand les trois quêtes de l'histoire sont faites (Mariam peut se rater,
décision de Kevin du 9 décembre).

## Lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Le camp de l'Aube, ses bannières, la table de la carte (voyage par destinations), la liste des trois quêtes, le raccord depuis la nuit au gué, l'écran Carte du menu | ce lot |
| 2 | Le pardon d'Aya (attaque liée 7, Source des Veilleuses ; unité des Veilleuses), Awa qui rejoint | à venir |
| 3 | Mariam : l'infiltration de la capitale (Voile), liées 3 et 5, les lettres d'Ebongué, la promesse de Bakary ; la fin du chapitre | à venir |
| 4 | Quêtes facultatives : quatre quêtes communes (liées 4, 6, 8, 9), quêtes des compagnons, Koffi et Yao, secondes chances des provinces, peurs cachées | à venir |

## Le camp de l'Aube

`data/lieux/camp_aube.json` (région `gue_et_camp`, milieu `camp_de_l_aube`, le matin), en
volumes neutres : forme reprise du camp des déserteurs, la maison du relais au nord, quatre
toiles, le foyer, la table de la carte devant le relais. Une allée de bannières (section
`bannieres`) : chacune se lève sur une condition (`si`) ou quand son porteur est dans l'une des
équipes (`membre`) ([CampBanners], [BannerPoles]). Elles se lisent à l'arrivée : une bannière
gagnée paraît au passage suivant.

| Bannière | Se lève |
|---|---|
| La Maison de l'Aube | dès le camp |
| Les Monts Voilés | Tidiane dans l'équipe |
| Les Veilleuses | le pardon d'Aya (`ch12.aya=faite`) |
| Six provinces | leur serment juré (`serment.<province>=jure`) |
| Nafi, Abena, Ekwalla, Ndèye, Coumba, Yandé, Tamo, Awa | dans l'une des équipes |

Textures des bannières : celles du prologue et de la salle du trône, en attendant le lot peint [D].

## Le voyage par la carte

`data/monde/destinations.json` ([Journey], logique pure) : la carte du royaume devient un choix
de destinations quand `voyage.carte` est posé (arrivée au camp). La table du camp (verbe PARTIR)
et la porte de chaque destination jouent la scène `ch12_carte` (`{"evenement": "carte"}`), qui
ouvre l'écran de la carte ([JourneyScreen], [JourneyMap] ; [JourneyLayer]) : la carte dessinée
depuis `data/monde/carte.json` (fleuve, affluent, routes, régions), une borne par destination
(turquoise : une quête à y faire), à droite la destination choisie et « Les gens à retrouver ».
PARTIR finit la scène puis voyage (fondu, sauvegarde) ; RETOUR reprend la scène.

Le menu du royaume ouvre la même carte, sans PARTIR (l'entrée Carte s'ouvre après le prologue ;
avant le chapitre 12 elle ne montre que les régions). [D] : on ne voyage que depuis la table du
camp ou la porte d'une destination, pas depuis le menu.

| Destination | Lieu | Quête |
|---|---|---|
| Le camp de l'Aube | `camp_aube` | — |
| Le sanctuaire de la Source | `portes_veilleuses` | le pardon d'Aya (lot 2) |

Awa et la capitale arrivent aux lots 2 et 3.

## Récit (lot 1)

| Scène | Lieu | Ce qui se passe |
|---|---|---|
| `ch12_00_depart` | gué (PARTIR près du feu, après la nuit) | carton « Deux jours plus tard », `ch12.etape=camp` |
| `ch12_01_camp` | camp (arrivée) | les jumeaux relèvent le relais ; trois noms : Aya, Awa, Mariam ; `voyage.carte`, `ch12.etape=rallier` |
| `ch12_carte` | partout (rejouable) | l'écran de la carte |

## Départs et bot

`--depart=chapitre12` (le gué au matin, après le chapitre 11 : équipe commune, Alma nommée, les
deux attaques liées, tout le monde à 49 150 d'expérience) et `--depart=chapitre12_camp` (le camp
relevé, la carte ouverte). Bot : `tools/bot.sh chapitre12 --depart=chapitre12` (dans le job CI du
chapitre 11) : PARTIR du gué, l'arrivée au camp, la table vers la Source, la carte depuis la porte
des Veilleuses pour revenir. Le bot choisit sa destination dans `destinations` d'une étape.

## Tests

`tests/unit/test_journey.gd` (données, ouverture, destinations, quêtes, fin du chapitre, étape de
voyage), `tests/unit/test_camp_banners.gd`, `tests/integration/test_chapitre12.gd` (le camp et ses
bannières, la table qui fait voyager, RETOUR, la carte du menu, départs, le gué qui mène au camp).
Captures : `tools/capture/capture_chapitre12.gd`.
