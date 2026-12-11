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
| Présentation | `game/battle/` | [BattleScene] (boucle), [BattleStage] (3D, gestes, secousse, ralenti), [BattleHud] (interface, bouton de vitesse), [ResultsPanel] (bilan), [EncounterField] (ennemis visibles et combat sur place), [TurnOrderBar], [TeamCard], [EnemyPlate], [ActionPanel], [GaugeBar], [EffectRow] ; `game/ui/ui_style.gd` (panneaux à coins coupés, polices) |
| Mise en scène | `data/battle/presentation.json`, `data/battle/placements/<lieu>.json` | vitesses, arrêt sur l'impact, secousse, ralentis, caméra, terrain ; gardes de chaque lieu et leur guet |
| Réglages du joueur | [BattleSettings] → `user://combat.json` | vitesse ×1 / ×1,5 / ×2, mouvements réduits ; un fichier abîmé redonne les valeurs par défaut |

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

- **Posture, arme** : changer prend le tour, comme une action rapide (×0,75), **confirmé par
  Kevin le 9 décembre**. **Imprégnation** en combat : action normale. Les trois se règlent dans
  `regles.json` → `changements` (poids, `prend_le_tour` ; sans prendre le tour : une fois par tour).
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

## Combat sur place (lot 2)

Les ennemis montent la garde **là où ils combattront** (`data/battle/placements/<lieu>.json`,
nœud « Rencontres » ajouté par `Place`). Leur guet ([EncounterWatch], logique pure) : un regard de
6 m sur ±35° qui balaie de ±40° en 6 s.
- Kamé arrive au contact (1,4 m) sans être vu : **Avantage**.
- Le guet le voit : combat **normal**, ou **Embuscade** s'il lui tournait le dos (> 110°).

L'entrée : éclat braise sur les ennemis, 0,8 s de ralenti, bandeau. Kamé, son joystick et sa
caméra s'effacent ; le terrain se pose au centre donné, dans la lumière du lieu, avec une caméra
propre au lieu (recul de 6,8 m dans la nef). Ensuite :
- victoire : drapeau `combat.<id>`, sauvegarde, le groupe ne revient plus ;
- fuite : le groupe reste, avec 4 s de répit ;
- défaite : retour à la dernière sauvegarde (rechargement de la scène).

Dans la salle du trône, les gardes de la nef n'apparaissent qu'avec le drapeau
`essai.combat_sur_place`, posé par `--depart=salle_du_trone_combat` : la salle du socle, ses
captures et son bot restent inchangés en attendant les combats du prologue.

**Sensation** : arrêt sur l'impact de 0,07 s ; secousse de caméra 0,05 (coup) ou 0,14 (critique) ;
ralenti 0,3 pendant 0,35 s quand un ennemi tombe ; tout cela est coupé par « mouvements réduits ».
Vitesse ×1 / ×1,5 / ×2 (bouton en haut à droite, gardée) : elle n'accélère que les animations,
le temps de réflexion reste illimité. **Bilan** : résultat, tours, PV de l'équipe, faiblesses
connues ; « Continuer », ou « Reprendre » en défaite.

## Lancer et vérifier

```bash
tools/test.sh -f battle,encounter                        # logique, données, équilibre, écran, combat sur place
tools/bot_combat.sh essai_gardes                         # le vrai jeu joue une rencontre (en CI)
tools/bot.sh salle_du_trone_combat --depart=salle_du_trone_combat   # le bot descend la nef, combat, va au trône (en CI)
godot --path . -- --combat=essai_gardes                  # jouer la rencontre (rejouée à chaque fin)
godot --path . -- --depart=salle_du_trone_combat         # la salle avec ses gardes (combat sur place)
xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/capture/capture_combat.gd [-- --sur-place]   # captures
```

Sur le téléphone (APK debug) : `--combat=essai_gardes` dans `user://lancement.txt`
(`tools/profile_device.sh` sait l'y déposer).

## Combats de l'histoire : moments écrits et imperdable

Dans `rencontres.json`, une rencontre de l'histoire peut avoir :
- `"imperdable": true` : si l'équipe tombe, elle se relève à 30 % de ses PV
  (`regles.imperdable_releve`) et le combat continue ;
- `"script"` : des moments joués une fois, chacun avec `id`, `nom`, `tour` (début du tour global)
  ou `avant_defaite` (joué dès que l'équipe tombe), un `effet` et une `cible` (un uid,
  `ennemi_premier`, `ennemi_plus_fort` ou `prochain_ennemi`). L'effet vient d'une source hors
  équipe (l'étincelle d'Alma) : sans hasard ni immunité.

Logique : [BattleScript] (`Battle.moments`). Événement `scripte` (id, nom, uid). Présentation :
bandeau TURQUOISE et éclat sur la cible, signal `BattleScene.scripted(id)` ; si
`BattleScene.script_pause` est fourni, le combat l'attend (le récit y joue sa réplique). Essai :
`essai_imperdable` (Kamé seul contre le capitaine, étincelle au tour 2).

## Lot suivant (combat v1, suite)

1. Brancher le combat des jardins du prologue (`prologue_jardins`, fil du prologue).
2. ~~Caméra qui serre les attaques liées~~ : fait le 11 décembre, avec la mise en scène de chaque
   technique (`docs/tech/combat_rendu.md`). Reste : animations Mixamo de combat de Kamé.
3. Combat rapide ×3 contre les ennemis déjà vaincus ; Vision qui montre la prochaine action
   ennemie ; voie Appel ; cône de regard visible au sol en exploration.
4. Objets, PV et bestiaire dans la sauvegarde (v2), **validée seule**.

## Habillage « palais » (2026-12-10)

Kevin a choisi la maquette 3 (`docs/design/reference/maquettes_combat/`), avec l'anneau turquoise
du médaillon actif et le grand cadre gravé de la maquette 1. Les ornements ont été peints à vide
par Kling sur fond magenta, puis découpés par `tools/art/decoupe_palais.py` (démélange du magenta,
pièces mises à leur taille à 1:1 en 1080 p) dans `assets/ui/palais/`. `data/ui/skins.json`
(piste `palais`, `actuelle`) donne pour chaque pièce ses marges neuf parts, de contenu et de
débord du halo ; `UiPalace` (`game/ui/ui_palace.gd`) est le seul à charger les textures, les
écrans passent par `UiStyle` (`panel`, `selected`, `button`, `medallion`, `card`, `long_button`)
et `ScreenFrame`.

Choix [D] : les quatre actions en une colonne de longs boutons 560 × 128, l'icône gravée sur le
socle rond ; DÉFENDRE reste au-dessus (bible) alors que la maquette le met dessous ; les actions
entrent l'une après l'autre (40 px, 220 ms, 42 ms d'écart) ; l'anneau de celui qui agit respire
(1,06×, 1,2 s) ; un reflet turquoise parcourt le cadre toutes les 7 s (`cadre_reflet_periode`) ;
cadre à 72 % de sa taille peinte (`cadre_echelle`). Les éléments des maquettes que la vision
exclut (mini-carte, niveaux, chiffres d'attaque) ne sont pas repris.
