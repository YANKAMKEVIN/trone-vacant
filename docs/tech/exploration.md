# Le corps du héros en exploration

Jalon tiré de l'étude « Le Trône vacant face à Expedition 33 » (section 3, « Le corps du
héros ») : https://claude.ai/artifact/Srd7CqH5jh3eXBQSQHLs2P. Lots validés sur le S24 un par un.

| Lot | Contenu | État |
|---|---|---|
| 1 | Pieds droits en marche et en course | fusionné (PR 112) |
| 2 | Compagnons qui suivent le héros ; poids du corps (penché au départ, reçu à l'arrêt) | PR en cours ; l'arrêt et le demi-tour joués par des clips viendront avec les clips Mixamo |
| 3 | Gestes contextuels au bouton d'action : sauter un fossé, grimper un rebord, enjamber, glisser sous une branche, nager (Grand Fleuve) | à faire ; clips Mixamo à télécharger sur le compte de Kevin ; fossés et rebords posés par la voie C |
| — | Geste aérien (plané) | proposé à Kevin, non décidé |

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
