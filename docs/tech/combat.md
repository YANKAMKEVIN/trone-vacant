# Combat d'équipe (phase 2, jalon C)

Application du dossier des systèmes v0 (https://claude.ai/artifact/MyLVCaz9Eqa1BHaJfzjfG6,
« Combat d'équipe », « Kamé », « Sika / Alma », « Attaques liées ») et de la bible UI/UX v0
(« Combat »). Plan de production : phase 2, point 4 « Combat d'équipe v1 ». Il ne dépend d'aucun
autre jalon (le dossier des systèmes est validé) ; le prologue (point 3) en a besoin pour le
combat de Kamé et Fatou.

## Architecture

| Couche | Fichiers | Rôle |
|---|---|---|
| Données | `data/battle/` : `regles`, `combattants`, `techniques`, `postures`, `impregnations`, `effets`, `objets`, `rencontres` | tous les chiffres [D] ; `tools/check_data.py` vérifie les références |
| Logique pure | `core/battle/` | [Battle] (déroulé), [TurnQueue] (file à la FFX), [BattleFormula] (dégâts, soins, durées), [BattleResolver] (coups, Bouclier, Lié, Riposte, protection), [BattleStatus] (effets), [BattleTargeting] (rangs, Voilé), [BattleRules] (ce qui est permis, postures, objets, changer, fuir), [BattleMenu] (ce que l'écran propose), [BattleAI] (ennemis, équipe moyenne), [BattleSim] (équilibrage) |
| Présentation | `game/battle/` | [BattleScene] (boucle), [BattleStage] (3D, gestes), [BattleHud] (interface), [TurnOrderBar], [TeamCard], [EnemyPlate], [ActionPanel], [GaugeBar], [EffectRow] ; `game/ui/ui_style.gd` (panneaux à coins coupés, polices) |

La logique ne connaît pas l'écran : chaque appel ([method Battle.next_turn],
[method Battle.perform]) renvoie des **événements** (`tour`, `action`, `degats`, `soin`, `effet`,
`tombe`, `fin`…) que la présentation joue dans l'ordre. Le hasard passe par la graine du combat ;
l'IA a sa propre graine. **Même graine + mêmes décisions = même combat** (test
`test_same_seed_and_choices_replay_identically`).

## Règles appliquées (dossier des systèmes)

File des tours visible (délai = 1000 ÷ Vitesse × 0,75 / 1 / 1,25), camps mêlés, Ralenti et
Commandement visibles aussitôt dans la file ; avantage et embuscade ; dégâts = puissance ×
attaque ÷ (attaque + défense) × multiplicateurs plafonnés à ×3, ±5 %, 5 % de critiques ×1,5 ;
Énergie 40 / +10 / +15 / +25 / 100 ; neuf effets (Brûlure, Paralysie et son immunité, Ralenti,
Armure brisée, Bouclier, Voilé, Lié, Protégé, Riposte) et Purifié ; Volonté qui raccourcit les
effets ; trois armes et leurs techniques, trois postures, imprégnations (dont le Souffle du roi,
faiblesse de tout ennemi ordinaire) ; voies d'Alma (Soin, Éveil, Vision, Rempart, Voile, Lien,
Foudre) et Recueillement ; attaque liée (Lance d'orage : les deux paient, l'autre recule, trois
tours de recharge) ; rangs avant et arrière (la lance et les voies à portée atteignent le second
rang) ; faiblesses révélées au toucher ou par Vision, gardées comme un bestiaire ; quatre actifs
et des remplaçants (changer, entrée automatique) ; fuite impossible contre un combat de
l'histoire ; les tombés se relèvent à 1 PV après une victoire.

## Interprétations [D] (à confirmer en jouant)

- **Posture, arme** : changer prend le tour, comme une action rapide (×0,75). **Imprégnation**
  en combat : action normale.
- **Commandement** : +10 % de Vitesse et +5 d'Énergie pour les **autres** alliés.
- **Garde** : Kamé prend à la place de l'allié le plus faible les coups qui le visent seul, avec
  −30 % ; les attaques de zone ne sont pas détournées.
- **Lié** : le partenaire encaisse en plus la moitié de chaque coup (sans rebond).
- **Esprit** contre **Volonté** pour les dégâts de voie ; soins et Bouclier = puissance × Esprit ÷
  (Esprit + 30).
- **Voilé** : aucune attaque ne le vise, même de zone.
- **Changer** et **Fuir** sont en bas de la liste OBJETS (la bible ne leur donne pas de place).
- Avantage : l'équipe joue d'abord, les ennemis reculent d'une demi-attente.
- Ennemis : technique 45 % du temps s'ils peuvent la payer ; cible la plus blessée une fois sur deux.

## Équilibrage

`godot --headless --path . -s tools/sim/sim_combat.gd -- --combats=300` joue chaque rencontre
avec une « équipe moyenne » (IA) et compare la part de victoires à `victoire_visee`.
`test_battle_balance` bloque la CI si une rencontre sort de sa fourchette (200 combats).
Au 9 décembre : essai des gardes ≈ 75 %, essai du capitaine ≈ 82 %.
La règle « perdue par une équipe 8 niveaux en dessous » attend la croissance par niveau (phase 3).

## Lancer et vérifier

```bash
tools/test.sh -f battle                                  # 60 tests (logique, données, équilibre, écran)
tools/bot_combat.sh essai_gardes                         # le vrai jeu joue une rencontre (en CI)
godot --path . -- --combat=essai_gardes                  # jouer la rencontre (rejouée à chaque fin)
xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/capture/capture_combat.gd   # captures
```

Sur le téléphone (APK debug) : `--combat=essai_gardes` dans `user://lancement.txt`
(`tools/profile_device.sh` sait l'y déposer).

## Lot suivant (combat v1, suite)

1. Combat **sur place** dans le lieu de la rencontre : ennemis visibles en exploration, éclat
   braise et 0,8 s de ralenti à l'entrée, Avantage / Embuscade selon qui touche le premier.
2. Sensation des coups : arrêt sur l'impact, ralenti sur les coups décisifs, caméra qui serre les
   attaques liées (2 s au plus, accélérables), animations Mixamo de combat de Kamé.
3. Réglage de vitesse ×1 / ×1,5 / ×2 et combat rapide ×3 contre les ennemis déjà vaincus.
4. Vision qui montre aussi la prochaine action ennemie (icône au-dessus de lui) ; voie Appel.
5. Fin : panneau de résultats ; défaite → retour à la dernière sauvegarde. Les objets, PV et
   bestiaire entreront dans la sauvegarde (v2), **validée seule**.
6. Les combats de l'histoire (prologue : Kamé et Fatou) viennent avec le dossier du prologue.
