# Rendu des attaques en combat (mise en scène)

_11 décembre 2026. Suite du point 2 du « Lot suivant » de `docs/tech/combat.md` (caméra qui serre
les attaques liées)._

Avant ce lot, toutes les actions jouaient le même geste : un élan vers la cible, un éclat braise,
une secousse. Maintenant, chaque technique a sa **mise en scène** : un geste du corps, un plan de
caméra, des effets, un son et une vibration. Les quinze attaques liées ont une **cinématique** de
2 s au plus ; une liée ajoutée plus tard joue la cinématique `modele` en attendant la sienne. Les modèles 3D restent provisoires (règle 10) : le lot pose la technique et le
langage visuel.

## Architecture

| Couche | Fichier | Rôle |
|---|---|---|
| Données | `data/battle/mises_en_scene.json` | `base`, 24 `familles`, `regles` (voie, élément, arme, mots de l'identifiant, cible), lignes propres à certaines `techniques`, teinte des `impregnations` de Kamé, `liees` (cinématiques), `cameras`, charge par `niveaux` de graphismes |
| Logique pure | `core/battle/battle_staging.gd` ([BattleStaging]) | plan complet d'une technique (`plan_for`), famille par les règles, vérification de toutes les références (`problems`, en test) |
| Présentation | `game/battle/battle_director.gd` ([BattleDirector]) | joue un plan : caméra, anticipation, geste, trajet, impacts ; ou la cinématique d'une liée temps par temps |
| | `game/battle/battle_camera.gd` ([BattleCamera]) | plans `epaule`, `cible`, `zone`, `duo`, `equipe` ; toujours du côté du plan large, `part` du chemin seulement (salles étroites) |
| | `game/battle/battle_fx.gd` ([BattleFx]), `fx_particles.gd`, `fx_meshes.gd` | effets : gerbes de particules, arcs de lame, estoc, griffes, tourbillon, ondes au sol, colonne de soin, dôme du Bouclier, sceau d'incantation, révélation, anneaux, éclairs, chaîne, projectiles ; éclair d'écran |
| Sons | `assets/audio/sons/combat/*.ogg`, `tools/audio/synthese_combat.py` | 15 bruitages synthétisés (lame, terre, tir, griffe, charge, feu, vent, eau, magie, vision, bouclier, voile, lien, foudre, tambour) |

`BattleScene._play` confie chaque événement `action` à `director.play(e, group, show)`. `show`
affiche les conséquences (chiffres, chutes, effets) **une seule fois, au premier impact**.

## Familles

Rangement des 203 techniques au 11 décembre : lance 18, sabre 12, masse 10, large 5, coup 17,
griffes 25, tir 24, charge 9, feu 7, vent 6, terre 2, eau 3, soin 8, soutien 2, vision 4,
rempart 3, bouclier 11, voile 3, lien 4, étreinte 4, foudre 7, appel 3, cri 5, garde 2, liées 9 (15 avec celles des chapitres 12 et 14).
Une technique nouvelle trouve sa famille par les règles ; si la règle ne convient pas, on lui
donne une ligne dans `techniques` (famille et réglages propres).

Un « Frapper » sans arme prend celle du combattant. Les coups de Kamé imprégné prennent la couleur,
l'effet et le son de l'imprégnation (feu, vent, foudre, eau, terre, Souffle du roi).

## Attaques liées

Chaque temps : `a` (instant en s), `qui` (acteur, partenaire, cibles, centre, equipe), `geste`,
`fx`, `trajet`, `camera`, `son`, `vibration`, et un seul `impact` (là où s'affichent les dégâts et
les soins). Les plans `zone`, `cible` et `equipe` sont lancés un temps avant l'impact, pour que la
caméra soit arrivée quand le coup tombe. Un bandeau TURQUOISE nomme l'attaque.

## Esquive et parade (PR #102)

Avant chaque impact, `BattleDirector.impact_ahead(attacker_uid, target_uids, seconds)` donne le
temps réel restant (la vitesse ×1 / ×1,5 / ×2 est comptée), puis le director attend
`await impact_gate.call(attacker_uid, target_uids)` si la gate est fournie. `show` n'est appelé
qu'après : [DefenseTurn] y résout l'action (`Battle.perform` avec l'esquive ou la parade). Gate
fournie, l'élan s'allonge pour qu'on lise le coup (`defense.json` → `anticipation_s`, au moins
`anticipation_min_s`) : l'attaquant recule et brille, puis joue sa mise en scène. `impact_targets`
restreint l'annonce aux alliés visés. La contre-attaque (`contre`) joue le « Frapper » de l'arme du
défenseur. Le plan n'a besoin que des champs de l'aperçu (uid, technique, nom, categorie, cibles).

## Perf mobile et accessibilité

- Matériaux additifs (particules en billboard, formes) et un par effet peint (lot A4), tous
  préparés au chargement du combat (`BattleFx.prewarm`) : pas de compilation de shader au
  premier coup (bug S24 du 9 décembre).
- Particules **CPU** (aucun shader de process), 14 à 44 par gerbe au niveau haut ; × 0,65 au
  moyen, × 0,35 au bas ; une lumière brève à l'impact, absente au niveau bas.
- Formes construites une fois dans le code et gardées en cache (`FxMeshes`) ; chacune porte son
  nom et ses coordonnées de texture pour recevoir son effet peint.
- **Mouvements réduits** : la caméra reste au plan large, pas d'éclair d'écran, lumières adoucies.
- Vibrations nouvelles (jetons) : `impact_lourd` 30 ms, `attaque_liee` 55 ms.

À mesurer sur le S24 et le S21 (`tools/profile_device.sh`) pendant la validation du lot.

## Effets peints et vrais sons (voie A, lot A4)

- **Effets peints** ([FxPainted], `data/battle/effets_peints.json`) : 13 images peintes en blanc
  sur fond transparent (`assets/fx/`, 3 à 93 Ko), teintées par la couleur de chaque famille.
  Gerbes : éclat, étincelle, flamme, goutte, poussière, brume, lueur (rotation au hasard, taille
  `echelle` [D]). Formes : trait de lame (arcs, estoc), onde (anneaux), colonne, tissage (dôme du
  Bouclier), éclair (rubans), sceau (image entière au sol). Une entrée sans image garde le dessin
  calculé. Chaîne : `art/effets/*.jpg` (Higgsfield, blanc sur noir) → `tools/assets/effets_peints.py`
  (cadrage sur la forme, luminance → transparence, bords fondus).
- **Vrais sons** : 26 bruitages tirés de 30 prises Mirelo SFX (`art/audio/higgsfield/combat/`) par
  `tools/audio/combat_reel.py` : fenêtre sur l'attaque la plus nette, extinction, volume commun
  (valeurs [D] mesurées, **pas encore écoutées**). Vision, voile et lien gardent leur synthèse.
  Nouveaux : `saut` (défense sur un coup au sol) et `onde` (le coup au sol lui-même).
- **Mixage** : en combat, un compresseur sur le bus Musique, déclenché par le bus Effets, efface la
  musique sous chaque coup (`audio.json` → `combat.mixage` [D] : seuil -22 dB, ratio 4, relâche
  260 ms) ; retiré en exploration.
- Cible de perf : au moins le Galaxy S21 (précision de Kevin du 11 décembre), à mesurer.

## Mouvement secondaire (voie A, lot A5)

- **Tissus qui vivent** ([SecondaryMotion], [SkirtLayout], `data/personnages/secondaire.json`) :
  les modèles Meshy n'ont pas d'os de tissu ; on en ajoute (une chaîne par secteur autour des
  hanches : 4 pour le pagne de Kamé, 6 pour la robe d'Alma), on leur confie une part des sommets
  de la jupe (le haut reste cousu, l'ourlet donne `influence` [D] au tissu), puis un
  `SpringBoneSimulator3D` « Tissus » les fait traîner, avec des capsules autour des cuisses et des
  tibias. La peau des jambes reste aux jambes (`chair` [D] : 9 cm pour Kamé, 4 cm pour Alma).
- Le maillage repondéré est calculé une fois par modèle et partagé (mêmes niveaux de détail) ;
  chaque corps n'a que sa peau. Coupé au niveau de graphismes bas (`tissus` dans `tiers.json`).
- Pas de cordon ni de pendentif mobiles : la clé de Kamé est peinte sur la tunique, ses cheveux
  sont courts et ceux d'Alma noués ; il n'y a pas de géométrie qui pend.
- Correctif : le ressort restait figé tant qu'on ne le relançait pas une fois le squelette dans
  l'arbre (`reset` différé, test `test_cloth_lags_behind_a_moving_body`).
- Planche : `xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 300x420
  -s tools/capture/planche_tissus.gd` (de face, de profil, de dos, au repos et en course qui avance).
- Reste visible : en pleine course, la jambe lancée soulève l'ourlet d'Alma et laisse voir un peu
  l'envers de la robe ; le genou levé perce encore un peu le devant (déjà là avant A5).

## Lisibilité (voie A, lot A6)

- **Personne caché** : le rang arrière se place dans les trous du rang avant, vu du plan de base
  ([method BattleStage.layout] : `echelon` 0,3 m de recul par ennemi du rang avant, `decalage_rang`
  0,85 m [D], `presentation.json` → `terrain`). Mesuré sur six rencontres de 3 et 4 ennemis : la
  silhouette la plus couverte l'était à 93 à 100 %, elle l'est à 40 % au plus.
- **Plaques de noms** : jamais à moins de 16 px [D] l'une de l'autre sur le côté ; une plaque gênée
  prend la place libre la plus proche (au-dessus, au-dessous ou à côté), jamais sur la file des
  tours ([method BattleHud.place_plate], calcul pur).
- Modou, Kouassi et Bakary portent leur propre modèle en combat (ils prenaient celui du capitaine).
- Test : `test_battle_readability`.
- Reste après A9 : 18 ennemis sur 119 sans corps (nuées, colosse, humains).

## Bestiaire (voie A, lot A7)

Dix bêtes en 3D par la chaîne des quadrupèdes (`docs/tech/personnages.md`) : hyène, lycaon, singe,
chien sauvage, varan, crocodile, sanglier, chacal, bélier, hippopotame, avec leur portrait. Elles
habillent 19 ennemis : les variantes prennent le corps de leur espèce (la Borgne et la hyène des
scories → hyène, le Grand Lycaon → lycaon, le lézard de braise → varan…). Une variante plus grande
que son modèle est agrandie (`CharacterModel.size_ratio` : `taille` du combattant / `taille` du
modèle ; le Grand Crocodile mesure deux fois le crocodile). Hauteurs [D] : varan 0,45 m, crocodile
0,5 m, chacal et singe 0,6 m, chien 0,7 m, lycaon 0,8 m, hyène 0,85 m, sanglier 0,9 m, bélier
1,1 m, hippopotame 1,6 m. Le singe et le chacal sont allégés sous 12 000 triangles
(`simplifie_permissif.mjs`). `decouper_planche.py --coupes=X1,X2` sépare les vues quand une queue
en touche une autre. Correctif : toutes les bêtes (loup et léopard compris) tournaient le dos à
leur cible, en combat comme en exploration (`yaw_offset_deg` passé de 180 à 0). Test :
`test_character_model` (corps, portrait, agrandissement, sens des bêtes).

## Serpents, poissons et objets (voie A, lot A8)

Corps sans pattes et objets par `tools/assets/chaine_rig.py` (squelette `chaine_*` de la queue,
côté +z, à la tête, côté −z ; poids partagés entre les deux os voisins ; animations
`chaine_anim.py` [D] : ondulation 7° par os, battement de poisson 14° → 3°, attaque qui dresse le
tiers avant puis frappe de 0,3 longueur ; objet : un os, balancement de 1,5°). 3D par TRELLIS sur
Kaggle (gratuit, MIT) : anguille de vase, Grande Couleuvre, serpent des racines, silure (et le
Grand Silure, agrandi), treuil ; mannequin et poteau repris du décor du chapitre 1. Hauteurs [D] :
serpent des racines 0,05 m, anguille 0,15, silure 0,45 (Grand Silure 0,6), couleuvre 0,5 (tête
dressée), treuil 1,4, mannequin et poteau 1,7. `--tete` se choisit à l'aperçu (tête à gauche).
Test : `test_chain_bodies_strike_forward`.

## Oiseaux et chauves-souris (voie A, lot A9)

Images gratuites (Higgsfield illimité, ailes ouvertes à l'horizontale), 3D par TRELLIS sur Kaggle,
puis `tools/assets/ailes_rig.py` : envergure sur x, tête vers −z, échelle cuite à l'envergure,
corps levé (centre à 0,6 m + 0,12 envergure [D], l'oiseau vole sur place au-dessus de sa case),
neuf os `aile_*` (racine, tête, queue, trois par aile, épaule à 12 % de l'envergure [D]) ;
animations `ailes_anim.py` [D] : battement de 32° (1,1 Hz au repos, 1,5 et 2,1 Hz en marche et en
course), bout d'aile en retard, attaque en piqué (+0,35 envergure vers l'avant, tête basse).
Sept ennemis : aigle des crêtes, aigle noir, Grand Aigle d'ardoise, Grand Calao, Héron de brume,
chauve-souris des galeries, Mère des galeries (chauve-souris géante [D], aucun dossier ne dit son
espèce). Envergures [D] : chauve-souris 1 m, aigle des crêtes 1,6, aigle noir 2,2, calao 2,4,
héron 3, Mère des galeries 4, Grand Aigle 4,5 ; `taille` = hauteur mesurée du modèle. Le héron
arrive ailes sur z (`--ailes=z`), tous ont la tête en +z en entrée (`--tete=+z`). Portraits dans
la main du lot A7 (référence de style), 0 crédit. Awa, Koffi et Yao, alliés, portent leur modèle.
Test : `test_winged_bodies_flap_and_dive`.

## Humains et Colosse de fer (voie A, lot A10)

Cinq corps riggés par Mixamo, 0 crédit : chasseur archer, poseur de pièges, élève de l'École (aussi
l'élève aîné allié [D]), frère de Tamo, Colosse de fer. Image Higgsfield illimitée en pose T, 3D
TRELLIS sur Kaggle, puis `glb_vers_obj.py` (qui soude désormais les sommets : sans cela l'auto-rigger
échoue), repères à 48 % / 28 % de la hauteur (docs/tech/personnages.md), « Breathing Idle »,
« Walking » et « Running » sur place ; le Colosse prend les clips « Mutant » [D] (posture lourde).
Classe soldat (12 000 triangles), masque de peau et teinte pour les quatre humains ; le Colosse porte
`"peau": false` dans `modeles.json` (fer, pas de peau : `test_skin_look`). Portraits dans la main du
lot A7.

## Collecteur et porteur de bouclier (voie A, lot A11)

Même chaîne, 0 crédit. Le collecteur est refait sans cape. Le 11 décembre au soir, l'auto-rigger de
Mixamo a refusé toute pose A (même l'archer déjà riggé au lot A10) et accepté du premier coup une image
refaite en vraie pose T, bras à l'horizontale : désormais, l'image source se fait en pose T
(docs/tech/personnages.md). Collecteur : 8 224 triangles, peau visée « cacao » [D] (la main mesurée,
dans l'ombre, tombait sur « nuit »). Porteur de bouclier : 7 144 triangles, peau visée « cacao » [D] ;
le bouclier n'est pas modélisé (l'image n'en porte pas) : objet à part, tenu à la main, à faire
plus tard [D]. Portraits dans la main du lot A7.

## Nuées (voie A, lot A12)

Les deux nuées (moustiques, fourmis rouges) ne sont pas un modèle mais un essaim dessiné dans le
moteur : `SwarmBody` (`game/battle/swarm_body.gd`) pose un `MultiMeshInstance3D` de petits insectes
bâtis en code (`SwarmMeshes`, moins de 120 triangles chacun, ailes et pattes marquées dans la couleur
de sommet) et un nuanceur (`swarm.gdshader`) les fait voler en orbites tremblées (mode `vol`) ou
grouiller en anneau au sol (mode `sol`), ailes battantes et pattes qui trottent, tournés dans le sens
de leur course. Aucun calcul par image côté CPU : le tirage de chaque insecte est dans ses données
d'instance. Le coup reçu fait luire tout l'essaim (`flash`). Réglages dans `data/battle/nuees.json`
[D] : 340 moustiques (rayon 0,55 m, 0,2 à 0,95 m du sol, 8,5 cm), 380 fourmis (rayon 0,7 m, 8 cm),
vitesses 1,6 et 1,0, couleurs. Portraits peints dans la main du lot A7.

## Humains nommés, premier lot (voie A, lot A13)

Huit personnages de l'histoire quittent la capsule, 0 crédit : Tidiane adulte (dès le chapitre 2,
aussi `tidiane_exercice` et `tidiane_adverse` [D]), Éla, Boué, Ramata (et `ramata_alliee`), Tchami,
Nafi, Abena, Sœur Ahou (et `ahou_maitre`). Leur look est provisoire [D]
(`docs/design/looks-provisoires.md`) : aucune fiche d'apparence n'existait. Même chaîne qu'aux lots
A10 et A11 (image en pose T, TRELLIS, Mixamo). Tchami n'a pas d'os de doigts (33 os au lieu de 65,
mains fermées) [D]. La robe d'Ahou montrait des taches noires (tissu sombre de la doublure qui perce
le tablier) : `tools/assets/boucher_taches.py --zone 0.3 0.95 0.5`, relancé jusqu'à 0 triangle sombre,
les repeint dans sa texture (`test_boucher_taches.py`).
Peaux visées [D] : Boué, Abena, Tidiane « cacao », Éla, Nafi « cannelle », Ramata, Ahou « acajou »,
Tchami « ébène ». Portraits peints à partir de l'image en pose T, dans la main du lot A7.

## Valeurs [D]

Durées des gestes (élan 0,28 s, estoc 0,2 s, bond 0,42 s), portée de l'élan (62 % du chemin,
72 % pour l'estoc), plans de caméra (`cameras`), lueur ×1,4 des formes, éclair d'écran 0,14
(impact lourd) et 0,28 (liée), couleurs de chaque famille, toutes les cinématiques. Ressorts des
tissus : raideur 6, freinage 0,6, gravité 0,4 ; capsules 7,5 cm (cuisse) et 5,5 cm (tibia).

## Vérifier

```bash
tools/test.sh -f battle_staging            # données, familles, liées, caméra, effets dans la scène
tools/test.sh -f secondary_motion          # tissus : poids, os, ressorts, capsules, traîne
xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 1280x720 \
  -s tools/capture/capture_attaques.gd [-- --techniques=foudre,lance_d_orage]   # build/captures/attaques/
tools/planche_attaques.sh                  # toutes les attaques de Kamé et d'Alma adultes, sur place, en planches
python3 tools/audio/synthese_combat.py     # régénère les 15 bruitages
```

## Suite

- Animations Mixamo de combat (coup, incantation, coup reçu, chute) pour Kamé et l'équipe : les
  gestes sont aujourd'hui des déplacements du corps entier.
- Combat dans les lieux : vérifier chaque plan de caméra dans les salles étroites (`part`).
