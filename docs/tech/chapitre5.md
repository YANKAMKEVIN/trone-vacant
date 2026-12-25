# Chapitre 5 — les Hautes Savanes (Kamé, 19 ans)

Source : dossier 05 v1 (validé), Claude Doc https://claude.ai/artifact/MpUxWJ7fnfiiiJLts2YLuw.
Carte : région `hautes_savanes` de `data/monde/carte.json` (rive est, au sud des Monts Voilés).

## Plan en quatre lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Huit lieux en volumes neutres, portes, départ direct, tests de lieux | fusionné (PR 68) |
| 2 | Allégeance chiffrée à deux camps (Anciens, Jeunes ; province = moyenne), serment à +20, refus et seconde chance, « Ce qui a compté », écran des Serments | fusionné (PR 70) |
| 3 | Combats (hyènes, la Borgne, déserteurs, garde de la Lance, Massamba sur le toit), Nafi compagne, imprégnation Vent, Kamé 12 → 20 | fusionné (PR 74) |
| 4 | Les douze étapes, quatre quêtes, Chroniques, bot (voies justice et pardon) en CI | PR en cours |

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
une quête 25,5 à 29,5 jurée, potière et mère 29,5, tout avec Issa autour de 80, promesse trahie
−7,5 refus froid ; Koffi de −35 à +22 ; Nafi ; chaque phrase), `test_oaths_screen` (ouverture, jauge, ordre,
aucun chiffre), `tools/check_data_allegeance.py` (actes et indices du récit connus).

### Valeurs par défaut [D] du lot 2

Phrases de « Ce qui a compté » hors des trois du dossier ; refus froid (« Tu nous as fait une
promesse, prince. Garde tes serments. ») après une promesse trahie ou sous zéro ; jugement de
la mère révisé : Anciens 0, Jeunes +5, Koffi −10, Nafi 0 ; « Massamba remis au village » sans
effet chiffré ; une moyenne entre deux entiers prend le cran du dessous ; Méfiante au féminin (la province) ; textes de l'écran.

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

## Lot 4 : le récit, les quêtes et le bot

35 scènes `ch5_*` (`data/recit/scenes/`), déclencheurs et personnages posés dans
`data/recit/declencheurs/<lieu>.json` (portes comprises), groupes de combat dans
`data/battle/placements/<lieu>.json`. Le drapeau `ch5.etape` nomme l'étape, `ch5.pas` la numérote
(1 à 12) pour ouvrir les portes et les quêtes dans l'ordre.

| Étape | Lieu | Scène | Ce qui s'ouvre |
|---|---|---|---|
| raccord | Cour des novices | `ch5_00_raccord` | à la fin du chapitre 4 : `heros = kame`, voyage au col |
| 1 | col des Vents | `ch5_01_col` | hyènes du replat (rôdent, on peut les surprendre) |
| 2 | Kélenga | `ch5_02_convoi`, `_assiatou`, `_koffi` | Koffi après Dame Assiatou ; voyage au soir |
| 3 | Kélenga, le soir | `ch5_03_feu` | `province.hautes_savanes`, `serments.ouverts`, foyer, quêtes et indices |
| 4 | piste | `ch5_04_nafi`, `ch5_04_traces` | Nafi : tenir la tour tout de suite ou plus tard ; hyènes du gué |
| 5 | camp | `ch5_05_camp` | combat, reddition, aveu de Bouba ; retour à Kélenga |
| 6 | falaises | `ch5_06_falaises`, `_inscription`, `_lance`, `_epreuve` | secret obligatoire, puis l'épreuve au sommet : `deblocage.vent` |
| 7 | Kélenga | `ch5_07_conseil` | choix (`ch5.choix` = `justice`, `pardon`, `mere` si la quête de la potière est finie) |
| 8 | Kélenga, la nuit | `ch5_08_nuit`, `ch5_08_promesse` | représailles ou Tribut divisé ; promesse si la peur est soupçonnée |
| 9 | abords et Grenier | `ch5_09_abords`, `_grenier`, `_issa` | grande porte (justice : deux gardes) ou caves (pardon, mère) ; Issa |
| 10 | Grenier | `ch5_10_tour` | la garde de l'escalier ; la porte de la tour |
| 11 | toit | `ch5_11_massamba` | combat, puis épargné ou remis ; promesse trahie, Issa emmené |
| 12 | Kélenga | `ch5_12_serment` | serment ou refus, Koffi seul, rêve : `chapitre5.fini` |

