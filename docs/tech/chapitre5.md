# Chapitre 5 — les Hautes Savanes (Kamé, 19 ans)

Source : dossier 05 v1 (validé), Claude Doc https://claude.ai/artifact/MpUxWJ7fnfiiiJLts2YLuw.
Carte : région `hautes_savanes` de `data/monde/carte.json` (rive est, au sud des Monts Voilés).

## Plan en quatre lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Huit lieux en volumes neutres, portes, départ direct, tests de lieux | fusionné (PR 68) |
| 2 | Allégeance chiffrée à deux camps (Anciens, Jeunes ; province = moyenne), serment à +20, refus et seconde chance, « Ce qui a compté », écran des Serments | PR en cours |
| 3 | Combats (hyènes, la Borgne, déserteurs, garde de la Lance, Massamba sur le toit), Nafi compagne, imprégnation Vent, Kamé 12 → 20 | PR en cours |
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

## Lot 3 : les combats et Nafi

Mécaniques nouvelles (logique pure, `core/battle/`), toutes en données :

| Règle du dossier | Donnée | Code |
|---|---|---|
| Les déserteurs se rendent à 25 % de leurs PV | `reddition: 0.25` (combattant) | `BattleResolver.hurt` : événement `reddition`, `Battle.surrendered()`, résultat `rendus` |
| Renfort à la moitié des PV (cor de Massamba, la Borgne), jamais plus de quatre ennemis | `renfort: {seuil: 0.5}` (combattant) ; l'ennemi appelé attend dans la rencontre avec `renfort: true` | `Battle.call_reinforcement` ; un renfort jamais appelé ne donne pas d'expérience |
| Le Tambour de guerre fait avancer un allié et lui donne de l'Énergie ; Hurlement ; Ordre de la Lance | `avance` (part du délai) et `energie` d'une technique | `TurnQueue.pull_forward` (aussi pour la rafale) |
| Rafales sur le toit tous les trois tours | `terrain: "harmattan"` (rencontre) | `Battle.create` pose l'état de terrain écrit par la rencontre |
| Poussière d'harmattan : Ralentis deux tours, +25 % Favorable ou Jurée | `effets: [{ralenti, tours: 2}]` | `Battle.technique_mults` ← `ProvinceAllegiance.technique_mults(flags)` |
| Faiblesse de Massamba : le Vent | `faiblesses: ["vent"]` | révélée au premier coup |

Bestiaire : hyène, la Borgne, déserteur affamé, chef des déserteurs, lancier et garde au
bouclier de la Lance, tambour de guerre, Massamba. Nafi : fronde, Pierre aveuglante (Ralenti),
Double jet, Poussière d'harmattan. Kamé reçoit l'imprégnation Vent (`deblocage.vent`, étape 6).
Niveau visé du chapitre : 20. Dix rencontres `ch5_*`, équipe Kamé, Tidiane, Éla, Boué (Nafi à la
place de Boué après la tour de guet) ; simulation (200 combats) : hyènes 92,5 et 98,5 %, tour de
guet 87,5 %, la Borgne 79 %, camp 89,5 %, falaises 87,5 %, abords 91 %, caves 100 %, tour 91 %,
Massamba 87,5 % (≈ 58 tours de table).

### Valeurs par défaut [D] du lot 3

Toutes les caractéristiques, techniques et compositions ; l'équipe du chapitre (le dossier
l'attend du dossier des chapitres 1 et 2) ; renfort à mi-délai ; Tambour : avance de 0,6 délai et
+20 d'Énergie ; Ordre de la Lance : avance d'un délai ; Nafi au niveau 14 ; équipe des
combats de 13 à 17.
