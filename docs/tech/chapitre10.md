# Chapitre 10 — les Hautes Terres (Sika)

Source : dossier 10 v1, validé par Kevin le 10 décembre (les huit questions), Claude Doc
https://claude.ai/artifact/2ivxxkywdXYuCVmjGfde9j. Carte : région `hautes_terres` de
`data/monde/carte.json` (rive ouest, au nord) ; climat « Climats et milieux » v1, section 5.6
(froid sec, vent continu, Nuit glacée la nuit en plein air).

## Plan en trois lots (même méthode que le chapitre 9)

| Lot | Contenu | État |
|---|---|---|
| 1 | Dix lieux en volumes neutres, bestiaire (béliers, aigles noirs, lycaons des neiges, clan, Lance du col), Tamo, 19 rencontres calibrées, Sika 29 → 38, départ direct | PR en cours |
| 2 | Meute des lycaons, rafale du col, aigles qui visent le plus fragile, Piqué du Grand Aigle, Lien vital, Feu de berger contre la Nuit glacée | PR en cours (avec le lot 1) |
| 3 | Les douze étapes, seconde trahison (Mvondo, Akissi par lettres), choix Hospitalité / Renvoi, province `hautes_terres` (Clan, Vallées), fragment majeur, cinq quêtes et le secret du roi, Chroniques, raccord depuis la fin du chapitre 9, bots en CI | à faire |

## Lot 1 : les lieux

