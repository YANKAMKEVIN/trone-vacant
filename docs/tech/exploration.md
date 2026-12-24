# Le corps du héros en exploration

Jalon tiré de l'étude « Le Trône vacant face à Expedition 33 » (section 3, « Le corps du
héros ») : https://claude.ai/artifact/Srd7CqH5jh3eXBQSQHLs2P. Lots validés sur le S24 un par un.

| Lot | Contenu | État |
|---|---|---|
| 1 | Pieds droits en marche et en course | fusionné (PR 112) |
| 2 | Compagnons qui suivent le héros ; poids du corps (penché au départ, reçu à l'arrêt) | fusionné (PR 113) |
| 3 | Gestes contextuels au bouton d'action : sauter un fossé, grimper un rebord, enjamber, glisser sous une branche | fusionné (PR 115) ; fossés et rebords des routes posés par la voie C |
| 4 | Nager dans le Grand Fleuve : nage libre dans des eaux posées (choix de Kevin, 11 décembre) | socle fusionné (PR 139) ; bassins des lieux du chapitre 9 en PR |
| 5 | Plané au-dessus des fossés, souffle d'Alma (choix de Kevin, 11 décembre) | fusionné (PR 119) |
| 6 | Clips Mixamo d'exploration : gestes, arrêt et demi-tour en course | fusionné (PR 123) |
| 7 | Socle de la nage (lot 4) : eaux nageables, nage au joystick, sortie de l'eau | fusionné (PR 139) ; bassins du Grand Fleuve en PR |

## Lot 1 : pieds droits

Remarque de Kevin (11 décembre) : en marchant et surtout en courant, les pieds de Kamé partent
« comme des palmes, comme un canard ».

Mesure sur les clips Mixamo (`marche`, `course`) de Kamé et de Sika, dans le repère du
squelette :

- **Pointe ouverte** : le vecteur cheville → orteils sort du plan du corps de 13 à 29° (le
  pire à la poussée et pendant le retour de la jambe). Une marche naturelle tourne autour de
  5 à 10°.
- **Pied tendu** : en course, quand la jambe part derrière, l'angle tibia-pied descend à 18°
  (Sika) ou 30° (Kamé), contre environ 65° debout : le pied est dans le prolongement du tibia
  et la semelle, sombre, s'offre à la caméra placée derrière.

Correction : `FootAligner` (`game/characters/foot_aligner.gd`), un `SkeletonModifier3D` posé
sous le squelette, après l'animation. Pour chaque pied, il relève d'abord le pied trop tendu
(rotation autour de l'axe genou-orteils), puis tourne le pied autour du tibia (rotation interne,
comme un vrai genou) pour ramener la pointe à l'ouverture maximale. La cheville ne bouge pas : les
pieds posés ne glissent toujours pas (`test_kame_model`). Calcul pur : `core/animation/foot_alignment.gd`.

- Kamé et Sika ([KameModel]) : correction pondérée par le mouvement (rien au repos).
- Autres personnages Mixamo ([CharacterModel]) : pendant `walk` et `run` seulement ; les bêtes
  (squelette maison) n'ont pas de correcteur.
- Coût : deux os par personnage et par image, aucun calcul d'IK.

Réglages [D], section `pieds` de `data/player/locomotion.json` (et `locomotion_sika.json`, ou
d'une entrée de `data/personnages/modeles.json`) : `ouverture_max_deg` 6, `correction_max_deg` 40,
`cheville_min_deg` 45, `actif`.

Tests : `tests/unit/test_foot_alignment_math.gd`, `tests/integration/test_foot_alignment.gd`
(Kamé et Sika en marche et en course ; garde-fous qui vérifient que les clips bruts ont bien le
défaut). Planche : `godot --path . -s tools/capture/capture_pieds.gd` (avec un écran ou xvfb)
→ `build/captures/pieds_<allure>_<face|dos>_<avant|apres>.png`.

## Lot 2 : compagnons qui suivent, poids du corps

**Compagnons** ([PartyFollowers], `game/world/party_followers.gd`, posé par [Place]) : les membres
actifs de l'équipe, sauf le chef, qui ont un modèle 3D (`figure` de `combattants.json` présente
dans `modeles.json`), deux au plus. Règle 10 : un compagnon sans modèle (Tidiane guerrier, Nafi,
Ndeye…) ne suit pas, plutôt qu'un volume gris. Aujourd'hui, seuls Sika (chapitres 12 à 14,
derrière Kamé), Alma et Fatou ont un modèle.

- Ils marchent **dans les pas du héros** ([FollowTrail], `core/movement/follow_trail.gd`) : une
  trace de points tous les 0,2 m, chacun à 1,4 m du précédent le long de la trace. Ils
  contournent donc ce que le héros a contourné, sans calcul de chemin ni collision.
- Vitesse : ils ralentissent en arrivant, rattrapent en courant (4,4 m/s au plus, plus que la
  course de Kamé), marche ou course au rythme de leur foulée mesurée (pieds qui ne glissent
  presque pas). À l'arrêt, ils se tournent comme le héros.
- Le héros qui **revient sur ses pas** ne les traverse pas : à moins de 1,3 m, celui qu'il vient
  heurter s'écarte de 1,2 m sur le côté (bug vu sur la capture du chapitre 12, devenu test).
- Au-delà de 9 m (voyage, scène qui déplace le héros), ils reprennent leur place sans marcher.
- Ils s'effacent avec le héros (combat sur place) et quand le récit pose déjà le même
  personnage dans le lieu (`StoryCast.shows`).
- Réglages [D] : `data/player/compagnons.json`. Coût : un modèle animé de plus par compagnon,
  aucune physique.

**Poids du corps** ([KameModel]) : le corps penche en avant quand il accélère et en arrière quand
il freine (0,5° par m/s², 7° au plus, section `poids` de `locomotion.json`) : l'arrêt se reçoit,
le demi-tour se lit. Les clips Mixamo « Run To Stop » et « Running Turn 180 » le remplaceront
quand ils seront téléchargés (séance commune avec le fil du combat).

Tests : `test_follow_trail` (unitaire), `test_party_followers`, `test_kame_model` (bascule).
Capture : `godot --path . -s tools/capture/capture.gd -- --depart=chapitre12 --avance=3.5`.

## Lot 3 : gestes contextuels (socle)

Pas de saut libre (étude, section 3) : un lieu pose des **passages** et le bouton d'action
propose le geste quand Kamé est à une extrémité, tourné vers l'autre.

```json
"passages": [
  {"id": "rebord", "geste": "grimper", "a": [-5.0, -1.6], "b": [-5.0, -3.4]},
  {"id": "vide", "geste": "sauter", "a": [-5.0, -5.0], "b": [-5.0, -8.0], "deux_sens": true, "si": "drapeau"}
]
```

- Gestes (`data/player/gestes.json`) : SAUTER, GRIMPER (DESCENDRE au retour), ENJAMBER,
  SE GLISSER. Chaque passage est à double sens sauf `"deux_sens": false` ; `si` le réserve à une
  condition du récit. Contrôle : `tools/check_data_gestes.py`.
- Trajectoire ([GestureMotion], `core/movement/gesture_motion.gd`, pure) : arc au-dessus de la
  droite, hauteur prise avant d'avancer pour grimper, corps abaissé pour se glisser ; départ et
  arrivée exacts. L'arrivée est posée sur le sol trouvé sous l'extrémité (relief d'un lieu tracé,
  sinon un rayon vers le bas : rebord, marche).
- Pendant le geste ([method Player.perform]), le joystick ne répond plus ; [GestureLayer]
  (`game/world/gesture_layer.gd`) branche les passages sur le bouton contextuel du récit.
- Les compagnons refont la hauteur des pas du héros : ils montent sur le rebord après lui.
- **Mouvement de remplacement** : jambes de la course, corps penché pour se glisser. Les clips
  Mixamo (`clip` de chaque geste) le remplaceront ; la nage viendra avec les siens.
- Banc d'essai en volumes neutres : `--depart=banc_gestes` (rebord, vide de 2 m, tronc,
  branche basse). Planche : `godot --path . -s tools/capture/capture_gestes.gd -- --depart=banc_gestes`.
