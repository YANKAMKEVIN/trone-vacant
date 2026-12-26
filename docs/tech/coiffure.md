# Coiffures HD des héros (lot B3 suite)

Suite du lot B3 « héros de près » (`docs/tech/visage.md`) : après les visages, les coiffures de
Kamé adulte, Tidiane, Alma adulte et Sékou refaites pour les gros plans des dialogues, **sans
crédit** (calcul seul). Essomba est rasé ; Ndoumbé garde sa tête d'un seul tenant (couronne).
Planche avant/après : `docs/tech/captures/coiffure_hd.jpg` ; Kamé : `docs/tech/captures/coiffure_kame_bloc.jpg`.

## Le problème

La coiffure Meshy détachée par `tools/assets/coiffure_a_part.py` est grossière de près : boules
de pâte à modeler, reflets dorés peints dans la texture, plaque pâle sur la nuque de Sékou. De
plus, la coiffure Meshy était la seule surface du dessus de la tête : le visage HD a un trou là.

## La chaîne (`tools/assets/coiffure/`, numpy et Pillow seulement)

`python3 tools/assets/coiffure/coiffure_hd.py <id> [--source GLB] [--sortie GLB]`

1. **Crâne** (`tete.py`) : ellipsoïde ajusté sur le bord du trou du visage, le bas de la coiffure
   Meshy (tempes, nuque, collés au crâne) et un sommet `crane_marge_haut_m` sous le haut de la
   coiffure ; jamais au-dessus de la coiffure Meshy ; le visage HD là où il existe. Les morceaux
   de coiffure Meshy égarés loin de la tête (Tidiane) sont écartés d'abord.
2. **Dessous ras** : les triangles Meshy de la tête rabattus sur le crâne (1,5 mm au-dessus),
   texture de petites boucles serrées (`texture.ras`) : tempes dégradées, raie entre les tresses.
   Alma : les bouts de tresses Meshy sur le col restent en place sous les nouvelles tresses
   (`garder_bas`), sans quoi le col montre des trous.
3. **Mèches** (`styles.py`, `meches.py`) : tubes fermés, racines tirées sur la surface Meshy et
   espacées (tirage de Poisson) :
   - `vanilles` (Tidiane) : boucles torsadées dressées sur le dessus et en frange au ras du
     front (elles couvrent la lisière en dents de scie peinte), spirale de boucle, deux torons ;
   - `tresses` (Alma) : tresses fines nées sous le bandeau, aucune devant le visage, qui suivent
     la pente du crâne puis tombent sans traverser la tête ni le corps, trois torons ;
   - `ras` : petites boucles couchées vers l'arrière (Sékou jusqu'au 26 décembre) ;
   - `locks` (Kamé) : locks du dessus qui retombent vers l'avant sur le front, côtés rasés ;
     avec `cartes`, chaque ligne porte un ruban peint (mèches plates) au lieu d'un tube.
4. **Texture des mèches** (`texture.meches`) : torons en hélice, sillons sombres, fibres ; le tube
   suit la même hélice (pas = torons / `v_par_metre`), les bosses de la géométrie tombent sur les
   torons clairs. 256 × 512 et 256 × 256 px, compressées pour le GPU.
5. **Peau** : chaque anneau prend les poids du point le plus proche (coiffure Meshy, visage et,
   pour les tresses, haut du corps), lissés le long de la mèche. Même squelette, aucune animation
   touchée.
6. **GLB** : le nœud `Coiffure` garde son nom (deux surfaces, matériaux `coiffure_ras` et
   `coiffure`, marque `extras.coiffure_hd`) ; les données orphelines sont retirées. L'outil refuse
   une coiffure déjà HD : relancer depuis la version git (`git show REV:chemin > /tmp/x.glb`,
   `--source /tmp/x.glb`).

Réglages [D] par héros : `data/personnages/coiffures.json` (écart, rayon, longueur, boucle,
renflement, effilage, couleurs, graine…).

