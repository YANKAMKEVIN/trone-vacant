# Mise en scène des dialogues (3D)

Avant ce lot, toutes les scènes se jouaient dans un seul plan : la caméra d'exploration se
rapprochait sur l'épaule de Kamé et n'en bougeait plus. Désormais chaque réplique a son plan,
les personnages se regardent, et leur corps prend l'humeur de ce qu'ils disent. Les voix restent
pour plus tard (décision de Kevin).

## Ce que voit le joueur

- **Première réplique : plan large.** Les deux personnages de profil, pour situer la scène ; la
  caméra glisse depuis celle d'exploration (0,7 s).
- **Champ-contrechamp.** Quand le locuteur change, on coupe sur lui, filmé par-dessus l'épaule
  de celui qui écoute. La caméra reste toute la scène du même côté de la ligne entre les deux
  (règle des 180°) : chacun garde son côté de l'écran. Au-delà de 3,5 m entre les deux visages,
  celui qui écoute masquerait l'image : plan rapproché à la place.
- **Le même personnage continue : on se rapproche** de lui en glissant (plan rapproché, puis gros
  plan s'il garde la parole).
- **Moments forts : gros plan** sur le visage (colère, tristesse, peur, surprise, solennel).
- **Respiration** : après quatre plans serrés, un plan large ; la caméra flotte très légèrement.
- **Choix** : contrechamp sur le héros qui décide.
- **Fin de scène** : la caméra regagne en glissant celle d'exploration (0,6 s).
- **Visage cadré au-dessus du panneau** : le point visé est abaissé pour que le visage tienne
  dans le haut de l'image, le panneau de dialogue occupant le bas.
- **Netteté des visages** : la profondeur de champ est désactivée dans les données courantes
  (`flou.niveaux=[]`). La comparaison native `49865107595` montre que le réglage haut
  brouille aussi le visage ; sa désactivation rend les traits nets. Les valeurs sont conservées
  pour une reprise ultérieure, après validation du sujet net et du fond. Aucun remplacement
  de texture ni changement de lumière dans cette correction.
- **Lumière latérale** sur les plans serrés (rapproché, gros plan) : un projecteur sans ombre portée, posé à 68° de l'axe caméra-visage, côté opposé au champ-contrechamp, un peu au-dessus du visage ; une moitié du visage reste dans l'ombre (étude d'Expedition 33). Aux niveaux haut et moyen ; fondu de 0,35 s, net en mouvements réduits. Logique : `core/story/dialogue_key.gd` ; nœud : `game/story/dialogue_key_light.gd`.
- **Mouvements réduits** (réglage) : coupes seulement, sans glissé ni flottement.

Les personnages :

- celui qui parle tourne la tête vers celui à qui il parle, qui le regarde en retour ;
- son buste, son cou, sa tête et ses épaules prennent la **posture de l'humeur** (la tête basse de
  la tristesse, le buste penché de la colère, le menton levé de la fierté, la tête inclinée de la
  tendresse…), et un hochement marque le début de la réplique ;
- il joue son animation « parler » pendant la réplique (si son modèle l'a), puis revient au repos ;
- celui qui écoute garde un peu de sa dernière humeur.

**Plan fixe écrit** : `"plan": "insert"` avec `"cadrage": {"oeil": [x, y, z], "vise": [x, y, z], "fov_deg": 34}` (mètres dans le lieu) filme ce que l'auteur montre quand personne n'est à filmer. Première réplique de `prologue_08` : les deux soldats de part et d'autre de l'arche pendant le « Halte ! » (sinon la caméra gardait Kamé sous le nom d'un soldat). Leurs places d'avant le combat sont les `postes` du groupe (`data/battle/placements/jardins_fleuve.json`).

**Clés de réplique et de scène (prologue)** : `"cadrage"` accepte `"lumiere"` (plan dont on prend la lumière latérale) ; `"se_tourne"` fait se faire face les deux interlocuteurs ; `"geste"` impose ou retire (`""`) le geste de l'humeur ; `"approche": "<groupe>"` fait courir les gardes postés jusqu'à leurs places de combat, qui attend leur arrivée (`course_m_s`, 4,5 [D]) ; la scène peut donner `"ouverture"` (cadrage tenu pendant le nom du lieu). Les gardes postés portent l'arme de `armes_combat.json` ([SentryPost], [SentrySpear]). Pendant la course, la lance suit la main, pointe vers l'avant à `course.angle_deg` (35° [D]) au-dessus de l'horizontale, et les deux gardes sont décalés de `course.decalage_foulee` (0,5 [D]) de foulée ; à l'arrêt elle se redresse (`data/personnages/armes_combat.json`).

**Nom du lieu avant la scène (prologue, 3D)** : `titre_lieu` (préfixes de scènes, `tenue`, `fondu`) : le nom reste seul sur le plan d'exploration, qui situe les corps, puis s'efface avant la première réplique. Les autres chapitres et le jeu 2D le gardent pendant la scène d'arrivée (retour de Kevin du 14/12 sur la 2D).

## Données (`data/recit/mise_en_scene.json`, toutes [D])

| Clé | Rôle |
|---|---|
| `titre_lieu` | scènes (préfixes) dont le nom du lieu s'efface avant la première réplique, `tenue` et `fondu` |
| `plans` | distance, angle, hauteur, champ et cadrage de chaque plan (dont `insert` : distance minimale, facteur selon la taille de l'objet, angle, hauteur, champ) |
| `regles` | `max_serres` (plans serrés avant un large), `fortes` (humeurs en gros plan) |
| `transitions` | durées des glissés (entrée, sortie, rapprochement, retour au large) |
| `respiration` | flottement de la caméra (amplitude, période) |
| `regard` | limites et vitesse du regard |
| `flou` | niveaux de graphismes et réglage du flou d'arrière-plan |
| `lumiere` | lumière latérale des plans serrés : niveaux, plans, angle, distance, hauteur, énergie, portée, couleur, fondu |
| `inference` | humeur devinée d'après la ponctuation finale (`!` vif, `?` question, `…` doute) |
| `humeurs` | posture de chaque humeur (degrés), hochement, animation |

Une réplique peut porter `"humeur"` (une clé de `humeurs`) et `"plan"` (`large`, `epaule`,
`rapproche`, `gros_plan`) pour imposer son cadrage.

**Plan d'insert** : `"plan": "insert"` avec `"objet": "<id d'un props du lieu>"` filme l'objet (le trône, un coffre, une sphère de cristal…) pendant la réplique, la voix de celui qui parle restant hors champ ; coupe sèche à l'entrée et à la sortie, devant l'objet du côté de celui qui parle, à une distance proportionnelle à sa taille. Objet inconnu : plan rapproché (avertissement). Logique : `core/story/dialogue_insert.gd`. Six répliques en posent, proposition par défaut [D] à relire par Kevin : le trône sous la lune (`ch13_05_alarme`), la couronne posée sur le trône (`ch14_palais_06_prix_fort`), le couteau dans le coffre d'Aya (`ch4_06_coffre`), les glyphes de l'autel (`ch3_06_autel`), le coffre aux lettres de Mvondo (`ch10_q_tour_dedans`), le coffret de cuivre d'Ngono (`ch12_mariam_03_appartements`). Un test vérifie que chaque `objet` existe dans les `props` du lieu ; pour en retirer un, supprimer les deux clés `plan` et `objet` de la réplique. Les deux sont vérifiés par
[StoryScene].validate (test des données du récit). Sans humeur, la ponctuation décide. Les neuf
scènes du prologue ont leurs humeurs posées à la main ; les autres scènes suivent la ponctuation
en attendant.

## Revue des chapitres 1 et 2 (26 décembre)

- **Corps face à face** : le regard seul s'arrête à 55°. Les acteurs sont orientés vers le héros
  (`orientation_deg`) et la première réplique porte `se_tourne` quand le héros peut arriver de
  travers.
- **`cadrage.depuis_heros`** : œil et visée comptés depuis les pieds du héros. À prendre pour tout
  plan écrit d'une scène à déclencheur à rayon (le héros n'entre pas toujours au même point) ;
  le plan suit aussi la région continue.
- **`hors_champ`** (réplique ou choix) : on reste sur le héros qui écoute, quand l'image
  contredirait le texte.
- **`cadrage` sur tout plan** : un cadrage écrit vaut aussi pour une plongée ou un choix, pas
  seulement pour un insert.
- **`au_sol`** (personnage) : il reste à terre jusqu'à la fin de la scène, dernière image du clip
  « chute » ; nuque et tête reprennent leur pose de repos, sinon le crâne passe sous le sol.
  Il n'y a pas de clip pour se relever. Plan **`plongee`** (2,1 m, 50°, 1,5 m de haut [D]).
- **`ecarter`** ({compagnon: mètres}) : le compagnon ne colle plus à l'épaule du héros.
- **`figurants`** ([{corps, position, orientation_deg, depuis_heros}]) : des corps le temps
  d'une réplique (le léopard dans la brume). Code : `game/story/dialogue_business.gd`.
- **`plans.gros_plan.penche_max_deg`** (8° [D]) : la tête baissée de la tristesse ne passe plus
  sous le panneau.
- **Destinataire** : le dernier qui a parlé au locuteur ([DialoguePartners]), et non le premier.

## Code

- `core/story/dialogue_cut.gd` ([DialogueCut], pur) : humeur d'une réplique, plan et façon d'y
  aller (coupe, glissé, rien) selon les règles ci-dessus.
- `core/story/dialogue_frame.gd` ([DialogueFrame], pur) : œil, point visé et champ d'un plan à
  partir des deux visages ; côté de la caméra (180°) ; hauteur d'un point à l'image (tests).
- `game/story/dialogue_staging.gd` ([DialogueStaging]) : branché par [StoryDirector] dans les
  lieux 3D (signal `line_presented`) ; sa propre caméra, les glissés, le mur qui masquerait un
  visage (la caméra se rapproche, ou prend l'autre angle), le flou, les postures.
- `game/story/staging_cast.gd` ([StagingCast]) : retrouve le corps de qui parle (héros, compagnon
  qui suit, personnage posé par le récit, ou volume neutre en attendant son modèle).
- `game/characters/dialogue_pose.gd` ([DialoguePose], SkeletonModifier3D) : posture et regard
  par-dessus l'animation, cinq os par image (buste, cou, tête, deux épaules).

Voix hors champ (personne à filmer pour qui parle) : on filme celui qui écoute ; sans personne
du tout, la caméra sur l'épaule de [FollowCamera] reprend comme avant. Le jeu 2D n'est pas
concerné (il garde ses portraits).

## Tests

`tests/unit/test_dialogue_cut.gd` (humeurs, découpage, cadrages, 180°) et
`tests/integration/test_dialogue_staging.gd` (le défi d'Alma : plan large, contrechamp coupé,
visage cadré, regard, posture, animation « parler », retour à l'exploration, mouvements réduits,
tête qui s'incline sur le squelette d'Alma). Les bots jouent toutes les scènes avec la mise en
scène active. Captures : `tools/capture/capture_dialogue.gd`, témoins (scène, lieu, place du héros,
drapeaux) dans `data/capture/dialogues.json` ; une scène qui lance un combat s'arrête avant ou le
marque gagné. Planche relue :
`docs/tech/captures/mise_en_scene_dialogues.jpg` (contrechamp du défi d'Alma, gros plan et choix
de la scène de Nalé).

## Reporté

- **Expressions du visage** : faites le 23 décembre pour les visages HD (`docs/tech/visage.md`, « Mimiques »).
- **Gestes des bras** (désigner, poing serré, bras croisés) : clips Mixamo à choisir et recibler
  comme ceux du combat ([CombatClips]) ; la clé `geste` de chaque humeur les accueillera.
- Humeurs posées à la main dans les chapitres 1 à 14.

## Interlocuteur explicite pour une scène entre PNJ (16 décembre)

Une réplique peut donner `interlocuteur` avec l'identifiant d'un personnage visible.
Dans `prologue_03`, Ndoumbé et Essomba se regardent mutuellement ; Kamé est témoin caché,
pas destinataire de leurs paroles. Le texte et la chronologie de la scène ne changent pas.
Si l'identifiant est absent, caché ou identique au locuteur, le choix visible habituel
reste utilisé. Ce champ règle la mise en scène 3D ; il ne déplace ni personnage ni intrigue.

## Suivi du visage après évaluation de l'animation (16 décembre)

Les plans serrés conservent leur angle et leur distance mais suivent le décalage entre
le visage courant et le repère lu à l'entrée de la réplique. Celui-ci peut encore venir
de la pose de repos avant l'évaluation de l'AnimationPlayer. Le déplacement de cadrage
est calculé depuis la référence, sans accumulation ; pendant une glissée il est introduit
progressivement. Le plan large reste fixé au contexte. Aucun corps d'acteur n'est déplacé.


### Identité narrative d'un compagnon adulte

Le récit dit `tidiane`, l'équipe emploie `tidiane_guerrier`, le modèle est
`tidiane_adulte`. Le profil porte `personnage_recit: tidiane` : `StagingCast` le résout
explicitement, tout en conservant les recherches par profil et figure. Aucun rapprochement
par nom affiché/traduit, aucun corps caché rendu visible pour cadrer une réplique. Le banc
natif ajoute trois plans du vrai compagnon adulte aux six cadrages de la cour.


### Décor rendu sans collision

`DialogueSight` complète le rayon physique par des intersections de triangles du décor
statique. Rejet par boîte englobante d'abord, BVH produit uniquement pour un maillage
rencontré puis gardé pendant le lieu ; aucun rapatriement de pose GPU. Les maillages avec
skin, la couche de personnages et les racines des corps parlants sont exclus (y compris
un volume neutre). Le décor reste visible et les acteurs restent à leur place.

Ce contrôle s'applique au choix du plan, pas à un lancer de triangles à chaque image.
L'alpha d'une texture et les déplacements de sommets par shader ne sont pas interprétés :
la preuve native reste nécessaire, notamment dans le feuillage. API moteur :
[Mesh.generate_triangle_mesh](https://docs.godotengine.org/en/stable/classes/class_mesh.html#class-mesh-method-generate-triangle-mesh)
et [TriangleMesh.intersect_segment](https://docs.godotengine.org/en/stable/classes/class_trianglemesh.html#class-trianglemesh-method-intersect-segment).
