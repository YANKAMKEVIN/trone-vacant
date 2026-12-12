# Visages HD des héros vus de près (lot B3)

Étude « Le Trône vacant face à Expedition 33 », voie B, lot B3 : Kamé et Alma adultes, Essomba,
Ndoumbé, Sékou et Tidiane refaits pour les gros plans des dialogues. Planche avant/après :
`docs/tech/captures/visage_hd_b3.jpg`.

## Le problème

Les héros sortent de Meshy à environ 20 000 triangles et une texture de 2 048 px pour tout le
corps : la tête n'a que 600 à 1 400 triangles et une dizaine de pixels par centimètre. De près,
le menton et le nez sont anguleux, les yeux et la barbe flous.

## La chaîne (`tools/assets/visage/`, numpy seulement, sans Blender)

`python3 tools/assets/visage/visage_hd.py assets/personnages/<id>/<id>.glb [--repeint DOSSIER]`

1. **Découpe** (`maillage.py`) : les triangles dont les trois sommets dépendent surtout des os
   Head, HeadTop_End ou Neck quittent le corps et deviennent le nœud **`Visage`**, qui partage le
   squelette du corps. Les sommets confondus (coutures de l'atlas) sont soudés.
2. **Subdivision** : deux niveaux 1 → 4 (×16 triangles). Les milieux intérieurs suivent la
   tessellation de Phong (force 0,6 [D]) : silhouette arrondie, traits gardés. Le bord reste droit
   pour ne jamais ouvrir de fente avec le cou du corps. Poids de peau moyennés puis 4 os gardés.
3. **Carte UV à elle** : longitude autour du centre de la tête (couture derrière, triangles de
   couture dédoublés en u + 1, texture en répétition) ; au-dessus du centre l'élévation (le crâne,
   v de 0 à 0,55), en dessous la hauteur (le cou).
4. **Cuisson** (`cuisson.py`) d'une texture **2 048 × 1 024** (JPEG 90, image `visage` du GLB) :
   chaque texel reprend la couleur d'origine ; les coques intérieures (bouche, doublures) ne
   recouvrent jamais la peau (la plus éloignée du centre gagne).
5. **Repeinture** (option `--repeint`) : `--vues DOSSIER` rend la tête de face et à ±40° (albédo,
   2 048 px) ; on la fait repeindre (Kling `image_to_image`, modèle `gemini-3-pro-image`, 2K,
   20 crédits, avec l'image de référence du héros), puis l'outil la recolle : recalage par
   corrélation de phase, accord des tons, poids en cosinus³ face à la vue, test de profondeur,
   fondu vers l'origine sur trois anneaux au bord du morceau. **Sous le menton**, une couleur
   repeinte n'est gardée que si elle reste proche de l'origine (écart moyen 0,12 [D]) : la
   repeinture inventait de la peau sur les cols d'Alma et de Ndoumbé.
6. **Masque** `<id>_visage_peau.png` (1 024 × 512), tiré du masque du corps à pleine résolution
   puis réduit, déclaré `masque_visage` dans `data/personnages/peau.json`. [SkinLook] le pose sur le
   nœud `Visage` (sans masque : noir, aucune peau inventée).

Le GLB d'entrée est celui de git (avec sa coiffure en pièce à part s'il en a une) ; l'outil
refuse un GLB qui a déjà son visage. Ndoumbé et Essomba gardent leur tête d'un seul tenant : leur
couronne et leur barbe ne se lisent pas comme une coiffure.

## Budget et téléphone

`data/personnages/budget.json`, classe `visage` des héros et principaux : 24 000 triangles et
2 048 px au plus [D], comptés à part du corps par `tools/check_characters.py`. Mesuré : de 11 000
(Sékou) à 22 000 triangles (Ndoumbé, couronne comprise). Texture : 2 048 × 1 024 (environ 30 px/cm,
trois fois l'origine), dans la limite de 2 048 px du budget mobile, compressée pour le GPU
(`compress/mode=2`, mipmaps) comme les autres textures 3D. Godot fabrique les niveaux de détail à
l'import : de loin, en exploration, le visage tombe à quelques milliers de triangles.

## Tests

- `tools/assets/visage/test_visage.py` (CI, contrôles) : subdivision, bord droit, couture UV,
  répétition, coque extérieure gagnante, col préservé sous le menton.
- `tests/integration/test_face_hd.gd` : chaque héros a son `Visage` habillé de son masque, le
  masque garde sa peau, budget compté à part.
- Planche : `godot --path . -s tools/capture/planche_gros_plan.gd -- [ids] [--sans-visage] [--nom=x]`
  (gros plan de face et de trois quarts, `build/planche_gros_plan/`).

## Reste à faire

- Tenues : fait pour les six héros. `tools/assets/visage/buste_hd.py` détache le haut du corps
  (34 cm sous le sommet, bras exclus) en nœud `Buste` avec sa texture 2 048 × 1 024 et son masque
  de peau (`masque_buste`), repeint par Kling (20 crédits par héros, même recollage que le
  visage ; une sortie doublée est rognée à la main avant le recollage, Ndoumbé). Planche
  `docs/tech/captures/bustes_hd.jpg`.
- Coiffures : refaites en mèches modélisées pour Kamé adulte, Tidiane, Alma adulte et Sékou
  (`docs/tech/coiffure.md`).