**Kamé : coiffure modélisée d'un bloc (style `maillage`, `bloc.py`, 12 décembre)** : les tubes
puis les mèches plates (`cartes.py`, toujours disponibles) ont été refusés. Kevin a choisi parmi
quatre propositions peintes sur la tête de Kamé (GPT Image, Higgsfield illimité) la n°1 : dégradé
rasé, locks fines qui tombent sur le front et d'un côté. Chaîne :
1. quatre vues de la coiffure seule sur une tête de mannequin (face, profil, dos, trois quarts ;
   `trone-vacant/b3-coiffures/kame_locks_vues.png` dans les fichiers du projet) ;
2. Higgsfield `multi_image_to_3d` (Meshy, texturé, 30 000 triangles, 30 crédits), allégé par
   gltf-transform (`simplify --ratio 0.6 --error 0.004`) : `art/coiffures/kame_locks_meshy.glb` ;
3. `bloc.py` : tri coiffure / mannequin par la texture (un coin sombre suffit), crâne du mannequin
   (sommet le plus proche du centre dans chaque direction du haut, ajusté en ellipsoïde) envoyé
   sur l'ellipsoïde du crâne du héros (échelle axe par axe à ±10 % de la moyenne, `echelle`,
   `decalage_m`), sommets ressortis à 3 mm au-dessus du crâne ; texture recadrée sur la coiffure
   (1 024 px), gris du mannequin rendu transparent avec un grain (`fondu_*`) : le bas du dégradé
   se découpe au pixel, sans dents de triangles. Matériau `coiffure_cartes` (deux faces, découpe).
   17 000 triangles.
4. **Crâne refermé** (`fermer_crane`, `crane.py`, remarque de Kevin du 12 décembre : « un souci
   sur comment tu as posé la coiffure ») : de dos, le trou du visage HD sous l'ancienne coiffure,
   son bord en dents de scie peint en noir et le masque de cheveux de la nuque se voyaient sous le
   dégradé. Le dessous (triangles Meshy rabattus à 1,5 mm) devient de la peau sous `cuir_au_dessus`
   (matériau `crane_peau` = celui du visage, masque peau dans [SkinLook]) et un cuir chevelu
   sombre au-dessus (matériau des cartes, texel opaque sombre : plus de taches claires entre les
   locks). Il prend les normales du visage le plus proche (`normale_m`) et ses UV près du raccord
   (`uv_visage_m`). La texture du visage est repeinte autour de l'ancienne coiffure : cheveux
   peints (`bord_peint_m`, `sombre`), noir et sombre hors de la face (`sombre_nuque`, la face et
   la barbe protégées : `face_cos`, `noir_m`, `nuque_cos`), puis peau lissée en 3D près de la
   coiffure (`nuque_pres_m` à `nuque_loin_m`, flou `nuque_flou_m`, la face gardée en fondu par sa
   normale, `face_garde_cos`) : aucune couture entre les îles d'UV, marge des îles repeinte. Les
   normales du visage y sont lissées (`crane_visage.py`). Le masque `<id>_visage_peau.png` y devient
   de la peau. Le gris du dégradé prend la couleur des cheveux (bande claire sinon). Reste : de
   légères facettes à la nuque, visibles de dos en très gros plan. Planche :
   `docs/tech/captures/coiffure_kame_bloc.jpg`.
Tidiane garde ses vanilles, avec le profil renflé de la v2 (`renflement`,
`effilage`, sans retombée). Reflets des mèches : `meches_reflet` 0,15 pour tous.

