# Chapitre 12 : rallier

Dossier 11 (partie III, validé le 9 décembre), section 4. Le seul chapitre ouvert du jeu : les
jumeaux ont un camp, une carte et une liste de gens à retrouver ; le joueur choisit l'ordre, le
chapitre se ferme quand les trois quêtes de l'histoire sont faites (Mariam peut se rater,
décision de Kevin du 9 décembre).

## Lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Le camp de l'Aube, ses bannières, la table de la carte (voyage par destinations), la liste des trois quêtes, le raccord depuis la nuit au gué, l'écran Carte du menu | fusionné (PR 90) |
| 2 | Le pardon d'Aya (attaque liée 7, Source des Veilleuses ; unité des Veilleuses), Awa qui rejoint | PR 91 |
| 3 | Mariam : l'infiltration de la capitale (Voile), liées 3 et 5, les lettres d'Ebongué, la promesse de Bakary ; la fin du chapitre | fusionné (PR 93) |
| 4a | Les quatre quêtes communes (liées 4, 6, 8, 9), contenu [D] provisoire | fusionné (PR 94) |
| 4b | Quêtes des compagnons, Koffi et Yao, secondes chances des provinces, peurs cachées, contenu [D] provisoire | ce lot |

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

## Récit (lot 2)

| Scène | Lieu | Ce qui se passe |
|---|---|---|
| `ch12_aya_01_portes` | porte des Veilleuses (arrivée par la carte) | une novice mène les jumeaux à la chambre d'Aya ; `ch12.aya=chambre` |
| `ch12_aya_02_chambre` | chambre d'Aya | le pardon (une réplique de plus si le coffre du chapitre 4 a été ouvert) ; `ch12.aya=tombeau` |
| `ch12_aya_03_tombeau` | tombeau (EXAMINER, porte des Veilleuses) | la liée 7 s'ouvre (`deblocage.liee.source_des_veilleuses`), `unite.veilleuses`, `ch12.aya=faite` |
| `ch12_awa_01_patrouille` | faubourg des teinturiers (arrivée) | combat `ch12_patrouille_faubourg` (simulé : 100 % de victoires) ; `ch12.awa=patrouille` |
| `ch12_awa_02_awa` | faubourg (PARLER à Awa) | Awa rejoint au niveau du chef ; `ch12.awa=faite`, `awa.rejoint` |

Source des Veilleuses (liée 7, Kamé imprégné d'Eau + Alma voie Soin, 45 d'énergie) : soin 70 sur
toute l'équipe, Purifié, et relève **un** tombé à 35 % (`reveil_max`). Le ciblage « allies » prend
désormais les tombés quand la technique a `reveil`. Awa : dagues, Regard du palais, Passage des
servantes. Nouveau lieu `faubourg_teinturiers` (capitale, copie de Kelenga en attendant son
décor). [D] : textes, positions, chiffres d'Awa et de la liée.

Bogue corrigé : les déclencheurs du prologue à la porte des Veilleuses se rejouaient au chapitre
12 ; ils sont gardés par `!prologue.fini` (test dans `test_chapter12_aya_awa.gd`).

## Récit (lot 3) : Mariam et la fin

| Scène | Lieu | Ce qui se passe |
|---|---|---|
| `ch12_mariam_01_toits` | toits d'Ekondo (arrivée) | Awa mène ; `ch12.mariam=toits` ; discrétion `data/recit/discretion/toits_ekondo.json` (deux sentinelles, deux jarres, Voile 8 s) |
| `ch12_mariam_02_entree` | toits (sortie, auto) | l'entrée sans être vus : liée 5 **Lame fantôme** (Vent + Voile, 4 coups au sabre, `sans_riposte`) |
| `ch12_mariam_03_appartements`, `_04_lettres` | appartements de Ngono | EXAMINER le coffret : `lettres.ebongue` |
| `ch12_mariam_05_geoles`, `_06_liberee` | geôles du palais | combat `ch12_geoles` (simulé : 100 %, 54 tours), PARLER à Mariam |
| `ch12_mariam_07_fleuve` | jardins du fleuve (la porte du prologue) | liée 3 **Brume du fleuve** (Eau + Voile : équipe Voilée, ennemis Ralentis, clé `effets_ennemis`) ; `ch12.mariam=faite` |
| `ch12_bakary_camp` | camp (arrivée) | « Je savais que je t'avais déjà vue. » `bakary.change_de_camp` |
| `ch12_mariam_ratee` | camp (arrivée) | Mariam transférée, Bakary ne changera pas de camp |
| `ch12_fin` | camp (allée des bannières, auto) | Essomba ferme la capitale ; `chapitre12.fini` |

