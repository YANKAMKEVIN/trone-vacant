# Personnages en 3D

Chaîne de production et budgets des personnages (Kamé, Alma, Nalé, Fatou, Ndoumbé, Essomba, le
garde, le porte-brandon, le capitaine d'Essomba, les frères et sœurs de la grande cour :
Kouassi, Seydou, Modou, Akissi, Bakary, Mariam, Awa, Yao, Koffi ; au chapitre 1 : Maître Sékou,
Tidiane, le berger, le marchand, et deux bêtes, le loup gris et le léopard des brumes). Même règle que tout le jeu : une seule main artistique, le rendu de `DA_KAME`.

## Chaîne

1. **Planche de modèle** (gratuite) : Codex sur le Mac, `trone-vacant-art/generer_refs.sh ID REF…`
   (prompts `prompts/MODELE_<ID>.txt`, références : l'illustration du personnage et `DA_KAME`
   pour le rendu). Trois vues à la même échelle sur fond gris uni, **pose A**, rien dans les mains,
   pieds visibles. Copies dans le dossier du projet, `trone-vacant/personnages/`.
2. **Découpe** : `tools/assets/decouper_planche.py PLANCHE.png DOSSIER` → `face.png`, `profil.png`,
   `dos.png` carrés, même échelle.
3. **Conversion en 3D** (payante, prix annoncé à Kevin avant) : Higgsfield `generate_3d`, modèle
   `multi_image_to_3d` (Meshy, 30 crédits) avec les trois vues ; texture sans PBR, triangles,
   pose A, `target_polycount` = budget de la classe. Téléversements et téléchargements faits
   depuis le Mac (le conteneur n'atteint pas les serveurs de Higgsfield).
4. **Squelette et animations** : `tools/assets/glb_vers_obj.py MODELE.glb SORTIE.zip HAUTEUR`
   (OBJ + texture pour Mixamo), puis Mixamo (compte Adobe personnel de Kevin) : marqueurs,
   squelette standard (65 os au plus), puis une animation par fichier, FBX binaire « With Skin »,
   30 images/s, sans réduction ; marche et course « In Place ». Zips hébergés par Higgsfield
   (`media_upload`) et glissés dans le champ d'envoi de Mixamo ; pour « Talking », choisir d'abord
   « Sitting Talking » puis « Talking » (sinon l'aperçu reste en pose T). Si l'auto-rigger renvoie
   « Unknown error while generating motion » ou revient aux repères, les repères sont mal placés
   (trop bas, le plus souvent) : menton sous la lèvre, poignets à la jointure de la main, coudes
   au pli, genoux à la rotule, entrejambe à la fourche des jambes (Kevin, 10 décembre). Un poignet posé sur un brassard (Tidiane) fait échouer le rigging : le mettre là où la main commence. Sous une robe longue (le marchand), placer genoux et entrejambe aux proportions du corps (entrejambe vers 47 % de la hauteur, genoux vers 28 %). Plus généralement, quand les vêtements cachent les jambes (tunique, pagne, cape), l'entrejambe va à 48 % de la hauteur depuis le sol et les genoux à 28 %, même si l'ourlet est plus bas (lot A10 : l'élève passe ainsi après quatre refus). Les modèles TRELLIS arrivent en triangles séparés : `glb_vers_obj.py` soude les sommets par position, sinon l'auto-rigger échoue sans message. Une grande cape qui enveloppe les bras (le collecteur) fait échouer le rigging quels que soient les repères. Depuis le 11 décembre au soir, l'auto-rigger refuse les modèles en pose A (bras à 45°), même un modèle qu'il acceptait la veille : l'image source se fait en vraie pose T, bras à l'horizontale (lot A11). L'erreur exacte se lit dans la réponse de `/monitor` (outils réseau du navigateur). Au minimum `repos` ; `marche`
   et `course` pour qui se déplace ; `parler` pour les dialogues.
5. **GLB du jeu** : `godot --headless --path . -s tools/assets/mixamo_glb.gd -- brut.glb
   repos=repos.fbx marche=marche.fbx …` fusionne les FBX (maillage du premier, une animation
   par fichier, en boucle, matériau mat) ; puis `tools/assets/glb_alleger.py brut.glb
   assets/personnages/<id>/<id>.glb HAUTEUR [TEXTURE_PX]` soude les sommets, recalcule des normales lisses
   (Mixamo les rend par face), garde 4 os par sommet, passe la texture en JPEG et cuit l'échelle
   (Mixamo lit l'OBJ en centimètres) ; enfin `gltf-transform weld` puis `gltf-transform simplify
   --ratio R --error 0.01` (R = budget de la classe ÷ triangles) ramène le maillage au budget
   sans toucher au squelette ni aux animations. Identifiant = `data/recit/personnages.json` ; déclaré dans
   `data/personnages/modeles.json` (et `figure` dans `data/battle/combattants.json` pour le
   combat) ; ligne dans `docs/droits/registre.md`.
   **Version haute** (`<id>_haut.glb`, `docs/tech/budget-s21.md`) : lancer TRELLIS avec
   `SIMPLIFY=0.5 TEXTURE_SOURCE=2048` (`tools/image3d/kaggle/lancer.sh`, environ 60 000 triangles),
   rigger ce maillage dense, puis tirer les deux fichiers du même GLB riggé : `glb_alleger.py … 2048`
   et `simplify` au budget `haut` de la classe pour `_haut`, `glb_alleger.py … 1024` et `simplify`
   au budget allégé pour `<id>.glb` (mêmes os, mêmes animations).
   Commiter aussi les `.import` et les `_0.jpg` extraits par l'import de Godot (un petit projet
   à part suffit), textures en `compress/mode=2` : sinon `check_budget` refuse l'APK.
6. **Contrôles** : `tools/check_characters.py` (CI, job Contrôles) vérifie triangles, textures,
   os, squelette Mixamo et animations nommées ; `tests/integration/test_character_model.gd`
   charge chaque modèle, vérifie sa taille et joue ses animations.

## Bêtes à quatre pattes

Mixamo ne rigue que des bipèdes. Pour une bête : planche `MODELE_<BÊTE>` (profil au centre,
face, dos ; debout, pattes bien séparées, queue tendue), Meshy comme pour les humains, puis
`tools/assets/quadrupede_rig.py MESHY.glb assets/personnages/<id>/<id>.glb HAUTEUR [TEXTURE_PX]`.
Le script trouve sur le maillage les quatre pieds (le bout de queue qui traîne au sol est écarté),
le ventre et le dos, pose 25 os `bete_*` (bassin, dos, poitrine, cou, tête, museau, cinq os de
queue, trois par patte), calcule les poids de peau (distance aux os, pattes cloisonnées par côté
et par paire) et écrit quatre animations procédurales en boucle (`quadrupede_anim.py`, [D]) :
`repos` (souffle, tête qui regarde, queue), `marche` (pas en quatre temps), `course` (trot) et
`attaque` (ramassé, bond, morsure). `tools/assets/quadrupede_apercu.py BETE.glb apercu.png` pose
le maillage à quelques instants de chaque animation, sans Godot, pour relire le résultat. Dans
`modeles.json`, une bête porte `"squelette": "quadrupede"` (contrôlé par `check_characters.py`) et
`"yaw_offset_deg": 180`, comme un humain : le museau du GLB regarde +z. **Toujours donner `--tete`** et relire
l'aperçu : deviné, il a posé onze squelettes sur douze queue devant (les bêtes marchaient et bondissaient à
reculons, corrigé le 23 décembre 2026 en repassant les GLB du jeu dans l'outil, peinture intacte). Au combat,
[BeastReaction] ajoute par-dessus les clips le recul d'un coup et la chute sur le flanc (`ressenti.json`, `betes`).

## Âges : deux Kamé et deux Alma

Les jumeaux ont deux corps : enfants de 12 ans (`kame`, `alma` : prologue, chapitre 1 de Kamé,
chapitre 3 de Sika) et adultes de 19 ans (`kame_adulte`, `alma_adulte`) après le saut de sept ans
de chacun. `data/personnages/ages.json` donne, pour chaque figure d'enfant, son adulte, le drapeau
du saut (`chapitre1.fini`, `chapitre3.fini`), le héros jouable qui la porte et la taille adulte [D]
(1,78 m et 1,68 m). [CharacterAge] (`core/characters/`) choisit la figure avec les drapeaux de la
partie ; `CharacterModel.create` l'applique à tout corps posé (scènes, compagnons, combat), le
combat met Kamé dans sa locomotion adulte, le joueur prend `locomotion_adulte` de
`data/partie/heros.json`, et la caméra qui le suit relève ses hauteurs visées dans le rapport des
tailles (`FollowCamera.height_scale_for`). Tant que le modèle adulte n'est pas déclaré dans
`modeles.json` (et sa locomotion livrée), le jeu garde l'enfant.

Les deux adultes sont livrés (11 décembre) : planches validées par Kevin, Meshy 22 000 triangles,
Mixamo (repos « Breathing Idle », marche « Walking » et course « Running » sur place ; « Talking »
pour Alma), `data/player/locomotion_kame_adulte.json` et `locomotion_alma_adulte.json` (foulées
mesurées par `mesurer_foulees.gd -- res://data/player/locomotion_<id>.json`). La capsule
physique du joueur reste celle de l'enfant [D] (1,35 m : rien ne change pour les passages bas).
Vérifié par `tests/unit/test_character_age.gd` (chaque départ direct montre l'âge de son
chapitre) et `tests/integration/test_adult_twins.gd` (modèle, foulées, boucles, coiffure, caméra).

**Coiffure en pièce à part** (décision de Kevin du 11 décembre) : après `masque_peau.py --ecrire`,
`tools/assets/coiffure_a_part.py assets/personnages/<id>/<id>.glb` détache la coiffure du maillage
Meshy (graines vertes du masque de la couleur des cheveux, puis voisines de même couleur : les
tresses longues suivent, un bandeau ou des perles restent au corps) dans un nœud « Coiffure » qui
suit le même squelette ; `SkinLook` lui donne la matière des cheveux sur toute sa surface. Relire
le découpage : `tools/capture/planche_cheveux.gd -- --coiffure-seule <id>`.

## Règles de dessin

- **Coiffures variées** (Kevin, 10 décembre) : afro, locks, nattes, crâne rasé, tresses, etc.,
  pour les hommes comme pour les femmes ; ne pas reprendre la même coiffure d'un personnage à
  l'autre. Les personnages déjà faits ne changent pas.

## Budgets [D] (`data/personnages/budget.json`)

| Classe | Exemples | Triangles | Texture |
|---|---|---|---|
| héros | Kamé, Alma | 22 000 | 2 048 px |
| principal | Nalé, Fatou, Ndoumbé, Essomba, Seydou, Akissi, Mariam | 20 000 | 2 048 px |
| soldat | garde d'Essomba, porte-brandon, capitaine ; Kouassi, Modou, Bakary, Awa, Yao, Koffi | 12 000 | 1 024 px |
| figurant | foule de la fête | 6 000 | 1 024 px |

Chapitre 1 : Sékou et Tidiane en principal, le berger et le marchand en soldat, le léopard des
brumes (boss) en principal, le loup gris en soldat.

Visage HD (lot B3, `docs/tech/visage.md`) : six héros ont en plus un nœud « Visage » (24 000
triangles et 2 048 px au plus [D], comptés à part du corps).

Total des personnages visibles en même temps : 160 000 triangles au plus (4 alliés et 4 ennemis
en combat), dans le budget de scène du niveau moyen (S21) (400 000 avec le décor). Les niveaux
de détail sont fabriqués par Godot à l'import et choisis par `lod_threshold` du niveau de
graphismes. Grande cour [D] : les six frères et sœurs qu'on y croise passent en soldat (12 000)
et les trois qui parlent dans la scène (Seydou, Akissi, Mariam) restent en principal, pour tenir
les 160 000 avec Kamé (≈ 150 000).

## Code

`CharacterModel` (`game/characters/character_model.gd`) : charge le GLB d'un personnage d'après
`modeles.json`, le pose sur la couche des personnages (lumière de personnage), joue en boucle
l'usage demandé (`idle`, `walk`, `talk`…) avec un fondu de 0,2 s. Sans modèle, `create` rend null
et l'appelant garde son volume neutre. Kamé garde son animateur de déplacement (`KameModel`).

## Repos vivant (lot « personnages vivants », 14 décembre)

Les clips Mixamo de repos sont presque immobiles : les humains avaient l'air figés. [IdleLife]
(`game/characters/idle_life.gd`, `SkeletonModifier3D`) ajoute par-dessus le clip de repos et de
parole un souffle de la poitrine, une tête qui flotte (lacet et tangage lents) et un léger
appui d'une jambe à l'autre. Rotations dans l'espace du squelette (indépendantes des axes de
chaque os), phase propre à chaque personnage, fondu de 0,4 s : nulle en marche, course et combat.
Réglages [D] : `data/personnages/repos_vivant.json` (`"repos_vivant": false` dans `modeles.json`
pour couper un personnage). Bêtes exclues. Test : `tests/integration/test_idle_life.gd`.
Kamé : la force suit le poids de repos de son arbre (`IdleLife.external`), nulle en combat, geste et nage.
**À juger à l'œil sur téléphone** (amplitudes de l'ordre du degré) ; coût non mesuré sur S21
(quatre os par image, au repos seulement).
