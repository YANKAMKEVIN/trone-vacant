# Chapitre 14 : le siège

Dossier 11 (v1, validé par Kevin le 9 décembre), sections 6.1 à 6.3, 7 et 9 ; Claude Doc
https://claude.ai/artifact/S9BAmfX6uGNdpW3rQG1bN9. Les deux héros ensemble, niveaux 51 → 55.

**Partage avec le chapitre 15** (accord des deux fils du 11 décembre, soumis à Kevin) : le dossier
11 ne connaît que quatorze chapitres ; sa section 6 est coupée en deux. Le chapitre 14 joue le
conseil de guerre, la plaine (bataille d'armée, seconde trahison, Bakary, Modou) et la brèche
(front divisé, Kouassi, Bakary vaincu ou rallié, l'être cher, Étondè), jusqu'à la jonction des
fronts dans la cour du palais. Le chapitre 15 (`docs/tech/chapitre15.md`, autre fil) joue le
palais (Ebongué, Ngono, Akissi), Les Deux Moitiés, le duel, la cour à l'aube et les épilogues.

## Lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Force de l'armée, fin et être cher (logique pure), bataille des trois couloirs, placement du conseil, simulation des seuils | PR en cours |
| 2 | Lieux en volumes neutres (plaine du siège, brèche du mur sud, porte du fleuve, cour du palais), bestiaire du siège, combats calibrés (Modou, Bakary, Kouassi, gardes), départ direct | à venir |
| 3 | Écrans du conseil de guerre et de la bataille, récit des trois temps, raccord depuis le chapitre 13, Chroniques, bot des trois fins en CI | à venir |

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

## Drapeaux échangés avec les autres chapitres

Lus (chapitre 13, accord du 11 décembre) : `chapitre13.fini` (au camp, le matin, après le retour
de Sékou), `ch13.koffi` et `ch13.yao` (rejoint | ecart | essomba), `ch13.sekou=revenu`,
`objet.testament`, `objet.lettre_essomba`, `preuve.sage_femme`. Chapitre 12 : `bakary.change_de_camp`,
`mariam.liberee`, `unite.veilleuses`, `awa.rejoint`. Chapitre 10 : `seconde_trahison_dejouee`.

Posés pour le chapitre 15 : `fin.issue` (couronnement | prix_fort | exil), `fin.force`,
`fin.etre_cher` (prix fort), `fin.etre_cher_blesse` (les deux autres fins), `ch14.bakary`
(rallie | vaincu), `ch14.modou=tue`, `ch14.kouassi=tue`, `ch14.etonde=tombee` (si le Fleuve a
juré), `ch14.ouvre` (kame | alma), `ch14.couloir_perdu` (nombre), et `chapitre14.fini` dans la
cour du palais, équipe commune reformée. Le chapitre 15 part d'un déclencheur de la cour
(`chapitre14.fini & !ch15.etape` → `ch15_00_raccord`).

## Tests

`tests/unit/test_army_force.gd` (sources, frères, Bakary, unités de cœur, trahison),
`tests/unit/test_siege_ending.gd` (chaque seuil, chaque égalité de l'être cher, écrite une fois),
`tests/unit/test_siege_battle.gd` (placement, couloirs, ordres, trahison, déterminisme).
