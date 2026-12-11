# Chapitre 5 — les Hautes Savanes (Kamé, 19 ans)

Source : dossier 05 v1 (validé), Claude Doc https://claude.ai/artifact/MpUxWJ7fnfiiiJLts2YLuw.
Carte : région `hautes_savanes` de `data/monde/carte.json` (rive est, au sud des Monts Voilés).

## Plan en quatre lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Huit lieux en volumes neutres, portes, départ direct, tests de lieux | PR en cours |
| 2 | Allégeance chiffrée à deux camps (Anciens, Jeunes ; province = moyenne), serment à +20, refus et seconde chance, « Ce qui a compté », écran des Serments | à faire |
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
