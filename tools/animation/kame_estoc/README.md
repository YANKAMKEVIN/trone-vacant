# Estoc de référence de Kamé enfant (`kame_lance_estoc`)

Deuxième passe sur l'estoc seul, pour en faire l'animation de référence du jeu. Les deux autres
gestes (percée, balayage) ne sont pas retouchés : ils gardent leurs clés et leur prise « creux ».

## Refaire

```bash
python3 tools/animation/kame_estoc/estoc.py                       # clés de l'estoc dans gestes.json
blender -b --factory-startup -noaudio -P tools/animation/kame_estoc/poignets.py   # (si les poses changent) roulis, coudes, glissade
python3 tools/animation/kame_estoc/estoc.py
tools/animation/kame_lance/fabriquer.sh <python avec Pillow>      # cuisson, GLB, Godot, manifeste, vidéos, planches
tools/animation/kame_estoc/video_avant_apres.sh <glb_avant> assets/personnages/kame/kame_lance.glb art/animation/kame_lance/kame_estoc_avant_apres.mp4 <python>
blender -b --factory-startup -noaudio -P tools/animation/kame_estoc/gros_plans.py -- kame_lance_estoc <dossier> 0 0.33 0.6 1.0
```

Tout tourne sans fenêtre ni son (Blender `-b -noaudio`, Godot `--headless`).

## 1. Inventaire Mixamo et squelette

- **Kamé** : `assets/personnages/kame/kame.glb`, construit par `tools/assets/kame_glb.py` depuis le
  rig Mixamo de `Kame_pour_Mixamo.zip` (obj sans os envoyé sur Mixamo). 34 os `mixamorig:*`,
  pose de repos en **A**, 1,35 m, regarde -Y dans Blender (+Z dans Godot). Doigts : seulement
  pouce et index (Thumb1-3, Index1-3) ; majeur, annulaire et auriculaire sont rigides avec la main,
  sculptés en poing à moitié fermé. Avant-bras 0,18 m, bras 0,161 m : allonge d'environ 0,34 m.
