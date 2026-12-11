# Chapitre 7 — les Collines de fer (Kamé, 19 ans)

Source : dossier 07 v1 (validé le 10 décembre). Carte : région `collines_de_fer` de
`data/monde/carte.json`. Climat : « Climats et milieux » v1, Collines de fer, `pluies_debut` au
chapitre 7 (orage le soir en plein air).

## Plan en trois lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Huit lieux en volumes neutres, portes, départ direct, tests de lieux | fusionné (PR 73) |
| 2 | Bestiaire (hyènes des scories, lézards de braise, chauves-souris, Mère des galeries, gardes de forge, arbalétriers, porteurs de foudre), Abena et la Trempe, Colosse de fer en phases (Bilé sur la passerelle, demi-clé), Foudre, Kamé 16 → 25, équilibrage | fusionné (PR 75) |
| 3 | Les douze étapes, choix de la forge commune (Lame fêlée ou Fourneau éteint), province des Collines au format du chapitre 5 (Forgerons, Mineurs), serment au gibet, quêtes, dette (trois indices), Chroniques, bot (deux choix) en CI | fusionné (3a, PR 77), 3b en cours |

Le lot 3 reprend le moteur de province du chapitre 5 (`data/provinces/<province>.json`, écran des
Serments) ; le lot 2 attend Nafi (chapitre 5, lot 3) pour l'équipe complète.

## Lot 1 : les lieux

Le graphe des lieux est celui du chapitre 5 (même forme : arrivée tracée, village hub, deux
tracés, un lieu fermé, une forteresse en trois salles), habillé pour les Collines de fer.

| Lieu | Fichier | Forme | Étapes du dossier |
|---|---|---|---|
| Piste des scories | `piste_scories` | tracé 44 × 70 m, descente en lacets, matin | 1 |
| Sombe | `sombe` | village-forge 40 × 40 m, hub, gibet au centre, forge d'Abena | 2, 3, 7, 8, 12 |
| Mines de la Pente | `mines_pente` | tracé 46 × 68 m | 4 |
| Mine profonde | `mine_profonde` | intérieur 30 × 30 m, veine turquoise, cache des lames | 5 (Mère des galeries) |
| Crête des Paratonnerres | `crete_paratonnerres` | tracé 70 × 44 m, montée, six paratonnerres, soir | 6 (Foudre) |
| Grand Fourneau | `grand_fourneau` | cour murée 32 × 32 m, nuit | 9 (convoi ou mine) |
| Cœur du Fourneau | `coeur_fourneau` | intérieur 20 × 26 m | 10 |
| Chambre de foudre | `chambre_foudre` | intérieur 24 × 24 m, passerelle de Bilé, conduit | 11 (Colosse) |

Portes (`data/recit/declencheurs/<lieu>.json`, scènes `ch7_porte_<lieu>_<porte>`), ouvertes tant
que `chapitre7.fini` n'est pas posé : piste → Sombe ; Sombe → piste, mines, crête, Fourneau ;
mines → mine profonde ; Fourneau → cœur par la grande porte (assaut) ou la galerie
(infiltration) ; cœur → chambre par la montée. Chaque porte a son retour (test). Départ direct :
`--depart=chapitre7` (Kamé niveau 16 en haut de la piste, chapitres 1 à 6 finis).

Tests : `tests/integration/test_chapitre7.gd`. Captures : `tools/capture/capture_chapitre7.gd`.

### Valeurs par défaut [D] du lot 1

Tailles, positions et tracés repris du chapitre 5 ; sol ferrugineux (`monts_terre` teinté
`9c6c58`) en plein air ; moments : piste au matin, Sombe et mines le jour, crête le soir, mine
profonde et Fourneau la nuit ; intérieurs éclairés aux torches (ambiance `5a4434`) ; gibet en
trois poutres ; passerelle de Bilé 10 × 1,6 m à 2,2 m de haut ; Kamé niveau 16 au départ direct,
quatre baumes.

## Lot 2 : les combats

Données : `data/battle/combattants.json` (Abena, sept ennemis, Bilé, le Colosse),
`techniques.json` (Trempe, Braise jetée, marteau, attaques du bestiaire), `rencontres.json`
(vingt combats `ch7_*`, niveaux 16 → 24), `progression.json` (niveau visé 25 au chapitre 7).

Moteur (nouveau, servira aux autres provinces) :

- moment `tombe` (rencontre → `script`) : joué quand cet ennemi tombe ; Bilé abattu paralyse le
  Colosse un tour (« la commande coupée ») ;