- À la voie C : poser les fossés et rebords des routes avec une entrée `passages` dans le lieu.

Réglages [D] : durées 0,65 à 1,1 s, arcs 0 à 0,55 m, rayon d'offre 1,1 m, offert si Kamé regarde
à moins de ~78° de l'autre extrémité.

**Montée sans flottement (24 décembre)** : pour un clip `montee`, les hanches sont posées afin que
le pied le plus bas touche le sol au début et à la fin du geste ([ExplorationClips]). La PR 149
(clip `Climbing`, mains posées) n'est pas reprise : ce clip s'arrête à mi-montée.

Tests : `test_gesture_motion` (unitaire), `test_gestures` (banc d'essai : grimper, sauter le
vide, offre de retour, dos tourné, se glisser, Alma qui monte, plané avec et sans Alma).

## Lot 5 : le plané, souffle d'Alma

Kevin a choisi (11 décembre) un **plané au-dessus des fossés**, et qu'il vienne du **souffle
d'Alma** : depuis un rebord, Kamé plane quelques secondes, porté par un voile de vent.

- Geste `planer` (verbe PLANER) dans `gestes.json` : `plane: true`, trajet à sens unique
  (passage `"deux_sens": false`), durée tirée de la longueur (`vitesse_m_s`).
- `requiert_equipe: ["alma", "sika"]` : offert seulement si l'une d'elles est dans l'équipe ou
  jouée ([method GestureMotion.team_allows]). Sans elle, le bouton ne le propose pas.
