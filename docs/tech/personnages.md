# Personnages en 3D

Chaîne de production et budgets des personnages (Kamé est le premier ; Alma, Fatou, Nalé et les
soldats suivent). Même règle que tout le jeu : une seule main artistique, le rendu de `DA_KAME`.

## Chaîne

1. **Planche de modèle** (gratuite) : Codex sur le Mac, `trone-vacant-art/generer_refs.sh ID REF…`
   (prompts `prompts/MODELE_<ID>.txt`, références : l'illustration du personnage et `DA_KAME`
   pour le rendu). Trois vues à la même échelle sur fond gris uni, **pose A**, rien dans les mains,
   pieds visibles. Copies dans le dossier du projet, `trone-vacant/personnages/`.
2. **Découpe** : `tools/assets/decouper_planche.py PLANCHE.png DOSSIER` → `face.png`, `profil.png`,
   `dos.png` carrés, même échelle.
3. **Conversion en 3D** (payante, prix annoncé à Kevin avant) : Runway `generate_3d_model`
   (moteur Tripo, comme Kamé), `faceLimit` = budget de la classe ci-dessous.
4. **Squelette et animations** : Mixamo (compte Adobe personnel de Kevin), squelette `mixamorig`
   commun ; au minimum repos ; marche pour les personnages qui se déplacent ; « parler » pour les
   dialogues.
5. **GLB du jeu** : `assets/personnages/<id>/<id>.glb` (identifiant = `data/recit/personnages.json`),
   déclaré dans `data/personnages/modeles.json` ; ligne dans `docs/droits/registre.md`.
6. **Contrôles** : `tools/check_characters.py` (CI, job Contrôles) vérifie triangles, textures,
   os, squelette Mixamo et animations nommées ; `tests/integration/test_character_model.gd`
   charge chaque modèle, vérifie sa taille et joue ses animations.

## Budgets [D] (`data/personnages/budget.json`)

| Classe | Exemples | Triangles | Texture |
|---|---|---|---|
| héros | Kamé, Alma | 60 000 | 2 048 px |
| principal | Nalé, Fatou, Ndoumbé, Essomba | 30 000 | 2 048 px |
| soldat | garde d'Essomba, porte-brandon, capitaine | 15 000 | 1 024 px |
| figurant | foule de la fête | 8 000 | 1 024 px |

Total des personnages visibles en même temps : 200 000 triangles au plus (4 alliés et 4 ennemis
en combat), dans le budget de scène de l'A53 au niveau moyen (400 000 avec le décor). Les niveaux
de détail sont fabriqués par Godot à l'import et choisis par `lod_threshold` du niveau de
graphismes.

## Code

`CharacterModel` (`game/characters/character_model.gd`) : charge le GLB d'un personnage d'après
`modeles.json`, le pose sur la couche des personnages (lumière de personnage), joue en boucle
l'usage demandé (`idle`, `walk`, `talk`…) avec un fondu de 0,2 s. Sans modèle, `create` rend null
et l'appelant garde son volume neutre. Kamé garde son animateur de déplacement (`KameModel`).
