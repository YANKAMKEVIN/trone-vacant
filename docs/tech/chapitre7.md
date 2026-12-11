# Chapitre 7 — les Collines de fer (Kamé, 19 ans)

Source : dossier 07 v1 (validé le 10 décembre). Carte : région `collines_de_fer` de
`data/monde/carte.json`. Climat : « Climats et milieux » v1, Collines de fer, `pluies_debut` au
chapitre 7 (orage le soir en plein air).

## Plan en trois lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Huit lieux en volumes neutres, portes, départ direct, tests de lieux | fusionné (PR 73) |
| 2 | Bestiaire (hyènes des scories, lézards de braise, chauves-souris, Mère des galeries, gardes de forge, arbalétriers, porteurs de foudre), Abena et la Trempe, Colosse de fer en phases (Bilé sur la passerelle, demi-clé), Foudre, Kamé 16 → 25, équilibrage | PR en cours |
| 3 | Les douze étapes, choix de la forge commune (Lame fêlée ou Fourneau éteint), province des Collines au format du chapitre 5 (Forgerons, Mineurs), serment au gibet, quêtes, dette (trois indices), Chroniques, bot (deux choix) en CI | à faire |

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
