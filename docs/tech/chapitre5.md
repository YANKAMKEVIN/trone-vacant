# Chapitre 5 — les Hautes Savanes (Kamé, 19 ans)

Source : dossier 05 v1 (validé), Claude Doc https://claude.ai/artifact/MpUxWJ7fnfiiiJLts2YLuw.
Carte : région `hautes_savanes` de `data/monde/carte.json` (rive est, au sud des Monts Voilés).

## Plan en quatre lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Huit lieux en volumes neutres, portes, départ direct, tests de lieux | fusionné (PR 68) |
| 2 | Allégeance chiffrée à deux camps (Anciens, Jeunes ; province = moyenne), serment à +20, refus et seconde chance, « Ce qui a compté », écran des Serments | PR en cours |
| 3 | Combats (hyènes, la Borgne, déserteurs, garde de la Lance, Massamba sur le toit), Nafi compagne, imprégnation Vent, Kamé 12 → 20 | à faire |
| 4 | Les douze étapes, quatre quêtes, Chroniques, bot (voies justice et pardon) en CI | à faire |

## Lot 1 : les lieux

| Lieu | Fichier | Forme | Étapes du dossier |
|---|---|---|---|
| Col des Vents | `col_des_vents` | tracé 44 × 70 m, descente de 7 m en lacets | 1 (arrivée, hyènes) |
| Kélenga | `kelenga` | village 40 × 40 m, hub | 2, 3, 7, 8 et retours |
| Piste des Termitières | `piste_termitieres` | tracé 46 × 68 m, plat, ravin de la Borgne à −1,2 m | 4, quêtes Nafi et la Borgne |
| Camp des déserteurs | `camp_deserteurs` | 30 × 30 m, lit de rivière à sec | 5 |
| Falaises du Vent | `falaises_vent` | tracé 70 × 44 m, montée de 8 m | 6 (épreuve du Vent, secret du roi, cristal) |
| Abords du Grand Grenier | `abords_grenier` | cour murée 32 × 32 m | 9 |
| Grand Grenier | `grand_grenier` | intérieur 20 × 26 m, caves à l'ouest | 9, 10 (Issa) |
| Toit de la tour | `toit_tour` | terrasse 24 × 24 m | 11 (Massamba) |

Portes (`data/recit/declencheurs/<lieu>.json`, scènes `ch5_porte_<lieu>_<porte>`), ouvertes tant
que `chapitre5.fini` n'est pas posé : col → Kélenga ; Kélenga → col (nord), piste (est),
falaises (ouest), abords (sud) ; piste → camp ; abords → Grenier par la grande porte (assaut) ou
le passage des caves (infiltration) ; Grenier → toit par l'escalier entre les piliers. Chaque porte
a son retour (test). Le passage des étapes posera les conditions au lot 4.

Tests : `tests/integration/test_chapitre5.gd` (climat, habillage, tracés valides avec une fausse
route, portes dans les deux sens, rien de solide sur une porte, une arrivée, une trouvaille ou le
départ, places de combat, budget des trois niveaux). Captures : `tools/capture/capture_chapitre5.gd`.

### Valeurs par défaut [D] du lot 1

Tailles, positions et orientations de tous les lieux, cases, greniers et murets ; hauteurs des
tracés ; trouvailles (40 et 50 cauris, baume à l'abri du berger, tonique au fond de la grotte) ;
moments (camp au soir, Grenier et toit la nuit) ; Kamé niveau 12 au départ direct, lance en Assaut,
quatre baumes. Les abords n'ont pas de milieu propre dans « Climats et milieux » : ils prennent
celui par défaut des Hautes Savanes. Grenier très sombre la nuit : éclairage à reprendre
avec l'infiltration (lot 4).

## Lot 2 : l'Allégeance chiffrée et l'écran des Serments

Règle des deux camps [D] du dossier 05 : chaque camp a sa loyauté, la province vaut leur moyenne,
le chef jure si elle atteint +20. Données `data/provinces/hautes_savanes.json` (camps, proches,
actes et leurs phrases, refus, peur cachée, technique) et `data/allegeance/crans.json` (les cinq
crans du dossier des systèmes, textes de l'écran). Logique pure `core/allegiance/` :
[ProvinceAllegiance] (moyenne, cran, acte compté une seule fois, serment, refus poli ou froid,
indices, bonus de technique), [OathsModel] (ce que montre l'écran, jamais un chiffre),
[ProvinceEvents] (étapes de récit « acte », « indice », « serment », branchées dans le
StoryDirector). Tout vit dans les drapeaux : aucune version de sauvegarde.

| Drapeau | Sens |
|---|---|
| `allegeance.hautes_savanes.anciens` / `.jeunes` | loyauté d'un camp (−100 à +100, 0 au départ) |
| `allegeance.koffi`, `allegeance.nafi` | proches (départ −20 et +30) |
| `acte.hautes_savanes.<acte>` | rang de l'acte (ordre de « Ce qui a compté ») |
| `serment.hautes_savanes` | `jure` ou `refuse` ; `serment.hautes_savanes.refus` : `poli` ou `froid` |
| `indice.hautes_savanes.<indice>`, `peur.hautes_savanes.soupcon` | peur cachée (deux indices sur trois) |
| `province.hautes_savanes`, `serments.ouverts` | la province paraît dans l'écran, l'écran s'ouvre |

Écran des Serments (`game/ui/menu/oaths_screen.gd`, médaillon du menu du royaume) : provinces à
gauche avec leur cran ; à droite le chef, la jauge des cinq crans, ce qu'on voit dans le monde,
le cran de chaque camp, le serment (ou le refus cité) et « Ce qui a compté » dans l'ordre.
Tests : `test_province_allegiance` (tableau des parcours du dossier : histoire seule 17,5 refusée,
une quête 25,5 à 29,5 jurée, potière et mère 34,5, tout avec Issa ≈ 85, promesse trahie −7,5 refus
froid ; Koffi de −35 à +22 ; Nafi ; chaque phrase), `test_oaths_screen` (ouverture, jauge, ordre,
aucun chiffre), `tools/check_data_allegeance.py` (actes et indices du récit connus).

### Valeurs par défaut [D] du lot 2

Phrases de « Ce qui a compté » hors des trois du dossier ; refus froid (« Tu nous as fait une
promesse, prince. Garde tes serments. ») après une promesse trahie ou sous zéro ; Nafi +5 au
jugement de la mère ; « Massamba remis au village » sans effet chiffré ; une moyenne entre deux
entiers prend le cran du dessous ; Méfiante au féminin (la province) ; textes de l'écran.