- Trajectoire : avance régulière, légère montée puis descente en s² jusqu'à l'arrivée ; la valeur
  `glide` (0 à 1) coupe la foulée et penche Kamé en avant ([method KameModel.glide]).
- Voile de vent : `SouffleAlma`, 24 traînées de particules sans ombre ni lumière (coût mobile
  minime), allumé seulement pendant le vol.
- Banc : une tour de 3 m (`grimper` depuis le sol), plané de la tour à 12 m plus loin.

Réglages [D] : 4,5 m/s, durée 0,8 à 6 s, montée 0,35 m, penché 0,6 rad au plus.


## Lot 6 : les clips Mixamo d'exploration

Onze clips Mixamo « sans peau » (30 i/s, faits sur le marchand). Les FBX bruts ne vont pas
dans le dépôt public (licence Mixamo) : ils sont dans le dossier du projet
(`trone-vacant/mixamo/exploration/`), à copier dans `assets/animations/mixamo/sources/exploration/`
(ignoré par git) ; `tools/assets/clips_exploration.sh` en fait
`assets/animations/mixamo/clips_exploration.scn` (même outil que le combat, déplacement gardé).

- **Reciblage** : le même que le combat ([ClipRetarget], fil « combat vu de près ») ; les
  modèles n'ont pas la même pose de repos (bras à 60° d'écart entre le marchand et Alma), chaque
  os est remis dans la direction de l'os source ; les hanches sont ramenées à la hauteur du
  modèle. [ExplorationClips] ajoute la bibliothèque « exploration » au lecteur d'un modèle
  (cache par modèle). Kamé et Sika (modèle d'Alma) l'ont.
- **Réglages** `data/player/clips_exploration.json` : part gardée du clip (`debut`, `fin`),
  traitement des hanches (`sur_place`, `fixe`, `racine` : l'avance est retirée du clip et le
  jeu déplace le corps au rythme du clip ; `montee` : de même pour la hauteur). Un clip du jeu
  peut venir d'une autre animation (`de`) : ENJAMBER rejoue le saut ; le plané garde l'instant
  « superman » du plongeon (`jump_over`, roulade acrobatique écartée pour enjamber).
- **Gestes** : chaque geste joue son clip étiré sur sa durée, mêlé à la course par un fondu de
  0,12 s (`fondu_s`) ; le corps avance et monte au rythme du clip, l'arrivée reste exacte. Sans
  clip, le mouvement de remplacement reste.
- **Arrêt et demi-tour** ([BodyMoves] décide, [PlayerMoves] joue) : en course, lâcher le
  joystick joue le dernier pas de `run_to_stop` (le corps avance de l'avance du clip, 0,35 m,
  la distance de freinage de la course : un arrêt plus long sortait Kamé de sa cachette dans le
  prologue) ; le pousser de nouveau coupe l'arrêt tout de suite. Le tirer à plus de 150° du
  regard joue `running_turn_180` (0,67 s) : le corps tourne dans le clip, le regard passe de
  l'autre côté à la fin, et il repart à l'allure de course. La marche garde le poids du corps.
- Planches : `godot --path . -s tools/capture/capture_clips.gd -- --modele=kame --clip=saut --pas=9`
  (un clip sur un modèle, de profil) et `capture_gestes.gd` (trois instants de chaque geste).

Réglages [D] : durées sauter 0,8 s, grimper 1,6 s, descendre 1,1 s, enjamber 0,75 s, se glisser
1,1 s ; arrêt dès 70 % de la vitesse de course ; demi-tour au-delà de 150°.

Reporté : GRIMPER joue `climbing_to_top`, une montée de marche haute : bien pour un rebord à
hauteur de hanche, moins pour un mur à hauteur de poitrine (il faudrait un clip mains posées).

Tests : `test_body_moves`,
`test_player_moves` (arrêt joué, coupé, demi-tour), `test_gestures` (le saut joue son clip).

## Lot 7 : la nage libre dans des eaux posées

Choix de Kevin (11 décembre) : chaque lieu dit où l'on nage ; Kamé quitte le chemin et nage au
joystick, plus lentement, sans bouton.

- **Eaux nageables** (tracé d'un lieu en plein air, [TrailField]) : un ravin marqué `"nage": true`
  ou un disque de `trace.nages` (`{"id", "centre": [x, z], "rayon"}`) est ouvert au joueur (pas
  de bord invisible), le sol gardant sa hauteur (fond sous l'eau). `swim_open(at)` le dit. Un lit
  seulement nageable ne compte pas comme chemin praticable (`test_traces`).
- **Surface** : la zone de surface `eau` du lieu, son dessus à `y` **plus le relief sous son
  centre** (la dalle est posée par [TrailBuilder].settle ; bug corrigé et testé :
  `test_swim_surface_is_the_drawn_water`).
- **Règles** [SwimRules] (`data/player/nage.json`) : on nage où l'eau recouvre le sol d'au moins
  0,9 m ; le corps flotte 0,58 m sous la surface (la nuque à fleur d'eau en nageant ; le modèle
  plonge de 0,42 m de plus sur place, le clip tenant le corps debout) ; 1,3 m/s, 2,0 m/s en
  tenant la course. Plus bas, on marche dans l'eau.
- **Jeu** [PlayerSwim] : on entre en marchant (rampe, berge douce) ; contre une berge ou un quai
  dont le sol est à 0,9 m au plus au-dessus de l'eau, Kamé sort par le geste « sortir »
  (clip `sortir_eau`, la montée de `climbing_to_top`). Le modèle mêle `nage` (en avançant, au
  rythme de la vitesse) et `sur_place_eau` (à l'arrêt). Les compagnons nagent derrière lui.
- Banc : `--depart=banc_nage` (un bras d'eau entre deux rives, une rampe au sud, un quai au nord).
  Planche : `godot --path . -s tools/capture/capture_nage.gd -- --depart=banc_nage`.

Réglages [D] : toutes les valeurs de `nage.json` (profondeur, vitesses, hauteur de sortie).

**Bassins du Grand Fleuve** : deux bassins de 5 m de rayon [D] dans sept lieux du chapitre 9
(gué, palétuviers, îles basses, Itôndo, mangrove, péage, vannes ; les salines sont trop basses).
Chacun touche le chemin en un seul endroit : on ne contourne pas à la nage un passage gardé, une
porte ou une étape du récit ([SwimCheck], `test_swim_waters`) ; un bras d'eau voulu porte
`"traversee": true`. Places proposées par `tools/traces/nages.gd -- <lieu> [rayon] [entame]`,
les plus loin des déclencheurs du récit. Photo : `capture_bassin.gd -- --depart=nage_gue`.
Bug corrigé et testé : l'eau de la mangrove et du péage était calée sur le relief hors du chemin,
donc sous le sol (mangrove) ou trop basse (péage) ; son centre est maintenant sur le chemin.

Reporté (DA) : rien ne signale encore au joueur où l'on peut nager (roseaux écartés, berge
douce, reflet) ; l'eau reste un plan uni.

Tests : `test_swim` (eau du banc, surface dessinée, traversée et sortie par le quai, retour par la
berge, eau peu profonde marchée, tête hors de l'eau).


## Caméra de passage (étude d'Expedition 33)

Pendant un franchissement (SAUTER, DESCENDRE, PLANER), la caméra plonge et recule pour montrer
le vide (0,35 s) ; à l'arrivée, un plan large est tenu 0,7 s puis rendu au cadrage du joueur
(0,8 s). Les petits gestes (enjamber, se glisser, grimper) ne la bougent pas. Aucun changement
si une scène de récit est en cours ou si « mouvements réduits » est activé.

- Réglages [D] : section `passage` de `data/player/camera.json` ; logique pure
  [PassageShot] (`core/movement/passage_shot.gd`) ; [FollowCamera] `begin_passage` /
  `end_passage`, branchés sur les signaux `gesture_began` / `gesture_ended` du héros.
- Tests : `test_passage_shot` (unitaire), `test_gestures` (plongée, plan large, retour).
- Planche avant/après : `godot --path . -s tools/capture/capture_passage.gd -- --depart=banc_gestes`.

## Accroche de type grappin (étude d'Expedition 33)

Geste `accrocher` (verbe S'ACCROCHER, sens unique, sans équipe requise) : un **signal lumineux**
(anneau turquoise qui se resserre et lueur sur le héros, 0,5 s, aucun mouvement) précède
l'action, puis une **corde** file vers un anneau d'ancrage posé 2,4 m au-dessus de l'arrivée et
Kamé s'y balance (arc 1,3 m, 8 m/s, penché en avant). La caméra de passage s'y applique.

- Données : `accrocher` dans `gestes.json` (`accroche`, `signal_s`, `ancre_m`, valeurs [D]) ;
  un passage `{"geste": "accrocher", "a", "b"}` dans un lieu suffit (anneau posé par
  [GestureLayer]). Effets : [GrappleFx] (`game/player/grapple_fx.gd`), volumes simples sans ombre.
- Banc : une corniche à l'est (`--depart=banc_gestes`, passage « accroche »).
- Tests : `test_gestures` (signal, corde, arrivée), `test_passage_shot` (données).
- Planche : `godot --path . -s tools/capture/capture_accroche.gd -- --depart=banc_gestes`.
- Premier lieu réel [D] : Forge du sommet, raccourci de la cour de la forge (8, −22) à la pointe du belvédère (15,8, −29,6), sens unique. Les toits d'Ekondo et les Collines de fer n'ont pas encore de relief qui le justifie (voie C).