| Lieu | Fichier | Forme | Étapes du dossier |
|---|---|---|---|
| Le sentier des falaises | `sentier_falaises` | route 44 × 70 m, monte de 8 m, matin | 1 (béliers, aigles noirs) |
| Mbéhla | `mbehla` | bourg 50 × 50 m, village de pierre, hub | 2, 7, 8, 12 |
| La vallée des bergers | `vallee` | chemin 46 × 56 m, descend de 4 m, soir | 3, quêtes des vallées ; Sika y passe l'hiver |
| Les bergeries de pierre | `bergeries` | plateau 48 × 48 m, nuit | 4 (lycaons), tour éteinte 1 |
| Les falaises des Aigles | `falaises_aigles` | route 44 × 70 m, monte de 6 m | 5 (Grand Lycaon, le cavalier) |
| La Pierre du serment | `pierre_serment` | plateau 50 × 50 m | 6 (fragment, Grand Aigle), grande quête, secret du roi, tour éteinte 2 |
| Les crêtes des Feux-signaux | `cretes_feux` | arête 44 × 70 m, monte de 6 m | 9, tour éteinte 3 |
| Le fort du col des Vents | `fort_col` | fort 44 × 60 m, deux chemins | 10 (la porte ou la falaise) |
| La tour du Feu-signal | `tour_feu_signal` | terrasse 24 × 24 m, plein air | 11 (Ngambi, le Feu rallumé) |
| La tour de Mvondo | `tour_mvondo` | intérieur 20 × 24 m, nuit | grande quête (les lettres d'Akissi) |

Les huit lieux en plein air ont un tracé vérifié (`tools/traces/verifier.gd`, 0 problème), une
principale, des détours qui paient (abri sous la roche, enclos du clan, gué, bergerie vide, nid,
cairn, abri du veilleur) et des belvédères (corniche, colline, rocher, promontoire, bord du
plateau, tour éteinte, rocher du guet). Zones `crete_ventee` (le vent pousse) sur les corniches et
l'arête. Le fort a deux chemins vers le pied de la tour : la porte (principale, par la cour) et la
falaise (raccourci à l'ouest, deux postes). « Le col des Vents » du chapitre 5 (`col_des_vents`,
Hautes Savanes) reste un autre lieu : celui-ci s'appelle `fort_col`.

Le fragment majeur (étape 6, la nuit du coup d'État) se jouera dans un lieu du prologue, avec
l'habillage des rêves (lot 3).

Départ direct : `--depart=hautes_terres` (Sika, Ndèye, Coumba et Yandé niveau 29 au pied du
sentier, chapitres 1 à 9 finis). Tests : `tests/integration/test_chapitre10.gd`. Captures :
`tools/capture/capture_chapitre10.gd`.

## Lot 1 : les combats

Données : `data/battle/combattants.json` (Tamo ; bélier sauvage, aigle noir, lycaon des neiges,
Grand Lycaon, collecteur du clan, frère de Tamo, soldat du fort, archer du col, la capitaine
Ngambi, le Grand Aigle d'ardoise à l'épreuve), `techniques.json` (bâton ferré, Feu de berger,
Piqué du Grand Aigle, Lien vital, attaques du bestiaire), `rencontres.json` (19 combats `ch10_*`,
niveaux 29 → 35), `progression.json` (niveau visé 38 au chapitre 10). Sika apprend le Piqué et le
Lien vital à la Pierre du serment (`technique.pique_aigle`, `technique.lien_vital` dans
`deblocages.json`) ; la Foudre reste fermée tout le chapitre (gardée pour le chapitre 11). La Nuit
glacée tient les combats de nuit en plein air (bergeries, laine des veuves).

Équilibrage (simulation, 200 combats ; équipe Sika, Ndèye, Coumba, Tamo et Yandé en réserve à
partir des bergeries ; Tamo seul contre son frère) : tous les combats dans leur fourchette et sous
60 tours. Grand Lycaon 78 %, Ngambi 71 %, la meute de quatre lycaons 89 %. L'histoire seule mène
Sika du niveau 29 au 38 (rattrapage ×2), avec les quêtes 39.

## Lot 2 : les systèmes

| Système | Données | Code |
|---|---|---|
| Meute : à trois lycaons debout ou plus, chacun frappe ×1,25 | `meute: {seuil, degats}` (profil) | `HighlandRules.damage_mult` |
| Rafale du col : tous les 3 tours de table, le vent repousse un allié dans la file (un tour) | `rafale: {tous, recul, nom}` (rencontre) | `HighlandRules.on_turn` (via `BattleTricks.on_turn`) |
| Aigles noirs : visent l'allié à la plus faible Défense | `vise: "fragile"` (profil) | `BattleAI._attack` |
| Piqué du Grand Aigle : tout le rang arrière ennemi (le rang avant s'il est vide), une fois par combat | `cible: "ennemis_arriere"` | `BattleTargeting.resolve` |
| Lien vital : ce que l'ennemi perd, l'allié le plus blessé le gagne | `vol_de_vie` (technique) | `BattleResolver._drain` |
| Feu de berger : 3 tours de table sans Nuit glacée pour l'équipe, Bouclier léger | `feu_de_camp` (technique) | `BattleTerrain.light_fire`, `warmed` |
| Collecteurs qui se rendent à 25 %, frère de Tamo qui cède à 40 % | `reddition` | existant |
| Épreuve du Grand Aigle : tenir 8 tours, il ne tombe pas | `tenir`, `inabattable` | existant (chapitre 8) |

Présentation : bannières « La rafale du col » et « Feu de berger », mots « Repoussé » et « Lien
vital ». Tests : `tests/unit/test_battle_highlands.gd`, `test_chapter10_bestiary.gd`.

### Valeurs par défaut [D] des lots 1 et 2

Tailles, positions, tracés, hauteurs et trouvailles de tous les lieux ; moments par défaut
(sentier au matin, vallée au soir, bergeries et tour de Mvondo la nuit, le reste de jour) ; toutes
les caractéristiques et puissances ; compositions des combats ; Tamo niveau 30, protecteur au
bâton ferré, actif dès les bergeries (Yandé en réserve dans la simulation) ; « le rang arrière » de
l'équipe lu comme l'allié le moins protégé (l'équipe n'a pas de rangs à l'écran) ; la rafale
repousse dans la file au lieu de changer de rang ; le Lien vital choisit lui-même l'allié (le plus
blessé) ; le Feu de berger protège toute l'équipe ; le Piqué frappe le rang avant quand le rang
arrière est vide ; Ngambi avec un archer, le Grand Lycaon avec un lycaon ; la Nuit glacée est
écrite par la rencontre (de nuit) : un combat de jour (après « Attendre ») viendra avec le lot 3.