**Mariam se rate** (décision de Kevin du 9 décembre ; la manière, un délai en voyages, choisie par Kevin le 11 décembre) :
`delais` de `destinations.json`, logique [QuestDeadlines]. Dès qu'Awa a rejoint, chaque voyage
par la carte vers une autre destination que la capitale compte un jour ; au bout de 3, `ch12.mariam=ratee`.
La carte affiche « transférée dans N jours ». Lieux neufs en volumes neutres (toits ← toit de la
tour, appartements de Ngono ← appartements de l'Aube, geôles ← salle du péage). Les déclencheurs du
prologue aux jardins du fleuve sont gardés par `!prologue.fini`.

## Quêtes communes (lot 4a, contenu [D] PROVISOIRE)

Écrites sans dossier de Kevin (consigne : avancer, un autre fil peaufinera) : une arrivée, un
geste (EXAMINER), la liée ouverte. Quêtes `facultative` : elles ne retiennent pas la fin du
chapitre et restent faisables après (tant que la carte sert).

| Quête | Destination (lieu repris) | Ouvre |
|---|---|---|
| La pierre du Cercle | Cercle des Rois | imprégnation **Terre** de Kamé + liée 4 **Muraille d'Ekondo** (effet `muraille` : −60 % de dégâts 2 tours, `brise_attaquant` Armure brisée) |
| L'œil de l'orage | crête des Paratonnerres | liée 6 **Œil de l'orage** (`critique_sur_faiblesse`, révèle) |
| Le fauve de braise | lisière brûlée | liée 8 **Fauve de braise** (tous les ennemis, Brûlure) |
| Le pas du buffle | piste des Termitières | liée 9 **Pas du buffle** (tous, Armure brisée, recul) |

## Quêtes du ralliement (lot 4b, contenu [D] PROVISOIRE)

Écrites sans dossier de Kevin (consigne : avancer, un autre fil peaufinera). Toutes `facultative`,
une scène chacune (PARLER ou EXAMINER), dans le village de chaque province, devenu une destination
de la carte (Kélenga, Mbanda, Sombé, Ekok, Itôndo ; repères ajoutés à `carte.json`). Une
destination peut porter plusieurs quêtes (`quetes` dans `destinations.json`) : sa borne reste
turquoise tant que l'une est à faire ; une quête cachée ne compte pas.

| Sorte | Paraît si | Effet (logique pure) |
|---|---|---|
| Seconde chance (5) | `serment.<province>=refuse` | événement `seconde_chance` ([ProvinceAllegiance] `second_chance`) : l'acte « seconde_chance » compte (+10 aux camps), le chef jure, `serment.<province>.seconde` ; une unité de plus |
| Peur cachée (5) | l'acte qui la règle manque (`issa_delivre`, `ebene_ramene`, `registre_brule`, `source_liberee`, `vannes_reprises`) | événement `peur_reglee` (`settle_fear`) : acte « peur_reglee » (+15), `peur.<province>.reglee`, `unite.<province>.renforcee` |
| Koffi, Yao | toujours | un choix : écouter (Koffi +20, Yao +45) ou presser (+5, +20) ; `ch12.koffi`, `ch12.yao` |
| Compagnon (8) | il a rejoint (`nafi.compagne`, `acte.collines_de_fer.abena_recrutee`…) | loyauté +15, technique de fin (`deblocage.<technique>`) |

Issa (peur des Savanes, s'il n'est pas revenu) est dans les faubourgs de la capitale, Ndèye à la
porte des Veilleuses, Tidiane au Cercle des Rois. Yao vient seul à Itôndo, sous la trêve. Montants
[D] calibrés pour que Koffi atteigne +40 par la voie de la justice (avec tout fait) et Yao par
« Racheter le passage » avec les gardes épargnés : **à valider par Kevin** (Yao ne peut pas
dépasser −5 au chapitre 9, il fallait +45 ici). Hautes Terres (Mbéhla) : seconde chance, peur « seconde trahison »
(si la province a juré sans la déjouer : Ayissi et les lettres d'Akissi, `seconde_trahison_dejouee`,
lu par la plaine du chapitre 14) et Tamo.

Techniques de fin [D] (une par compagnon, fermées par `deblocages.json` jusqu'à la quête, hors
simulation d'équilibrage) : Dernier mur (Tidiane, Bouclier 80 sur l'équipe, une fois), Grêle de
pierres (Nafi, tous, Ralenti), Veille de la Source (Ndèye, 170, recul, une fois), Brume du lac
(Coumba, équipe Voilée), Lame du Fourneau (Abena, 140, Armure brisée), Crue montante (Ekwalla,
tous, recul, Ralenti), Racines du couvert (Yandé, trois coups sans riposte), Charge du berger
(Tamo, 130, recul, Ralenti, une fois).

Bogue corrigé : Fatou (prologue) barrait la porte des Veilleuses aux départs directs du chapitre
12 ; elle est gardée par `!prologue.fini` (test).

## Départs et bot

`--depart=chapitre12` (le gué au matin, après le chapitre 11 : équipe commune, Alma nommée, les
deux attaques liées, tout le monde à 49 150 d'expérience) et `--depart=chapitre12_camp` (le camp
relevé, la carte ouverte). Bot : `tools/bot.sh chapitre12 --depart=chapitre12` (dans le job CI du
chapitre 11) : PARTIR du gué, l'arrivée au camp, la table vers la Source, la carte depuis la porte
des Veilleuses, puis (lot 2) la quête d'Aya jusqu'au tombeau, le faubourg, sa patrouille et Awa, puis les quatre quêtes communes, Mariam (toits sous le Voile, coffret, geôles, fleuve), Bakary et la fin au camp. Le bot choisit sa destination dans `destinations` d'une étape. Bot `chapitre12_rallier --depart=chapitre12_rallier` (lot 4b, même job CI) : une partie inégale (trois refus, quatre peurs à régler, Issa jamais revenu), toutes les quêtes du ralliement, puis Awa.

## Tests

`tests/unit/test_journey.gd` (données, ouverture, destinations, quêtes, fin du chapitre, étape de
voyage), `tests/unit/test_camp_banners.gd`, `tests/integration/test_chapitre12.gd` (le camp et ses
bannières, la table qui fait voyager, RETOUR, la carte du menu, départs, le gué qui mène au camp).
`tests/unit/test_chapter12_aya_awa.gd` (la Source soigne, Purifie et relève un seul tombé ; le tombeau l'ouvre ; Awa rejoint ; les quêtes se règlent ; le prologue reste au prologue), `tests/unit/test_chapter12_mariam.gd` (délai, capitale ouverte par Awa, jours sur la carte, liées 3 et 5, fin du chapitre dans les deux cas, Bakary), `tests/unit/test_chapter12_common_quests.gd` (Muraille, Œil de l'orage, Fauve, Buffle, déblocages, quêtes facultatives), `tests/unit/test_chapter12_rally.gd` (seconde chance, peur réglée, Koffi et Yao à +40, quêtes visibles, destination à plusieurs quêtes, techniques de fin, Fatou).
Captures : `tools/capture/capture_chapitre12.gd`.
