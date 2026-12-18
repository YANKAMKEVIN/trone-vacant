# Combat actif (11 décembre 2026, travail de Codex repris par Claude)

Demande de Kevin : rapprocher le tour par tour du jeu de celui d'Expedition 33, avec timing
à l'attaque, défenses actives et mise en scène, d'abord sur une branche Codex, fusionnée le 11 décembre.
Référence de mécanique : [présentation officielle de Sandfall](https://www.expedition33.com/post/your-first-look-at-gameplay-from-clair-obscur-expedition-33).

Le système conserve les équipes, l'Énergie, les techniques et l'Allégeance d'Ekondo.

## Attaquer

Après le choix de l'action et de la cible, le directeur joue l'élan du clip, les déplacements,
la caméra et les effets existants. Un cercle se resserre ; toucher l'écran ou E/Espace/Entrée
à l'impact donne un jugement. Le premier toucher seul compte : le martèlement ne le remplace pas.
Les techniques à plusieurs coups demandent plusieurs touches (trois au plus [D]). Les liées
annoncent un timing avant leur impact cinématique, avec leurs deux personnages.

`BattleTiming` (`core/battle/battle_timing.gd`) juge les écarts et calcule le multiplicateur ;
`AttackWindow` affiche le rythme ; `AttackTurn` relie les touches au directeur. La résolution
logique n'a lieu qu'une fois, après les jugements. Chaque résultat est gardé dans
`BattleAction.timing` et dans le journal ; relire les mêmes décisions reproduit les dégâts.

Valeurs [D] dans `data/battle/timing.json` : parfait ±65 ms, bien ±160 ms, compensation 30 ms ;
dégâts ×1,25 / ×1,10 / ×1 pour parfait / bien / raté. Plusieurs jugements donnent leur moyenne.
Un échec de timing conserve les dégâts de base. Les soutiens et objets gardent leur fonctionnement.

## Défendre et mettre en scène

Les parades, esquives, sauts, feintes et contre-attaques reposent sur `BattleDefense` et
`PartitionPlay`. Chaque coup ennemi annonce maintenant sa place dans l'enchaînement ; les coups
au sol portent une annonce SAUTEZ. Une contre-attaque requiert de parer parfaitement toute la
séquence (et de sauter ses coups au sol). La caméra se place derrière le défenseur au tour ennemi,
et garde le cadrage d'attaque pour les séquences offensives. Les délais du directeur appartiennent
à la scène : la quitter annule leur continuation.

Les modes Large / Très large élargissent aussi les fenêtres offensives. Auto ne réclame aucun
toucher offensif et conserve la défense automatique existante. Les mouvements réduits et le
mode gaucher restent pris en compte. Textes français/anglais.

## Automatisation et validation

Les bots narratifs utilisent leurs soins du sac (sous la moitié des PV, jamais avant un repos
prévu au foyer, [D]) et parent les vraies attaques. Les entraînements
n'utilisent pas ces parades et ne modifient pas les PV de la partie, conformément à leur règle
« sans conséquence ». Les simulations d'équilibrage restent sans défense ni bonus de timing
par défaut. Un bot qui finit pendant un fondu compare le fichier à la destination engagée.

Captures : `tools/capture/capture_combat_actif.gd` (1170×540 = référence S24 2340×1080).
Tests : `test_battle_timing`, `test_attack_window`, `test_attack_turn`, `test_battle_health`,
`test_bot_care`, `test_audit_progression` et les suites existantes de défense/partitions.

À juger sur téléphone : sensation et difficulté des timings, lisibilité pendant les gestes,
confort du pouce en ×1/×2, chaleur/fluidité sur S24 puis A53. Aucun nouveau modèle ni animation
n'a été généré ; ce lot met en jeu les clips et effets déjà présents. La branche ne doit pas
être fusionnée avant la validation de Kevin.


## Duel adulte à la lance — présentation ciblée (18 décembre)

`AdultSpearDuel3D` ne s’active que pour le modèle adulte réel, à la lance, seul contre un
`garde_essomba` en 3D. Enfant, groupes, autres armes, cibles basses et 2D gardent leur sélection.
Les profils `data/battle/duel_adulte_*.json` pilotent la garde, les trois gestes et les défenses.
Clips cuits une fois par modèle : source conservée, bras résolus sur une même hampe, jambes
reprises par les appuis. La portée vient du fer réel au marqueur, dans le repère du personnage.
L’approche est terminée avant l’horloge offensive ; le corps reste sur place jusqu’à la fin
de la récupération, puis se retire. Le petit contrôleur `AdultSpearClock3D` avance le vrai
AnimationTree et restitue son mode initial ; une chute remplace le geste sans remise en garde.
Les réactions reçoivent l’identité de l’attaque au contact et s’annulent à la chute.

Les fenêtres offensives et défensives, leurs jugements, coûts et résolutions restent ceux
d’`AttackTurn`, `DefenseTurn` et `Battle.perform`. Tests réels en ×1/×2, puis deux films distincts :
mêmes quatre actions sans FX pour comparer les corps ; échange complet avec vraie esquive
jugée et victoire. [Suivi, preuves et limites](../qa/duel-adulte-journee-3d.md).
