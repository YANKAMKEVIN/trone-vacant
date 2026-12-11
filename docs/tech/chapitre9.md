# Chapitre 9 — le Grand Fleuve (Kamé)

Source : dossier 09 v1, validé par Kevin le 10 décembre (les neuf questions), Claude Doc
https://claude.ai/artifact/4YHVQ3egH78HpAJ7Tarbjv. Carte : région `grand_fleuve` de
`data/monde/carte.json` (rive est, au sud) ; climat « Climats et milieux » v1, section 5.5 (chaleur
moite, état Crue au bord de l'eau et dans la mangrove).

## Plan en trois lots (même méthode que le chapitre 6)

| Lot | Contenu | État |
|---|---|---|
| 1 | Onze lieux en volumes neutres, bestiaire (bêtes du fleuve, Lance, garde de Modou), Ekwalla et Pa Eboa, 22 rencontres calibrées, Kamé 25 → 34, départ direct | PR 84 |
| 2 | Imprégnation Eau ouverte au gué, Crue et Remous, combat « Fuir » (embuscade, jamais de game over), gardes du péage qui se rendent, Modou (frappe le premier, change de garde), treuils de la tour, fumée de la salle | PR 84 (avec le lot 1) |
| 3 | Les douze étapes, trahison écrite, choix Briser la chaîne / Racheter le passage, province `grand_fleuve` (Pêcheurs, Sauniers), Yao, cinq quêtes et le secret du roi, Chroniques, bots des deux choix en CI | à faire |

## Lot 1 : les lieux

| Lieu | Fichier | Forme | Étapes du dossier |
|---|---|---|---|
| La piste du limon | `piste_limon` | route 44 × 70 m, descend de 4 m, matin | 1 (crocodiles, moustiques) |
| Itôndo | `itondo` | village sur pilotis 48 × 52 m, hub | 2, 3, 7, 9, 12 |
| La mangrove | `mangrove` | chenal 46 × 66 m | 4 (escorte), secret du roi (pirogue royale) |
| Les îles basses | `iles_basses` | levée 46 × 60 m, fromager en belvédère | 5 (Grand Crocodile, indices), quête d'Akwa |
| Le gué des Hippopotames | `gue_hippopotames` | gué 44 × 62 m, soir | 6 (l'Eau) |
| L'île aux Palétuviers | `ile_paletuviers` | passe 40 × 54 m, nuit | 8 (embuscade « Fuir ») |
| Le campement des sauniers | `salines` | digue et bassins de sel 44 × 50 m | 9 (aveu), quête du sel |
| Le péage de la Pointe | `peage_pointe` | pontons 48 × 64 m, nuit | 10 (assaut par l'eau ou cour de Yao) |
| La tour de la chaîne | `tour_chaine` | terrasse 24 × 24 m, plein air | 11 (Briser la chaîne) |
| La salle du péage | `salle_peage` | intérieur 22 × 26 m | 10, 11 (Racheter le passage) |
| Les Vannes | `vannes` | digue 40 × 66 m, monte de 3 m, nuit | grande quête |

Les neuf lieux en plein air ont un tracé (`trace`) vérifié par `tools/traces/verifier.gd`
(0 problème) : une principale, des détours qui paient (grenier à sel, pirogue royale, filet
abandonné, pirogue retournée, feu éteint, séchoir, barge de sel, niches) et des belvédères (tertre,
fromager, rocher, souche, tas de sel, vigie, bastion). Sol au ras de l'eau et nappe dessous (comme
les Lacs), sauf la piste qui descend et la digue des Vannes qui monte. Zones : boue au marais,
passerelles mouillées à Itôndo et au péage, mangrove (lente) hors du chenal, gué.

Départ direct : `--depart=grand_fleuve` (Kamé, Tidiane, Nafi et Abena niveau 25 en haut de la
piste, chapitres 1 à 8 finis). Tests : `tests/integration/test_chapitre9.gd`. Captures :
`tools/capture/capture_chapitre9.gd`.

## Lot 1 : les combats

Données : `data/battle/combattants.json` (Ekwalla, Pa Eboa, crocodile, nuée de moustiques,
hippopotame furieux, archer et harponneur de la Lance, garde du péage, garde de Modou, Grand
Crocodile des palétuviers, Grand Silure, Modou, Modou à l'embuscade), `techniques.json` (pagaie
ferrée, Remous, attaques du bestiaire), `rencontres.json` (22 combats `ch9_*`, niveaux 25 → 33),
`progression.json` (niveau visé 34 au chapitre 9). Kamé a l'Eau dans ses imprégnations ; elle
reste fermée (`verrous`) jusqu'au gué. La crue (`terrain: crue`) tient tous les combats au bord de
l'eau ; pas d'état sur la piste, aux salines, dans la cour et la salle du péage, ni à l'embuscade.

Équilibrage (simulation, 200 combats, équipe Kamé, Tidiane, Nafi, Abena ; Pa Eboa au gué et à
l'embuscade ; Ekwalla invité au Grand Silure et aux Vannes) : tous les combats dans leur
fourchette et sous 60 tours (contrôle de `test_battle_balance`) ; Grand Crocodile 92 %, Grand
Silure 82 %, Modou sur la tour 90 %, dans la salle 99 % (la voie du rachat est la plus douce). L'histoire seule mène Kamé du niveau 25 au 34 (rattrapage ×2) ; avec les
quêtes, il finit au 35 ou 36. Tests : `tests/unit/test_chapter9_bestiary.gd`.

Note : les dégâts suivent `puissance × attaque ÷ (attaque + défense)`, qui sature vite ; à ce
niveau, on règle la menace par la puissance des techniques (techniques propres au chapitre), pas
par la Force.

### Valeurs par défaut [D] du lot 1

Tailles, positions, tracés, hauteurs et trouvailles de tous les lieux ; moments par défaut (piste
au matin, gué au soir, île aux Palétuviers, péage, tour, salle et Vannes la nuit) ; toutes les
caractéristiques et puissances ; compositions des combats ; Pa Eboa à la perche et au Remous de
Coumba ; Remous d'Ekwalla en données (retire le Ralenti, Bouclier 40 sur toute l'équipe) en
plus la protection contre la montée de la crue (lot 2) ; Modou sur la tour avec un archer et les
deux treuils, dans la salle avec un garde du péage.
Le forgeron pendu du chapitre 7 s'appelle désormais Mbeng : « Ekwalla » est le compagnon du
chapitre 9.

## Lot 2 : les systèmes

| Système | Données | Code |
|---|---|---|
| Combat « Fuir » : AVANCER (toute l'équipe gagne une case ; chacun des autres alliés doit jouer avant la suivante), sortie atteinte = victoire sans expérience ; `imperdable` : jamais de défaite | `fuir: {cases, nom}`, `ouverture: "embuscade"` (rencontre) | `BattleObjective`, action `avancer` (`BattleRules`, `BattleMenu`, IA), compteur `HoldCounter` |
| Modou à l'embuscade ne descend pas sous la moitié de ses PV | `plancher: 0.5` (profil) | `Combatant.from_profile` |
| Modou frappe le premier (début du combat, début de chaque phase) ; à la moitié de ses PV, il change de garde (Garde de fer : Bouclier) et vise l'allié qui a le moins de PV | `premier`, `phases: [{seuil, nom, technique, vise}]` | `BattleBoss`, `BattleAI._weakest` |
| La chaîne tombe avec ses deux treuils (ils ne jouent jamais) : victoire même si Modou tient | `victoire_si_tombent: ["treuil"]`, `inerte` (profil) | `BattleObjective.won`, tour sauté dans `Battle.next_turn` |
| Fumée du sel : toute la salle Brouillée aux tours 16, 24, 32, 40 | `script` avec `cible: "tous"` | `BattleScript._play` |
| Remous d'Ekwalla : retire le Ralenti, Bouclier léger, et la prochaine montée de la crue épargne l'équipe | `contre_crue` (technique) | `Combatant.flood_guard`, `BattleTerrain.on_turn` |
| Gardes du péage qui se rendent à 25 % (on peut les épargner : Yao +5 au lot 3) | `reddition: 0.25` | existant (chapitre 5), résultat `rendus` |
| Imprégnation Eau ouverte au gué | `impregnation.eau` → `deblocage.eau` (`deblocages.json`) | existant |

Tests : `tests/unit/test_battle_river.gd`.

### Valeurs par défaut [D] du lot 2

Trois cases jusqu'aux pirogues ; une avancée par tour de l'équipe ; pas d'expérience pour une
fuite ; l'épreuve du gué tient 12 tours ; « change de garde » = Garde de fer (Bouclier) et rejouer
aussitôt ; les treuils (450 PV) ne jouent pas ; la fumée Brouille tout le monde quatre fois ; le
Remous protège de la seule montée suivante.
