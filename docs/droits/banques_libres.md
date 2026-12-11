# Banques d'objets 3D libres

Pour garder les crédits Higgsfield aux pièces uniques (règle 13), le décor courant peut venir de
banques libres. Étude du 11 décembre 2026 : licences, accord avec la DA (« 3D stylisée aux
textures peintes, jamais photoréaliste, jamais cartoon enfantin »), poids mobile.

Un objet de banque suit la même règle qu'un autre : une ligne dans `registre.md` avant d'entrer
dans `assets/`. Le dépôt est public : seule une licence qui permet la redistribution (CC0) passe.

## 1. Les banques

| Banque | Licence | Accord avec la DA | Poids | Verdict |
|---|---|---|---|---|
| **Quaternius**, *Stylized Nature MegaKit* (édition gratuite « Standard », 68 modèles) | CC0 1.0 (fichier `License_Standard.txt` de l'archive) | Bon pour la végétation morte, les herbes, les rochers et les buissons : formes stylisées, textures peintes ; trop vif tel quel (verts acides, érables rouges) → teinter ou recolorer | Léger : 50 à 10 000 triangles | **Retenue.** Lots 1 (arbres morts), 2 (herbe sèche, buisson, fougère, plante large), 3 (champignon) et 4 (buisson fleuri, fleurs, herbe verte : la Source et Kossa) intégrés ; rochers essayés et écartés (lot 3) |
| Quaternius, *Ultimate Stylized Nature* (60 modèles, textures raccordables) | CC0 | Proche du MegaKit, plus ancien | Léger | Réserve, si le MegaKit manque d'un objet |
| Quaternius, *MegaKit* « Pro » (116 modèles, dont rochers du désert) | CC0, payant (quelques dollars, itch.io) | Même main que le Standard | Léger | À proposer à Kevin si on veut les rochers ocre de la savane |
| **Poly Haven** (522 modèles) | CC0 | **Photoréaliste** (scans) : hors DA telle quelle. Seule piste : la forme des rochers et des arbres du désert de Namaqualand (Afrique du Sud : *quiver tree*, blocs de granite), repeinte avec nos textures | Très lourd : 100 000 à 2 millions de triangles, à réduire de 95 % | Non pour le lot 1 ; essai possible sur un rocher |
| **Kenney** | CC0 | Couleurs plates, jouet : **cartoon enfantin**, hors DA | Très léger | Non |
| **ambientCG** (textures PBR) | CC0 | Photoréaliste : hors DA pour la couleur ; normales et rugosité utilisables sous nos couleurs peintes | 1 à 2 k | Non pour l'instant |
| **Sketchfab**, filtre CC0 | CC0 objet par objet | Surtout des scans de musée ou de plantes (roseaux, palétuviers japonais) ; rien d'africain stylisé (baobab, acacia, termitière, pirogue : aucun résultat CC0) | 160 000 à 1,4 million de triangles | Non |

Les objets typiques du royaume (acacia, baobab, termitière, pirogue, cases, greniers, mobilier,
armes) n'existent dans aucune banque libre dans notre DA : ils restent des **pièces uniques**
(Higgsfield ou Kling, puis `objets_*.sh`), ou des volumes du code (`KitBuildings`).

## 2. Sélection par région

Tiré des lieux tels qu'ils sont (objets repris du prologue et du chapitre 1, teintés, en attendant
leur lot peint). ✓ = disponible dans le MegaKit Standard.

| Région (chapitres) | Besoin dans les lieux | Banque libre | Reste en pièce unique |
|---|---|---|---|
| Collines de fer (7) | arbres calcinés sur les pentes | ✓ arbres morts — **intégré (lot 1)** | — |
| Forêt des Racines (8) | futs brûlés de la lisière ; sous-bois | ✓ arbres morts — **intégré (lot 1)** ; ✓ fougère et plante large — **intégrés (lot 2)** ; champignon — **intégré (lot 3)** | fromagers, arbre-mère |
| Hautes Savanes (5) | acacias, herbe sèche, buissons, rochers | ✓ herbe sèche (variante « paille ») et buisson — **intégrés (lot 2)** ; rochers du kit essayés, écartés (lot 3) | **acacia** (l'arbre « tordu » du kit, essayé, se lit comme un feuillu d'Europe), termitière |
| Hautes Terres (10) | pins de crête, rochers, herbe rase | ✓ herbe sèche — **intégrée (lot 2)**, buisson dans la vallée ; rochers du kit écartés (lot 3) ; pins du kit possibles, à comparer au pin tordu peint | — |
| Grand Fleuve, Lacs de brume (9, 6) | roseaux, papyrus, palétuviers | ✓ galets ; pas de roseaux stylisés libres | roseaux et papyrus, palétuviers |
| Monts Voilés, Source (1 à 3) | déjà peints | — | — |
| Capitale, palais, intérieurs | mobilier, armes, objets du quotidien | rien dans la DA (mobilier européen photoréaliste) | tout |

## 3. Chaîne

`tools/assets/nature_quaternius.py <dossier glTF du MegaKit>` → `assets/decor/nature/` : chaque
modèle reste un glTF dont les textures sont **partagées** dans `textures/` (trois arbres morts,
une écorce), ramenées à 1024 px (normales 512 px), compressées pour la carte graphique. Variantes
de couleur calculées par l'outil (« paille », « olive ») [D]. Archive d'origine : fichiers du
projet, `trone-vacant/banques/quaternius_stylized_nature_megakit_standard_gltf.zip`. Contrôle :
`tests/unit/test_nature_props.gd` (pose, hauteur, 8 000 triangles au plus, textures partagées).

**Rochers (lot 3, essai écarté).** La roche moussue du kit et sa variante ocre du désert ont été
essayées à la place des rochers du code (`KitBuildings`, semés par la bordure) dans 32 lieux : trop
vives et trop facettées à côté du sol peint, elles se lisaient comme du plastique. Les rochers du
code prennent les matières peintes du lieu et restent ; les galets, trop petits, ne se voyaient pas.