- moment `a_terre` + `fin: "victoire"` : un ennemi inabattable à 1 PV finit le combat gagné ; le
  Colosse à terre s'agenouille devant la demi-clé de Kamé, Bilé est pris ;
- `brise_bouclier` (technique) : le coup brise net le Bouclier au lieu d'être absorbé (masse :
  Frapper, Fracas, Mur brisé ; marteau d'Abena) ; la Foudre, elle, le traverse (imprégnation) ;
- `retire` (technique de soutien) : effets retirés à l'allié (la Trempe retire l'Armure brisée) ;
  l'équipe moyenne de la simulation s'en sert.

Équilibrage (simulation, 200 combats, équipe moyenne Kamé + Tidiane, Abena dès la crête) : tous
les combats entre 70 et 100 %, les combats clés entre 70 et 95 % (Mère des galeries 92 %, assauts
78 à 94 %, Colosse 89 %). La Foudre est fermée avant la crête (`verrous`), ouverte après.
Tests : `tests/unit/test_chapter7_battle.gd`.

### Valeurs par défaut [D] du lot 2

Toutes les caractéristiques et puissances ; Abena invitée de la crête au Colosse puis compagne
(étape 12) ; « lever la demi-clé » joué d'office quand le Colosse est à terre (pas de bouton) ;
foudre des conduits tous les trois tours sur toute l'équipe (pas de case marquée) ; quêtes :
soufflet (chauves-souris, niveau 21), mineurs enfermés (lézards). **Nafi** n'est pas encore dans
les combats (chapitre 5, lot 3) : à son arrivée, rééquilibrer les combats à quatre. Le bonus de
la Trempe (+25 % si les Collines sont Favorables ou Jurées) viendra avec la province (lot 3).

## Lot 3a : le chapitre se joue de bout en bout

Départ direct `--depart=chapitre7` (Kamé et Tidiane niveau 16) ; bot :
`BOT_TIMEOUT=600 tools/bot.sh chapitre7 --depart=chapitre7` (en CI, voie de la Lame fêlée,
environ 5 min de jeu). Le fil tient dans `ch7.etape`.

| Étape | Lieu (moment) | Scènes | Ce qui se passe |
|---|---|---|---|
| 1 | Piste des scories (matin) | `ch7_01_piste` | carton, deux meutes de hyènes sur la piste |
| 2 | Sombe | `ch7_02_sombe` | Bilé, l'apprenti, le Doyen ; indice 1 (la fenêtre) |
| 3 | Sombe (soir) | `ch7_03_abena` | récit d'Abena ; la province entre dans les Serments ; foyer |
| 4 | Mines de la Pente (jour) | `ch7_04_mines`, `ch7_04_mineurs` | gardes, lézards ; quête des mineurs enfermés (+20 Mineurs) |
| 5 | Mine profonde | `ch7_05_mine`, `ch7_05_cache`, `ch7_05_mere` | chauves-souris, la cache de lames, la Mère des galeries |
| 6 | Crête des Paratonnerres (soir) | `ch7_06_crete`, `ch7_06_foudre` | Abena se joint, la garde de la crête, la Foudre, la descente |
| 7 | Sombe (soir) | `ch7_07_forge` | choix : Lame fêlée ou Fourneau éteint |
| 8 | Sombe (nuit) | `ch7_08_reserve`, `ch7_08_mineuse`, `ch7_08_doyen`, `ch7_08_depart` | indices 2 et 3 ; le Doyen avoue la dette ; départ (convoi ou mine) |
| 9 | Grand Fourneau (nuit) | `ch7_09_fourneau`, `ch7_09_registre` | convoi démasqué ou assaut (deux combats) ; le registre ; la garnison |
| 10 | Cœur du Fourneau | `ch7_10_coeur` | deux combats en montée |
| 11 | Chambre de foudre | `ch7_11_colosse` | le Colosse de fer, Bilé, la demi-clé |
| 12 | Sombe (jour) | `ch7_12_serment` | registre brûlé, serment ou refus, gibet décroché, Abena rejoint ; `chapitre7.fini` |

