# Chapitre 14 : le siège

Dossier 11 (v1, validé par Kevin le 9 décembre), sections 6.1 à 6.3, 7 et 9 ; Claude Doc
https://claude.ai/artifact/S9BAmfX6uGNdpW3rQG1bN9. Les deux héros ensemble, niveaux 51 → 55.

**Deux moitiés, deux fils** (Kevin garde quatorze chapitres, 11 décembre) : cette moitié joue le
conseil de guerre, la plaine (bataille d'armée, seconde trahison, Bakary, Modou) et la brèche
(front divisé, Kouassi, Bakary vaincu ou rallié, l'être cher, Étondè), jusqu'à la jonction des
fronts dans la grande cour. La seconde moitié (palais, Les Deux Moitiés, duel, cour à l'aube,
épilogues) est dans `docs/tech/chapitre14_palais.md`.

## Lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Force de l'armée, fin et être cher (logique pure), bataille des trois couloirs, placement du conseil, simulation des seuils | fusionné (PR 96) |
| 2 et 3 | Lieux en volumes neutres, bestiaire du siège et combats calibrés, écrans du conseil et de la bataille, front divisé, récit des cinq temps, départs directs, bot des trois fins en CI | PR en cours |

## L'armée (lot 1)

`data/armee/armee.json`, [ArmyForce] : chaque source devient une bannière au conseil, avec ses
mots (« le joueur voit toujours pourquoi, jamais combien »).

| Source | Force | Lu dans |
|---|---|---|
| Province jurée / favorable / neutre ou méfiante / hostile | 3 / 1 / 0 (siège vide) / 0 et une unité chez Essomba | `serment.<province>`, `allegeance.<province>.<camp>` ([ProvinceAllegiance]) |
| Frère neutre (Koffi, Yao) rejoint / à l'écart / chez Essomba | 2 / 0 / 0 et une unité chez Essomba | `ch13.<frère>` (chapitre 13), sinon `allegeance.<frère>` (≥ 40, ≥ 0, en dessous) |
| Bakary | 3 | `bakary.change_de_camp` (chapitre 12) |
| Unité des Monts [D] | 1 | `serment.tidiane` (chapitre 2) |
| Unité des Veilleuses | 1 | `unite.veilleuses` (chapitre 12) |
| Unité de Kossa [D] | 1 | `kossa.digue_reparee` (chapitre 4) |
| Seconde trahison | −3 sur la plaine | `seconde_trahison_dejouee` (chapitre 10) absent et Hautes Terres jurées ou favorables [D] |

Le conseil montre la force sans la trahison (c'est la seule surprise, celle qu'on n'a pas su
prévenir) ; la fin la compte.

## La fin et l'être cher (lot 1)

`data/armee/fins.json`, [SiegeEnding] : couronnement à 18 et au moins un frère gagné, prix fort de
10 à 17 (ou 18 sans frère), exil sous 10. L'être cher : la loyauté la plus basse parmi les
compagnons de l'équipe et les frères ralliés, jumeaux et Bakary exclus [D] ; à égalité, celui qui
a rejoint le plus tôt (liste `ordre`). Loyauté de départ : +30 pour un compagnon, celle de la
province pour un proche décrit, −20 pour un frère.

**[D] La fin s'écrit une fois à l'entrée de la brèche**, pas à l'entrée du palais (7.3) :
l'être cher tombe à la brèche, il faut donc la connaître avant ; après la plaine, la force ne
bouge plus. `SiegeEnding.write_once` n'écrit jamais deux fois.

Simulation : `godot --headless --path . -s tools/sim/sim_fins.gd` (toutes les combinaisons). Avec
les cinq provinces décrites (avant les Hautes Terres) : couronnement 37 % quand les cinq sont
jurées, 20 % à quatre, 6 % à trois ; aucun couronnement sous deux jurées. À re-simuler quand les
six provinces seront écrites (dossier 11, 7.2).

## La bataille de la plaine (lot 1)

`data/armee/bataille.json`, [SiegeBattle] (pas fixes, rejouée à l'identique) et [WarCouncil]
(placement). Tous les chiffres [D].

- Trois couloirs (gauche, centre, droite), terrain de 0 (perdu) à 100 (au pied des murs), 50 au
  départ ; l'équipe des jumeaux tient le centre (force 2).
- Chaque seconde : 0,35 par point de force des unités du couloir, plus l'ordre, moins la pression
  (1,6, +0,3 par unité chez Essomba, −0,04 par point de force au-dessus de 10).
- Ordres : AVANCER (+0,6), TENIR (ne recule pas, n'avance pas), CHARGER (+2,2 pendant 12 s, puis
  10 s d'épuisement à −1,2), SOUTENIR (tient, +0,8 à chaque voisin). Ordre de départ : avancer.
- 90 s. La seconde trahison frappe à 54 s : l'unité des Hautes Terres quitte son couloir, qui
  recule de 20.
- La bataille ne se perd jamais : un couloir tombé à 0 est perdu pour de bon et met une unité
  ennemie de plus à la brèche (`ch14.couloir_perdu`).
- Placement : `conseil.<unité>` = gauche | centre | droite | camp ; automatique sinon (la plus
  forte au couloir le moins tenu, le centre d'abord) ; une seule unité garde le camp.

## Lieux et combats (lot 2)

Volumes neutres [D], région « capitale » de la carte. Les combats sont tous lancés par les scènes
(`sur_demande`) ; chiffres calibrés par `tools/sim/sim_combat.gd` (200 combats).

| Lieu | Taille, moment | Combats (`data/battle/placements/<lieu>.json`) |
|---|---|---|
| `plaine_siege` | 48 × 56 m, jour ; murs au nord, pont-levis, trois couloirs | `ch14_plaine_centre` (100 %), `ch14_modou` : Kamé seule, Modou à genoux = victoire (100 %) |
| `breche_sud` | 30 × 34 m, soir ; le mur sud ouvert, torches | `ch14_breche` (100 %) ou `ch14_breche_renfort` si un couloir est perdu (99 %), `ch14_bakary` s'il n'a pas changé de camp (100 %) |
| `porte_fleuve` | la tour de la chaîne refaite, soir | `ch14_porte_montee` (100 %), `ch14_kouassi` avec Bakary (100 %) ou `ch14_kouassi_seule` (100 %) ; 30 à 57 tours en moyenne (le test d'équilibre en veut 60 au plus) |

Bestiaire (`data/battle/combattants.json`) : soldat, archer et porte-bouclier du siège (52 à 54),
Modou (53), Bakary (54), Kouassi (55, deux phases). Bakary rallié rejoint l'équipe sous `bakary_allie` (profil d'allié niveau 30 + croissance, sabre, comme Koffi et Yao) ; `bakary` reste l'ennemi inabattable du chapitre 12. Niveau visé en fin de chapitre : 55.

## Écrans, front divisé et récit (lot 3)

- **Conseil** (`{"evenement": "conseil"}`, [WarCouncilScreen]) : une bannière par source avec
  ses mots, les sièges vides nommés, un bouton par unité qui fait tourner sa place (gauche,
  centre, droite, camp), « À L'AUBE » ferme et pose `ch14.siege_vide` s'il en reste un.
- **Bataille** (`{"evenement": "bataille", "jusqu_a": 40}`, [SiegeBattleScreen]) : trois jauges
  et les quatre ordres ; la bataille avance jusqu'au moment donné puis la scène reprend (la
  mêlée du centre à 40 s, la trahison et la fin à 90 s). [ArmyLayer] garde la même bataille.
- **Front divisé** ([SplitFront], événements `front`, `rejonction`, [ArmyEvents]) : Kamé mène
  seule face à Modou, puis la brèche ; Alma la porte du fleuve, avec Bakary s'il est rallié.
  L'équipe de l'autre front est gardée dans `front.equipe` et revient à la jonction (sans ceux
  qui sont tombés). `HeroSwitch.sync` ne réunit pas les équipes tant que le front est divisé.
- **Fin** (`{"evenement": "fin"}`) : écrite à la sortie de la plaine (et relue à l'entrée de la
  brèche après un rechargement). `{"evenement": "tombe"}` retire l'être cher de l'équipe et pose
  `mort.<id>`. Les répliques nomment la personne par `{nom:<drapeau>}` ([StoryText]).
- Scènes `ch14_01_conseil` (au camp, à l'arrivée ou à la grande tente) → `ch14_02_plaine` →
  `ch14_03_breche` → `ch14_04_porte` (Étondè tombe si le Grand Fleuve a juré) →
  `ch14_05_jonction` (grande cour, éclairage « siege »).
- Départs directs `chapitre14` (prix fort, Ndèye), `chapitre14_couronnement`, `chapitre14_exil`,
  `chapitre14_breche` : équipe commune au niveau 51, loyautés de fin du chapitre 13 [D].

## Drapeaux échangés avec les autres chapitres

Lus (chapitre 13, accord du 11 décembre) : `chapitre13.fini` (au camp, le matin, après le retour
de Sékou), `ch13.koffi` et `ch13.yao` (rejoint | ecart | essomba), `ch13.sekou=revenu`,
`objet.testament`, `objet.lettre_essomba`, `preuve.sage_femme`. Chapitre 12 : `bakary.change_de_camp`,
`mariam.liberee`, `unite.veilleuses`, `awa.rejoint`. Chapitre 10 : `seconde_trahison_dejouee`.

Posés pour la seconde moitié (palais) : `fin.issue` (couronnement | prix_fort | exil), `fin.force`,
`fin.etre_cher` (prix fort), `fin.etre_cher_blesse` (les deux autres fins), `mort.<id>`,
`ch14.bakary` (rallie | vaincu), `ch14.modou=tue`, `ch14.kouassi=tue`, `ch14.etonde=tombee` (si
le Fleuve a juré), `ch14.ouvre` (kame | alma), `ch14.couloir_perdu` (nombre), puis
`ch14.siege=fini` et `ch14.etape=palais` à la jonction, équipe commune reformée. Le palais part
de `grande_cour.ch14_palais.json` (`ch14.siege=fini & !ch14.palais`) et pose `chapitre14.fini`
après l'épilogue.

## Tests

`tests/unit/test_army_force.gd` (sources, frères, Bakary, unités de cœur, trahison),
`tests/unit/test_siege_ending.gd` (chaque seuil, chaque égalité de l'être cher, écrite une fois),
`tests/unit/test_siege_battle.gd` (placement, couloirs, ordres, trahison, déterminisme).
`tests/unit/test_split_front.gd` (partage, rejonction, tombés), `tests/unit/test_chapter14_story.gd`
(voix, fin avant la brèche, l'être cher à la jonction), `tests/integration/test_chapitre14.gd`
(lieux, points de passage, places de combat, budget, départs directs, trois fins).
Bots : `tools/bot.sh chapitre14 --depart=chapitre14` (et `_couronnement`, `_exil`), job CI
« Bot (chapitre 14) ».