**Sékou : couronne fermée (style `couronne`, `couronne.py`, 26 décembre)** : la calotte `ras` était en
plaques, décollée du crâne (fente noire, plaque blanche au sommet), et la peinture gardait une tache au
front et un disque gris sous l'oreille. `python3 tools/assets/coiffure/couronne.py sekou --source GLB_AVANT`
(la version d'avant : `git show 250c4731:assets/personnages/sekou/sekou.glb`) :
1. une pièce de crâne lisse, tirée d'une sphère géodésique, remplace dans `Visage` les gros triangles du
   dessus ; même carte UV, normales fondues avec celles du front et de la nuque ;
2. la couronne est une coque fermée, à relief de petites touffes, qui part du crâne et y revient ;
3. `retouche_visage.py` recouvre les ratés de la peinture par de la peau voisine ou en miroir, au ton du
   bord. Réutilisable pour tout visage HD.
Les corps qui empruntent celui de Sékou en profitent. Au foyer du refuge, l'orange de sa peau n'est **pas**
un défaut du rendu logiciel : le rendu `mobile` (Vulkan) le montre aussi. Il vient du feu du lieu
(`data/lieux/refuge_maitres.json`, `torches[0]`), à deux mètres du visage ; rien n'y est changé ici.

## Matière

[SkinLook] reconnaît les matériaux `coiffure*` et met `meches` à 1 : contour et velours (faits
pour une chevelure sculptée d'un bloc) et relief de bruit ramenés à `meches_reflet` (0,15 [D],
`data/personnages/peau.json`), sinon les tubes fins, presque tout en bords, sortaient dorés.

## Budget et téléphone

Classe `coiffure` des héros et principaux (`data/personnages/budget.json`) : 22 000 triangles et
1 024 px au plus [D], comptés à part du corps par `tools/check_characters.py`. Mesuré : Sékou
12 600, Kamé 18 600 (bloc), Tidiane 15 700, Alma 20 600 (dessous compris). Godot fabrique les niveaux de
détail à l'import : de loin, la coiffure tombe à quelques milliers de triangles. GLB : +3,3 Mo en
tout (assets 294 Mo). Coût sur le S21 à mesurer avec le lot (gros plan de dialogue à deux).

## Tests

- `tools/assets/coiffure/test_coiffure.py` (CI, contrôles) : faces tournées vers l'extérieur (bug
  du lot : toutes jetées par le moteur), torons de la géométrie sur ceux de la texture, textures
  qui se répètent, écart des racines, couture des UV, crâne sous la coiffure malgré les morceaux
  égarés (bug de Tidiane), boucles rondes qui ne pendent pas, locks seulement sur le dessus, qui retombent vers l'avant sans traverser le crâne, atlas des cartes (locks et vide) et ruban couché sur la tête ; `test_hair_hd.gd` : la surface des cartes prend son shader.
- `tools/assets/coiffure/test_couronne.py` (CI) : crâne de Sékou sans trou, cheveux à moins de 2 cm du
  crâne, retouche au ton du bord.
- `tests/integration/test_hair_hd.gd` : chaque héros réglé a sa coiffure HD à deux surfaces,
  `meches` sur elle seule, budget à part.
- Planche : `godot --path . -s tools/capture/planche_gros_plan.gd -- kame_adulte tidiane alma_adulte sekou`.

## Kamé enfant : coque crépue (`boucles.py`, 26 décembre)

Les grosses boucles sculptées dans le corps (pâte à modeler, reflets roses et blanchis) sont retirées.
Une coque fermée à petites touffes, sombre et mate, prend leur place (nœud « Coiffure »), calculée sans
génération. Lisière, relief et peinture autour de l'oreille : `data/personnages/boucles.json` [D].
L'outil part toujours du GLB et du masque d'avant (`--source`, `--masque`). Test : `test_boucles.py`.
Un crâne grossier (`crane_finesse`) ferme la tête du corps sous la coque, et le corps reste le dernier
maillage du modèle : sa hauteur se mesure encore (1,33 m, 1,35 m avec les cheveux). Puis, toujours,
l'allègement qui tient le budget des lieux au niveau bas (26 460 → 17 990 triangles, coutures, normales et
UV gardées) : `node tools/assets/simplifie_permissif.mjs kame.glb kame.glb --parts=kame:0.62,coiffure:0.8 0.008`.

## Reste à faire

- Alma enfant (pas de coiffure à part) et les personnages secondaires : même outil
  après `coiffure_a_part.py` s'ils passent en gros plan.
- Tidiane : la houppe du sommet suit encore la forme Meshy.