- **Animations Mixamo du projet** : `mixamo/combat/*.fbx` (dont `bayonet_stab`, `sword_and_shield_slash`,
  `standing_melee_attack_*`) et `mixamo/exploration/*.fbx` ; dans le dépôt, `assets/animations/mixamo/clips_combat.scn`
  (l'ancien `frappe_lance` = `bayonet_stab.fbx` de 0,25 à 1,8 s, impact 0,6 s).
- **`bayonet_stab.fbx`** (le plus proche d'un estoc à deux mains) : squelette Mixamo standard de
  33 os en pose **T**, échelle 0,01 et rotation X 90° sur l'armature, index mais **pas de pouce**,
  30 images/s. Mouvement : arme ramenée à la hanche (images 13 à 21), fente profonde jambe gauche
  devant (29 à 41), retour vers l'image 65.
- **Écarts** : pose T contre pose A (épaules et coudes tournés de 35 à 45°), proportions adultes
  contre enfant (bassin à 0,65 m chez Kamé), roulis des mains et des avant-bras différents d'un
  rig à l'autre (35° de torsion au repos entre avant-bras et main chez Kamé). Recibler par
  rotations locales tord donc les épaules, les poignets et les chevilles.
- **Reciblage d'essai** : `recibler.py` (rotations globales relatives à une « pose T commune »,
  bassin mis à l'échelle de la hauteur des hanches). Il marche pour le haut du corps mais donne une
  fente adulte trop profonde (genou avant à 95°, pagne ouvert) et une arme tenue comme une
  baïonnette (crosse à la hanche, sans glissade de la main avant). **Décision** : pas de clip
  Mixamo dans l'estoc ; on en garde le rythme (charge à la hanche, poussée des jambes, retour) et
  l'estoc est posé à la main sur le rig de Kamé, ce qui garde le squelette Godot intact.

## 2. Pagne (vêtement anguleux)

Cause : **les poids**. Les panneaux du pagne sont des îlots de maillage séparés, peints presque
entièrement sur une seule cuisse (356 sommets sur 1 363 à plus de 0,95 sur LeftUpLeg ou RightUpLeg). Quand
une cuisse monte, son panneau la suit comme une plaque rigide et montre ses faces internes.
Correction (`../kame_lance/jupe.py`, appliquée à l'atelier et à l'export) : dans les 15 îlots
du pagne seulement, haut cousu au bassin, part des deux cuisses montant jusqu'à 62 % à l'ourlet,
partagée selon le côté. Les cuisses nues (îlots collés à l'axe de la jambe) gardent leurs poids.
Maillage, UV, topologie et squelette inchangés. **`kame.glb` n'est pas modifié** : le jeu prend le
maillage dans `kame.glb` et seulement les animations dans `kame_lance.glb` ; pour que la
correction se voie en jeu, il faut l'appliquer à `kame.glb` (même script), décision de Kevin.

## 3. Phases

`estoc.json` : poses de garde, charge, contact, fixation (léger prolongement), retrait ; chaque
canal (bassin, buste, regard, épaules, lance, main gauche, coudes, pieds) a ses propres instants,
pour que le bassin parte et arrive avant le buste, et le buste avant la lance. Courbes : douces
pour la préparation et la récupération, accélération jusqu'au contact, freinage court après.
Pied avant avancé de 0,10 m (levé 0,36 → 0,50 s, posé avant le contact), ramené à 1,12 → 1,34 s ;
talon arrière levé à la poussée.

## 4. Prise

`../kame_lance/prises.json` : prise « poing », la hampe passe dans le canal du poing fermé du
modèle (trouvé par recherche géométrique : dégagement 13 mm, doigts tout autour), doigts au repos
(les doigts du modèle sont déjà sculptés fermés). La main droite tient le manche à 0,38 m derrière
l'origine de la maille, près du talon. La main gauche glisse le long du manche (0,32 → 0,15 m de
la main droite pendant la poussée). `poignets.py` choisit le roulis de chaque main autour du manche,
un pôle de coude fixe par bras et la glissade pour garder les poignets dans une plage naturelle et les mains hors du corps
(`../kame_lance/corps.py` : marge au profil du tronc mesurée au repos).
Attache à donner au jeu : `lance.prises.poing` du manifeste.

## 5. Contrat Godot (mesuré sur le GLB réimporté, `art/animation/kame_lance/manifeste.json`)

| Mesure | Avant | Après |
|---|---|---|
| Nom, squelette | `kame_lance_estoc`, 34 os | inchangés (écarts de squelette : aucun) |
| Durée / contact | 1,55 s / 0,60 s | 1,55 s / 0,60 s (marqueur réel : pointe la plus avancée entre 0,60 et 0,68 s) |
| Portée au contact | 1,32 m | **1,81 m** |
| Racine, boucle, échelle | non animée, non bouclé, aucune | inchangés |
| Glissement des pieds posés | — | gauche 1,1 cm (pas volontaire en avant), droit 0,1 cm |
| Pieds sous le sol de garde | — | 0,8 mm au plus |
| Retour en garde (dernière image / première) | saut de 0,8° | 0,1° |
| Main gauche hors du manche | — | 1 mm au plus |
| Poignets (flexion / inclinaison max) | droit ~180° (cassé) | droit 66° / 28°, gauche 60° / 19° |

Convention de portée : distance horizontale (axe Z de Godot, vers l'avant) entre l'origine de
Kamé au sol et la pointe du fer, au contact, lance à l'attache « poing » et à l'échelle du jeu.
Attache « poing » (`BoneAttachment3D` sur `mixamorig_RightHand`, Godot YXZ) :
position (-0,2141 ; -0,0198 ; -0,2763), rotation (0 ; -52,90 ; 102,12) degrés.

## 6. Preuves (`art/animation/kame_lance/`)

- `kame_estoc_avant_apres.mp4` : ancien en haut, nouveau en bas, face, profil, trois quarts,
  ×1 puis ×0,25, lumière simple puis lumière de jeu (soleil chaud, ciel bleu), sans flou ni
  secousse. Refaire : `preuves.sh build/kame_estoc/avant/kame_lance_avant.glb <python>`.
- `gros_plans_estoc_{main_D,main_G,pieds,pagne}.png` : cinq phases × trois vues.
- `poses_cles_estoc.png` : sept instants × trois vues.
- `kame_lance_travail.blend` : contrôles nommés (`cible_main_D/G`, `pole_coude_D/G`, `pole_genou_D/G`, `sol_D/G`, `pied_D/G`,
  `lance_ctrl`), actions cuites.
- `estoc_camera_combat_godot.{png,mp4}` : capture sous la caméra de combat, CI `lance_originale` (run 49850649528) sur la branche d'essai
  `claude/kame-estoc-capture` (attache et portée nouvelles posées dans les données ; non fusionnée).

## 7. Défauts restants et limites

- **Le jeu doit suivre** : la prise du jeu est unique par figure ; l'estoc demande l'attache
  « poing », la percée et le balayage gardent « creux ». Il faut une prise par technique dans
  `authored_combat_3d.gd` (Codex). La portée passe de 1,32 à 1,81 m : espacement à revoir.
- **Pagne** : corrigé seulement dans `kame_lance.glb`. `kame.glb` (et le SecondaryMotion qui part
  de ses poids) garde les anciens poids tant que Kevin n'a pas validé de le changer. Léger
  crénelage à l'arrière de la cuisse dans la fente la plus profonde.
- **Doigts** : seuls pouce et index ont des os ; le poing est sculpté, il ne serre pas
  davantage au contact. Un serrage visible demanderait des os de doigts (intervention de rig).
- **Coudes** : un pôle par bras pour tout le geste ; de face au contact les coudes s'ouvrent
  largement. Le poignet droit monte à 66° de flexion au contact (dans la plage humaine, mais
  marqué). Le bras droit reste replié pendant la poussée (main arrière contre la hanche) : choix
  de garde basse, à reprendre à la main si on veut un bras qui pousse davantage.
- **Percée et balayage** (hors périmètre) : poignet droit mesuré à 130–180°, à refaire avec la
  même méthode.
- **Lumière de jeu** dans Blender : approximation (EEVEE), la vérité reste la capture Godot.
