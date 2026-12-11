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

## Lot 1b : de Kossa au Rempart (étapes 3 à 5)

| Étape | Scènes | Ce qui se passe |
|---|---|---|
| 3. Kossa | `ch4_03_kossa`, `ch4_03_malade_1..3`, `ch4_03_cheffe` | arrivée (`ch4.etape=kossa`), trois malades à SOIGNER (nouveau verbe ; `kossa.soignes` compte, au troisième `kossa.tous_soignes` et Allégeance de Ndèye +3), puis la cheffe envoie à la digue (`ch4.etape=digue`). |
| 4. La digue | `ch4_04_marais`, `ch4_04_grand_varan`, `ch4_04_digue` | deux postes de varans au guet sur la piste, le grand varan au bord de sa clairière, la brèche : `kossa.digue_reparee` (fin de l'état Marais), repos de l'équipe, retour à Kossa le soir (`ch4.etape=rempart`). |
| 5. Le Rempart | `ch4_05_rempart` | les soldats d'Ewané au village ; le fragment 3 (`fragment.3`, `deblocage.voie.rempart`), combat `soldats_kossa`, puis vers les Portes (`ch4.etape=tombeau`). |

Allers et retours : `ch4_kossa_vers_digue` (bout nord de la boue) et `ch4_digue_vers_kossa` (bas de
la piste). Foyer de Kossa (`ch4_foyer_kossa`, SE REPOSER) au milieu du village. Rencontres
`ch4_varans_1`, `ch4_varans_2`, `ch4_grand_varan`, `ch4_soldats_kossa` (`rencontres.json`,
placements `data/battle/placements/kossa.json` et `digue_kossa.json`), et déjà celles du siège
(`ch4_siege_1`, `ch4_siege_2`, `ch4_ewane`) pour le lot 1c. Ndèye passe à l'arc (`frapper_arc`,
Flèche de veille). Départ direct `data/debug_start/chapitre4.json` (Sika niveau 7, fin du
chapitre 3) ; bot `data/bot/chapitre4.json` (`tools/bot.sh chapitre4 --depart=chapitre4`, en CI).
Niveaux visés : 7 à l'entrée, 12 à la fin (`niveaux_vises`).

Les PV ne remontent pas seuls entre deux combats : le bot a révélé que trois varans à la suite du
premier poste battaient l'équipe ; le second poste a deux varans, et la scène de la brèche
repose l'équipe avant le Rempart.

## Lot 1c : le chapitre entier (étapes 1, 2, 6, 7, 8)

