# Le corps du héros en exploration

Jalon tiré de l'étude « Le Trône vacant face à Expedition 33 » (section 3, « Le corps du
héros ») : https://claude.ai/artifact/Srd7CqH5jh3eXBQSQHLs2P. Lots validés sur le S24 un par un.

| Lot | Contenu | État |
|---|---|---|
| 1 | Pieds droits en marche et en course | fusionné (PR 112) |
| 2 | Compagnons qui suivent le héros ; poids du corps (penché au départ, reçu à l'arrêt) | fusionné (PR 113) ; l'arrêt et le demi-tour joués par des clips viendront avec les clips Mixamo |
| 3 | Gestes contextuels au bouton d'action : sauter un fossé, grimper un rebord, enjamber, glisser sous une branche | fusionné (PR 115, mouvement de remplacement) ; clips Mixamo à télécharger ; fossés et rebords des routes posés par la voie C |
| 4 | Nager dans le Grand Fleuve | à faire, avec les clips « Swimming » et « Treading Water » |
| 5 | Plané au-dessus des fossés, souffle d'Alma (choix de Kevin, 11 décembre) | en PR (mouvement de remplacement, voile de vent) |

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