Province : `data/provinces/collines_de_fer.json` (format du chapitre 5 : Forgerons et Mineurs,
Abena en proche, dette en peur cachée, Trempe en technique de province). L'histoire seule donne
+17,5 (refus poli) ; avec les mineurs sauvés, +27,5 (serment) ; le registre brûlé, +25 de plus.
Placements : `data/battle/placements/<lieu>.json` des huit lieux (combats de garde sur le
chemin, combats d'histoire « sur demande »). Tests : `tests/unit/test_chapter7_story.gd`.

### Valeurs par défaut [D] du lot 3a

Toutes les répliques hors dossier ; l'épreuve de la foudre est une scène (pas encore de jeu de
rythme) ; foyers posés par le récit (étape 3, après les mineurs, avant la crête, avant la forge
commune, avant le Fourneau, avant la chambre) ; Abena se joint à la crête ; montants des quêtes
(mineurs +20, main brûlée +16, soufflet +20 aux Forgerons ; lame de Seydou +10 aux deux) ; refus
froid si un forgeron a été pendu ; tas de scories de la piste déplacé hors du chemin.

### Lot 3b

- Chroniques du chapitre 7 (`data/chroniques/chroniques.json`, récit et visages d'Abena, du
  Doyen, de Bilé, de Kalla).
- Quêtes d'habitants, lancées par Abena à la forge froide (étape 3), rendues à la forge commune
  (étape 7) avant le choix : la main brûlée (herbe de cendre sur la crête : deux remèdes,
  80 Cauris), le soufflet perdu (mine profonde, gardé par les chauves-souris `ch7_soufflet` :
  120 Cauris, la forge de Sombe va au rang 3), la lame de Seydou (minerai des crêtes : objet
  d'histoire `lame_seydou`). Objets d'histoire = drapeaux `objet.<id>` ; nouveaux événements
  d'équipe `objet` et `cauris` (`PartyEvents`).
- Sabotage : la cache de lames de la mine profonde, une fois vue, est recouverte. Avec la Lame
  fêlée et la cache non vue, un garde la trouve la nuit : Mbeng est pendu (acte
  `forgeron_pendu`, −10, refus froid).
- Secret du roi `roi_07` (plaque du Grand Fourneau) : ouvre la technique de lance Garde lointaine
  (tous les ennemis reculent d'un rang). Une technique peut porter `deblocage` (clé de
  `data/recit/deblocages.json`) ; ces clés `technique.*` restent fermées avant la fin du prologue
  et dans les simulations d'équilibrage.
- Rang de forge : après le serment, FORGER à la forge commune (rang 2, rang 3 avec le soufflet).
- Bots : la voie de la Lame fêlée fait les trois quêtes, la cache, la plaque ;
  `--depart=chapitre7_fourneau` (soir du choix ; expérience et loyautés [D]) joue la voie du
  Fourneau éteint sans quête ni registre (Mineurs 55, Forgerons 0 : la province jure). En CI.

[D] du lot 3b : répliques ; récompenses en Cauris ; Mbeng (nom du forgeron pendu ; « Ekwalla » est réservé au compagnon du chapitre 9) ; « par
négligence » = la cache non vue ; rang 3 grâce au soufflet ; Garde lointaine (40 d'Énergie,
puissance 60, recul 0,6 sur tous) ; 150 Cauris au départ direct du chapitre.

### Nafi et l'entrée au niveau 20

Le chapitre 5 finit au niveau 20 (`niveaux_vises` « 5 »), et non 16 comme le pensait le dossier
07 : Kamé, Tidiane et Nafi entrent au chapitre 7 au niveau 20 (10 830 d'expérience), Abena les
rejoint à la crête au même niveau, et le chapitre finit vers 25. Les vingt rencontres prennent
Nafi dans l'équipe ; `niveau_equipe` passe de 16–24 à 20–24 ; l'expérience des ennemis du
chapitre est ramenée à 65 % [D] ; lézards, hyènes, Mère des galeries et gardes de forge sont
renforcés, le Colosse est plus vif et moins épais (combat de moins de 60 tours), Bilé plus
solide. La garnison du Grand Fourneau devient un combat d'histoire après un repos (on n'y entre
plus par surprise), la Mère des galeries a un repos juste avant ; garnison et conduits de foudre
visent 75–100 % [D]. Les deux bots finissent la voie de la Lame fêlée vers le niveau 25 ; ils
ont leur job de CI (« Bot (chapitre 7) »).

### Raccord depuis le chapitre 6

Le chapitre 6 finit à Mbanda (serment, puis le rêve de Sika : Kamé dans des collines de fer, qui a
froid). Au foyer de Mbanda, SE REPOSER (`mbanda.ch7.json`, si `chapitre6.fini & !ch7.etape`)
joue `ch7_00_raccord` : un carton, `heros` = kame (son équipe revient), `ch7.etape` = piste, et
l'on arrive en haut de la piste des scories [D].

### Reste

Fourneau allumé ou éteint et gibet
décroché visibles dans le décor (avec la DA).
