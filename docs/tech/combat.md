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

## Combat vu de près (voie A, lot A1)

D'après l'étude « Le Trône vacant face à Expedition 33 » (https://claude.ai/artifact/Srd7CqH5jh3eXBQSQHLs2P).
- **Plan de base** ([BattleFraming], logique seule) : caméra basse (1,45 m) derrière le premier
  allié actif, penchée de 35° vers le côté dégagé (+z, celui de l'ancien plan large), champ 50°.
  Elle part de 2,6 m et recule par pas de 0,2 m jusqu'à ce que hanches et têtes du héros, du
  second allié et des ennemis tiennent dans le cadre (ennemis à gauche de 78 % de la largeur, sous
  12 % du haut, au-dessus de 84 % du bas, au-dessus du bandeau), au plus `recul_max` (7 m). Le
  `recul` d'un lieu (`placements`, salle étroite) borne ce recul ; `hauteur` n'y sert plus.
- **Murs** : [method BattleStage.clear_of_walls] lance un rayon du héros vers la caméra ; un corps
  immobile du décor la ramène 0,35 m devant lui (Kamé, caché pendant le combat, est ignoré).
- **Tour** : au début du tour d'un allié, plan « tour » derrière son épaule (recul 2,2 m, 1,35 m) ;
  d'un ennemi, plan « cible » sur lui, vu de l'équipe. Mouvements réduits : la caméra reste fixe.
- **Interface** : actions en une colonne sur le bord droit (`combat_bouton_taille` 420 × 128 de la
  piste palais), bandeau d'équipe en bas à gauche (cartes 340 × 128, toujours touchables), file
  des tours 76 / 100 px, plaques ennemies sous la file. Mesures : 18 % de l'écran du S24, 22 % en
  16:9 ; Kamé 63 % de la hauteur au tour (capture `--sur-place`, ligne « Mesure »).
- Tests : `test_battle_framing` (cadre, tiers, un tiers de la hauteur, recul borné),
  `test_battle_scene` (interface < 25 %, cartes ≥ 128 px, caméra rapprochée, mur).
- Reste : un ennemi peut être caché par une colonne (pas de test d'occultation) [à voir sur S24].

## Combat vu de près (voie A, lot A2 : les gestes)

- **Clips** : 11 gestes Mixamo communs à tous les humains (`data/personnages/clips_combat.json`),
  fabriqués par `tools/assets/clips_combat.sh` (FBX « Without Skin », 30 i/s, passage gardé
  `@début-fin`, hanches gardées sur place à l'horizontale) dans `clips_combat.scn` (250 Ko).
  Les FBX bruts sont hors du dépôt public (licence : pas de redistribution des fichiers seuls).
- **Reciblage** ([CombatClips], [ClipRetarget]) : la source est en T, nos modèles bras le long du
  corps, avec des axes d'os différents. Chaque os reçoit une rotation fixe O (le modèle remis dans
  la pose de repos de la source, os par os vers son enfant) ; une clé devient
  O(parent)⁻¹ · clé · O(os). Les hanches suivent la taille du modèle.
- **Anticipation** : chaque geste a son instant d'impact (`impacts`, [D] mesurés au pic de vitesse
  des mains). Le corps reste sur place pendant l'élan du clip, dans le plan du tour, puis fond sur
  la cible pour toucher à l'impact ; la caméra suit au moment où il s'élance, sur le milieu entre
  lui et sa cible. Une bête sans clip garde son attaque d'avant. L'annonce de l'impact
  (`impact_ahead`, cercle de la fenêtre de défense) inclut cet élan ([method BattleStage.clip_impact]).
- Tests : `test_combat_clips` (pose de repos recopiée à 12° près sur trois modèles, impacts dans
  leur clip, passages de moins de 3 s, outil de coupe), `test_battle_feel` (élan de plus d'une
  demi-seconde). Planche des gestes : `tools/capture/planche_clips.gd`.
- Reste [A3] : parade et esquive jouées au coup, pas avant ; pieds qui glissent pendant l'élan
  vers la cible (le corps glisse, le clip est sur place).

## Combat vu de près (voie A, lot A3 : le tour ennemi)

- **Partitions** (`data/battle/partitions.json`) : une technique ennemie se joue en temps
  (`coup`, `feinte`, `sol`). Chaque coup est une frappe à défendre ; les dégâts sont partagés
  entre les coups (la moyenne reste celle d'un coup unique, test sur 20 graines). Une technique
  absente du fichier reste un coup unique.
- **Défense par temps** ([BattleDefense]) : un résultat par coup (« parade,rate,saut » dans le
  journal). Un coup **au sol** (onde) ne se pare ni ne s'esquive : on **saute** (bouton SAUTER
  au-dessus de PARADE, toucher n'importe où, touche L ; fenêtre [D] 0,16 s, énergie [D] 10).
  Un saut contre un coup d'arme ne vaut rien. La riposte exige tous les temps parfaits.
- **Feinte** : l'ennemi arme sans frapper ([D] 0,5 s) ; le cercle n'apparaît qu'après, et
  toucher pendant la feinte est trop tôt. Pause [D] 0,35 s entre deux coups.
- **Focale et ralenti** ([D], interprétation) : la caméra se resserre (champ ×0,9, 0,25 s avant
  l'impact) et se rouvre après ; le **ralenti** (×0,5 pendant 0,18 s) vient **après** une défense
  réussie, pour que le cercle reste juste au temps réel. Mots ESQUIVÉ / PARÉ / PARFAIT ! / SAUTÉ
  sur le défenseur ; « Trop tôt », « Trop tard », « Saute ! » quand c'est raté.
- Pendant le tour ennemi, la caméra se place derrière le défenseur (`turn_frame`), comme dans
  Expedition 33 : on voit venir le coup.
- Équilibrage : quatre rencontres un peu plus dures avec les coups multiples ont été
  recalibrées (`degats_ennemis` de ch5_camp, ch10_ngambi_nuit, des deux Essomba).
- Tests : `test_battle_partitions` (données, partage des dégâts, défense par temps, saut, riposte),
  `test_battle_defense_window` (saut, bouton SAUTER, cercle caché pendant la feinte).
  Capture : `tools/capture/capture_partition.gd` → `build/captures/partition/`.

## Main fermée sur l'arme (27 décembre) [D]

`data/personnages/mains.json` : `modele` (os et poids des doigts refaits dans le GLB par
`tools/assets/main_prise.py`, pour un squelette Mixamo à une seule chaîne de doigts) et `prise` (flexion des
phalanges et place du manche). [BattleEquipment] pose [WeaponGrip] après l'animation dès qu'une arme est tenue, et
le retire avec elle. Essomba seul pour l'instant ; un corps absent ne change pas. La poignée du sabre passe de
4,6 à 3,2 cm de diamètre pour tous ses porteurs. Garde : `test_weapon_grip.gd`.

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

## Esquive et parade (2026-12-11)

Demande de Kevin du 11 décembre (« monter au niveau d'Expedition 33 ») : pendant le tour
ennemi, le joueur peut **esquiver** ou **parer** un coup au moment où il arrive. Synthèse des
règles d'Expedition 33 (fil « Étudier Expedition 33 ») :
https://claude.ai/artifact/3MkshEBTaNJmt4igu9rMhs.

| Résultat | Fenêtre ×1 [D] | Effet |
|---|---|---|
| esquive | ±160 ms | aucun dégât ni effet |
| parade | ±100 ms | aucun dégât ni effet, +10 Énergie |
| parade parfaite | ±45 ms | comme la parade, +15 Énergie, puis **contre-attaque** (puissance 60, force, arme du défenseur ; ne prend pas de tour) |
| rien, trop tôt, trop tard | — | le coup porte normalement |

- **Au toucher** : pendant l'élan de l'ennemi, un cercle d'or se resserre sur la tête de chaque
  allié visé et se pose sur l'anneau turquoise à l'impact. Deux grands boutons ronds au bord du
  pouce (à gauche avec « Gaucher ») : PARADE, et ESQUIVE ; toucher n'importe où ailleurs pare
  aussi [D]. **Un seul toucher compte** (taper au hasard ne paie pas). Clavier : K parade, J esquive.
- Le jugement mesure l'écart entre l'instant du toucher (`Time.get_ticks_usec()` dans l'entrée)
  et **l'impact réel** (pas l'impact prévu) : une image lente sur un téléphone faible ne fausse rien. 30 ms de
  latence d'écran tactile sont retranchées (`latence_s` [D]).
- Une action = une fenêtre [D] : un coup de zone ou à plusieurs frappes est paré d'un seul
  toucher pour tous les alliés visés ; un seul « Parade » par défenseur. La contre-attaque est
  celle du premier défenseur debout.
- Élan lisible : l'ennemi recule et brille avant de s'élancer (`anticipation_s` 0,6 s, jamais
  moins de 0,45 s réelles même à ×2 [D]). Seuls les coups ennemis qui visent l'équipe ouvrent la
  fenêtre (`preview` → `defendable`) ; `indefendable: true` sur une technique la rendra imparable
  (aucune pour l'instant : choix de Kevin).
- **Retours** : « Esquive » (pas de côté), « Parade » (léger recul, éclat), « Parade parfaite ! »
  (éclat, ralenti 0,3 s coupé en mouvements réduits), bandeau CONTRE-ATTAQUE ; sons de synthèse
  maison (`tools/audio/synthese.py` : choc de lame, lame qui chante, souffle) ; vibrations 12, 20,
  45 ms (`tokens.json`), « Trop tôt » / « Trop tard » sur un toucher raté.
- **Accessibilité** (Réglages → Combat → « Esquive et parade ») : Au toucher, Large (×1,75),
  Très large (×2,5), Auto (le jeu esquive pour le joueur une fois sur quatre, sans fenêtre [D]).

Code : logique pure [BattleDefense] (`core/battle/battle_defense.gd`, `data/battle/defense.json`) :
`judge`, `preview` (l'événement « action » sans rien résoudre ni tirer au hasard), puis
[method Battle.perform] reçoit le résultat (`perform(action, defense)`), noté dans le journal
(`"defense"`) : même graine + mêmes décisions = même combat. Présentation : [DefenseWindow]
(dessin 2D, seulement pendant la fenêtre), [DefenseTurn] (ordre : aperçu → élan →
`impact_ahead` → fenêtre → `impact_gate` à l'impact → `perform` → conséquences).

**Raccord avec la mise en scène des attaques** (fil « Animer les attaques », `BattleDirector`) :
mêmes noms des deux côtés, `impact_ahead(attacker_uid, target_uids, seconds)` et
`impact_gate(attacker_uid, target_uids)` (await avant l'impact). Ici ils sont sur [BattleStage]
(`play_strike`) ; quand le director arrive, [DefenseTurn] appelle
`director.play(apercu, [], on_impact)` à la place de `stage.play_strike` et se branche sur ses
signaux. `on_impact` appelle `perform` : le director n'a besoin d'aucune conséquence avant l'impact.

**Équilibrage** : les fourchettes `victoire_visee` se mesurent toujours **sans aucune défense**
(simulation et `test_battle_balance`) : chaque chapitre reste gagnable sans maîtriser le timing,
et les bots de parcours jouent ainsi. **Ennemis durcis** (choix de Kevin du 11 décembre :
« durcir modérément ») : dégâts ennemis ×1,2 (`regles.json` → `degats_ennemis`), abaissés par
rencontre (`degats_ennemis` de la rencontre, 1 à 1,2) là où ×1,2 faisait sortir le combat de sa
fourchette sans défense. `tools/sim/calibre_durete.gd` choisit ce multiplicateur (pas de 0,05,
marge 2 points, mêmes 200 combats que le test) : sur 171 rencontres, 117 à ×1,2, 11 à ×1,15,
22 à ×1,1, 14 à ×1,05, 7 inchangées (déjà au bas de leur fourchette, dont l'essai des gardes).
Sans défense, les combats sont donc au bas de leur fourchette ; parer les rend plus sûrs.
Les bots de chapitre ne parent pas ; après une défaite, ils recommencent avec un autre tirage
(graine 1, 2, 3…, `EncounterField.bot_defeats`), comme un joueur qui réessaie.
`sim_combat.gd --defense=tous` compare des joueurs types (`simulation` : débutant, moyen, expert).

Bots : `tools/bot_combat.sh essai_gardes parade` (pare chaque coup pile à l'impact, dans la vraie
fenêtre) et `… essai_capitaine esquive` en CI ; `--defense=parade|esquive` avec `--combat` et
`--bot`. Capture : `capture_combat.gd -- --defense`.

À suivre [D] : calibrage de la latence par le joueur, feintes et retards ennemis, une fenêtre par
frappe pour les enchaînements, boutons habillés « palais ».

## Difficulté : mode histoire (2026-12-14)

Manque 9 de `docs/design/a-voir-apres.md`. Réglages → Jeu → Combat → **Difficulté** :
Histoire / Normal, **Normal par défaut** [D]. Le choix est rangé avec les réglages du joueur
(`user://reglages.json`, clé `difficulte`), **jamais dans la partie** : il se change à tout
moment et vaut dès le combat suivant. Les deux réglages se cumulent : Histoire élargit en plus
de Large / Très large.

| Règle (`data/battle/difficulte.json`) | Normal | Histoire [D] |
|---|---|---|
| `degats_recus` : × coups ennemis portés à l'équipe | 1 | 0,6 |
| `fenetres` : × fenêtres de parade, d'esquive et de saut | 1 | 1,5 |
| `annonce` : × élan lisible d'un coup ennemi (défense annoncée plus tôt) | 1 | 1,5 |
| `apres_defaite` | recharger (dernière sauvegarde) | reprendre sur place |
| `pv_min_retour` : PV rendus au moins à chaque membre après une défaite reprise | — | 50 % |

Logique pure : `BattleDifficulty` (`core/battle/battle_difficulty.gd`). `BattleScene.create` pose
le mode sur le combat avant son début (`Battle.difficulty`, `enemy_damage` multiplié) et le bilan
le recopie (`difficulte`). Bornes : un mode ne rend jamais le jeu plus dur (dégâts ≤ 1, fenêtres et
annonce ≥ 1) ; un id inconnu reprend Normal. Les entraînements (issue écrite) restent en Normal.
L'élan allongé ne vaut que pour un coup ennemi, pas pour le timing offensif.

Après une vraie défaite en Histoire : pas de retour à la sauvegarde ; la main revient sur place
comme après une fuite (le groupe reste, avec son répit), sans rien perdre de ce qui a été fait
depuis la sauvegarde ; un combat du récit (`StoryBattle`) se relance aussitôt ; chaque membre
garde ses PV d'avant le combat, remontés à 50 % au moins (`BattleHealth`) ; les objets utilisés
restent consommés [D]. Même chose dans le Trône vacant 2D (`EncounterField2D`).

Non couvert [D] : les dégâts des états (Brûlure, Poison) et les coups qui ne viennent pas d'un
ennemi gardent leur force ; le timing offensif garde ses fenêtres (Large / Très large s'en
chargent). Les bots et simulations jouent en Normal sauf `--difficulte=histoire`.

Lancer : `tools/bot_combat.sh essai_capitaine histoire` et `tools/bot_combat.sh essai_gardes
parade histoire` (en CI) ; le journal finit par « difficulté histoire ». Tests :
`test_battle_difficulty` (règles, réglage, dégâts dans un vrai combat, PV, option de lancement),
`test_encounter_field` (défaite reprise sur place, combat du récit relancé).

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