| Étape | Lieu | Scènes | Ce qui se passe |
|---|---|---|---|
| 1. Le retour | `gorge_echos` | `ch4_01_retour`, `ch4_01_sommet` | Sika (19 ans) retrouve Ndèye et Tano au fond de la Gorge ; la meute (`ch4_gorge_chiens`) ; en haut, vers le Bassin (`ch4.etape` : `retour` → `gorge` → `maitrise`). |
| 2. La Maîtrise | `bassin_source` | `ch4_02_maitrise` | Mère Aya : « Montre-moi ce que tu sais faire » ; `deblocage.maitrise` et `deblocage.maitrise.voies` (l'écran MAÎTRISE et les branches des voies de Sika) ; le messager de Kossa (`kossa`). |
| 6. Le tombeau | `portes_veilleuses`, `chambre_aya` | `ch4_06_soir`, `ch4_06_tombeau`, `ch4_06_porte_aya`, `ch4_06_coffre`, `ch4_06_sortie` | la pierre sans nom (EXAMINER, Vision hors combat) ; le seuil de la chambre : entrer ou repartir ; le coffre (couteau dans l'indigo) : `trace.curiosite`, sinon `trace.respect`. |
| 7. Le siège | `chemin_pelerins` | `ch4_07_siege`, `ch4_07_ewane` | deux groupes au guet (autels du haut et du milieu), puis Ewané à l'autel du bas ; Sœur Néné soigne avant ; épargner (`trace.misericorde`) ou livrer (`trace.durete`). |
| 8. Le départ | `cour_novices` | `ch4_08_depart` | les Veilleuses se dispersent, Tano reste, Ndèye part (`ndeye.compagne`) ; `chapitre4.fini`. |

Le chapitre 3 enchaîne sur le chapitre 4 (`ch3_07_mensonge` pose `ch4.etape=retour` et mène au
fond de la Gorge). Chroniques : `recit.chapitre4`, visages de la cheffe et d'Ewané ;
`chapitres.json` : `chapitre4`.

**Parts par chapitre.** Un lieu partagé par deux chapitres a ses déclencheurs dans
`data/recit/declencheurs/<lieu>.json` (chapitre 3) et `<lieu>.ch4.json` (chapitre 4), lus à la
suite ([method StoryCatalog.triggers]) ; de même pour les ennemis (`placements/<lieu>.ch4.json`,
[method EncounterField.files]). Bug trouvé par le bot : `digue_kossa.json` commence par
`digue_kossa.`, et était lu deux fois (chaque poste se battait deux fois) ; test dans
`tests/unit/test_chapter4_story.gd`.

**Chemin des pèlerins** : les clairières des trois autels passent à 5 m de rayon (place pour un
combat entier), l'autel du haut et celui du milieu glissent un peu en aval, le milieu remonte à
−3,7 m ; la voie gagne des points de raccord aux bords (vérifieur : 0 problème).

Départs directs : `--depart=chapitre4` (début du chapitre, fond de la Gorge) et
`--depart=chapitre4_siege` (le siège). Bots : `chapitre4` (le chapitre entier, ≈ 4 min ; `BOT_TIMEOUT=600`
en CI) et `chapitre4_siege`.

## Valeurs par défaut [D]

- Kossa en deux lieux (le village et le marais de la digue) au lieu d'un ; tailles, positions,
  textures reprises du prologue et du chapitre 1, teintes de la Source.
- Chiffres de tout le bestiaire, niveaux 8 à 12 ; faiblesse au feu des varans ; Ewané résiste à
  la Foudre. Sœur Néné sans arme (« mains »), niveau 10.
- Feuilles de nim : nom, texte, trois points au marais, deux au village.
- Fragment 3 en rêve (`evenement: reve`, voix de Fatou) ; sa réplique « Ne bouge pas » est provisoire.
- Repos de l'équipe à la brèche (soir à Kossa) ; foyer de Kossa au centre du village.
- Répliques hors dossier 02 provisoires, à retravailler avec Kevin.
- Ndèye et Tano descendent chercher Sika au fond de la Gorge (pour combattre avec elle).
- Branches des voies de Sika (`sika_<voie>`) : la 2e et la 3e technique de la voie, puis un renfort ; noms et chiffres [D].
- La pierre sans nom est une bâtisse `rocher` des Portes, aussi visible au prologue.
- Sœur Néné soigne l'équipe avant Ewané ; la nuit de la chambre repose l'équipe.
- Le départ se joue dans la cour, au matin, autour du foyer.

## À venir

Branches des voies de la Maîtrise : faites ;
Sika à 19 ans (figure `sika19`) ; captures relues ; lot peint.

## Quêtes d'habitants facultatives [D]

Ajoutées le 11 décembre pour la durée de jeu, hors dossier 02 (qui annonce « herbes à trouver » et
des « quêtes de village ») : répliques, récompenses et personnages provisoires, à relire avec Kevin ;
l'histoire principale n'y touche pas. Ouvertes à Kossa, fermées par le Rempart (`ch4_05_rempart`) :
on revient au village par le bas de la piste du marais avant la brèche. Scènes `ch4_q_*`.

| Quête | Donneur | Tâche | Récompense |
|---|---|---|---|
| Les paniers de semences | une femme de Kossa | monter les paniers au grenier de la cheffe | 2 baumes |
| Les feuilles de nim | la guérisseuse de Kossa | cueillir au dernier nim du marais | 2 remèdes |
| La pirogue du pêcheur | le pêcheur de Kossa | retrouver la pirogue échouée, au fond du marais | 60 Cauris |

Le bot `chapitre4` les joue toutes (un premier passage au marais, le retour au village, puis la
brèche). Pas de nouveau combat. Test : `tests/unit/test_village_quests.gd`.
