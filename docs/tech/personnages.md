# Personnages en 3D

Chaîne de production et budgets des personnages (Kamé, Alma, Nalé, Fatou, Ndoumbé, Essomba, le
garde, le porte-brandon, le capitaine d'Essomba, et les frères et sœurs de la grande cour :
Kouassi, Seydou, Modou, Akissi, Bakary, Mariam, Awa, Yao, Koffi). Même règle que tout le jeu : une seule main artistique, le rendu de `DA_KAME`.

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
   au pli, genoux à la rotule, entrejambe à la fourche des jambes (Kevin, 10 décembre). Au minimum `repos` ; `marche`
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
6. **Contrôles** : `tools/check_characters.py` (CI, job Contrôles) vérifie triangles, textures,
   os, squelette Mixamo et animations nommées ; `tests/integration/test_character_model.gd`
   charge chaque modèle, vérifie sa taille et joue ses animations.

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

Total des personnages visibles en même temps : 160 000 triangles au plus (4 alliés et 4 ennemis
en combat), dans le budget de scène de l'A53 au niveau moyen (400 000 avec le décor). Les niveaux
de détail sont fabriqués par Godot à l'import et choisis par `lod_threshold` du niveau de
graphismes. Grande cour [D] : les six frères et sœurs qu'on y croise passent en soldat (12 000)
et les trois qui parlent dans la scène (Seydou, Akissi, Mariam) restent en principal, pour tenir
les 160 000 avec Kamé (≈ 150 000).

## Code

`CharacterModel` (`game/characters/character_model.gd`) : charge le GLB d'un personnage d'après
`modeles.json`, le pose sur la couche des personnages (lumière de personnage), joue en boucle
l'usage demandé (`idle`, `walk`, `talk`…) avec un fondu de 0,2 s. Sans modèle, `create` rend null
et l'appelant garde son volume neutre. Kamé garde son animateur de déplacement (`KameModel`).