Quêtes (drapeaux `quete.<id>` = `en_cours`, puis l'objet, puis `finie`) : tour de guet (Nafi
rejoint l'équipe, `nafi.compagne`), fils de la potière (la fronde au gué, puis la mort de l'enfant
racontée après le camp), puits muet (le cristal au fond de la grotte des falaises), la Borgne
(Lamine, combat dans la tanière). Indices de la peur cachée : Dame Assiatou sur le fort, la fronde
du seuil, l'enfant. Chroniques : chapitre 5 dans `data/recit/chapitres.json`, 17 paragraphes et
sept visages dans `data/chroniques/chroniques.json`, deux secrets du roi (`savanes_inscription`,
`savanes_lance`).

Bots (CI) : `tools/bot.sh chapitre5_justice --depart=chapitre5_justice` (justice, tour de guet, Massamba épargné :
la province jure à 25,5) et `tools/bot.sh chapitre5_pardon --depart=chapitre5_pardon` (quêtes de la
potière et du puits, trois indices, promesse, jugement de la mère, caves, Issa délivré, Massamba
remis). Tests : `test_chapitre5_recit` (scènes, ordre des étapes, portes du choix, promesse, voies
du dossier rejouées dans l'Allégeance).

### Valeurs par défaut [D] du lot 4

Toutes les répliques hors des textes clés du dossier ; `ch5.pas` ; positions des personnages et
des déclencheurs ; l'épreuve des rafales jouée comme un combat dans l'harmattan au sommet (la
traversée au bon moment viendra avec le lot peint) ; tenir la tour de guet tout de suite ou plus
tard ; la parure « Crin de la Borgne » n'est pas encore donnée (pas de parures dans le jeu) ;
Issa emmené à la capitale dès qu'il n'est pas délivré (drapeau `ch5.issa = capitale`, pour la
partie III) ; rêve partagé réduit à un carton et une réplique ; titre « La première province » ;
cloison des caves raccourcie et table du percepteur déplacée pour ouvrir le passage vers l'escalier ;
termitière du col déplacée hors de la piste ; expérience des ennemis du chapitre doublée pour que
l'équipe passe de 12 à 20 comme le veut le dossier ; les bots partent avec l'équipe au niveau 20
et huit baumes (`debug_start/chapitre5_justice` et `_pardon`) : ils vérifient le déroulé du récit
sans dépendre du hasard des combats, l'équilibrage reste à la simulation. À vérifier en jouant :
la progression réelle (sans les objets que la simulation donne à chaque combat).

Montée de niveau réelle (fil du chapitre 8) : `tests/unit/test_chapter_levels.gd` rejoue les
combats des deux bots avec la seule expérience gagnée ; chaque combat arrive au plus un niveau sous
son réglage, et le chapitre finit à 20 ou 21. Pour cela, l'expérience des hyènes passe de 80 à
176 [D] (les trois premiers combats se jouaient deux niveaux trop bas) ; les combats du Grenier et
Massamba se jouent deux à quatre niveaux au-dessus de leur réglage (plus faciles, à juger sur téléphone).

## Combats et coins facultatifs [D]

Ajoutés le 11 décembre pour la durée de jeu, sans toucher à l'histoire :

| Coin | Lieu | Groupe | Trouvaille |
|---|---|---|---|
| L'abri du berger (replat neuf) | col des Vents (étape `col`) | `ch5_abri_hyenes` : deux hyènes, un déserteur | baume (déjà là) |
| Le champ de la lance (replat neuf, sentier relevé) | falaises du Vent (étape `falaises`) | `ch5_champ_lance` : trois lanciers | tonique (neuve, pointe de la lance) |

Le champ de la lance est sur le chemin de la lance brisée : les deux bots s'y battent ; le bot
de la Justice passe aussi par l'abri. Simulation : 100 % (visé 75 à 100 %).
