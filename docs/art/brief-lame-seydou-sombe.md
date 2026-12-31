# Sombe — lame de Seydou et chiffon, contrat de ressource

## Ce que le jeu établit

Dans `ch7_03_abena`, Abena déroule un chiffon : une lame courte, inachevée, que Seydou forgeait enfant. Dans `ch7_07_forge`, elle la finit avec le minerai des crêtes et la confie à Kamé. `data/partie/objets.json` en fait un objet d'histoire. Ne pas inventer une nouvelle arme équipée, un pouvoir, une récompense, une inscription familiale ou une autre origine. La référence du chapitre est une forge africaine et futuriste d'Ekondo, travaillée par des humains ; cet objet doit porter une histoire intime.

La revue du C7 sur `e0e0df08` observe ces actions seulement décrites. Le raccord des acteurs est corrigé séparément ; aucune ressource 3D dédiée à cette lame n'a été identifiée dans les fichiers du jeu à cette date.

## Résultat attendu

Une petite lame crédible à hauteur de mains, reconnue immédiatement lors de ses deux apparitions. Le premier état paraît prometteur mais incomplet ; le second garde exactement sa silhouette et ses défauts de forge, avec un travail d'Abena clairement visible. Elle ne doit pas devenir un sabre monumental ou un objet lumineux couvrant les doigts.

Les dimensions suivantes sont une **proposition artistique à calibrer dans le jeu**, pas des mesures canoniques : 38 cm de long au total, partie métallique utile d'environ 27 cm, largeur maximale 4,5 cm ; soie / prise de 11 cm. Profil légèrement asymétrique et pointe sobre. Ne pas représenter de fil coupant à l'échelle d'un pixel : quelques petits biseaux réels portent les reflets. Éviter la silhouette d'un couteau industriel moderne.

- **Ébauche :** acier sombre, oxydes, arêtes de travail irrégulières et soie nue. L'état explique pourquoi elle ne peut pas être simplement utilisée telle quelle. Aucun effet de foudre permanent.
- **Achevée :** même volume, biseaux révélés, prise simple et solide, finition qui conserve les traces du geste. Métal lisible sous la lumière orange de Sombe, sans devenir un miroir blanc. Une très petite veine froide du minerai peut être proposée en variante éteinte ; elle doit être approuvée séparément avant intégration narrative.
- **Chiffon :** tissu de travail gris cendre / indigo désaturé, usure aux bords, quelques plis de poids. Assez grand pour contenir entièrement l'ébauche ; proposition 65 × 45 cm à plat. Éviter les motifs de rang royal, la soie brillante et les symboles culturels pris sans contexte.

## Scènes et manipulation

1. Abena possède le paquet dès le début de l'échange ; il n'apparaît pas au moment de la réplique.
2. Elle abaisse légèrement ses yeux vers l'objet, maintient la lame sur le tissu avec une main et déplie l'autre bord avec l'autre main. Deux appuis stables : ne pas faire flotter la lame entre des doigts ouverts.
3. Un plan montre la silhouette, le travail inachevé et le regard de Kamé ; le panneau réel ne cache pas les mains. Le moment de révélation précède le nom de Seydou.
4. Elle replie / pose l'objet de façon crédible après l'échange. Aucun gain d'inventaire à cette première présentation.
5. Au retour avec le minerai, la lame est posée sur une vraie enclume, maintenue à distance du marteau. Plusieurs frappes courtes et espacées, contact avec le métal, recul du poignet et temps de contrôle. Ne pas frapper une main ou laisser le marteau traverser l'enclume.
6. Abena retire l'outil, prend le métal par une zone qui peut être tenue, laisse le temps de refroidir si la lame est montrée chaude, puis présente la pièce achevée. La réception de Kamé précède le lâcher d'Abena. Un seul objet visible ; le gain canonique reste à sa place dans le récit.

La ressource doit permettre ces gestes ; leur mise en scène, les trajets, contacts et caméras restent à calibrer dans Godot. Ne pas livrer une animation avec des personnages étrangers dont on ne peut pas réutiliser les appuis.

## Contrat Blender → Godot

- Livrer la source `.blend` et des `.glb` séparés pour ébauche / achevée, avec **le même repère, les mêmes dimensions et la même orientation**. Échelle en mètres, transformations appliquées ; à l'import Godot, +Y est le haut et la pointe est orientée selon l'axe documenté. Ne pas compenser deux fois le changement d'axes de l'exporteur.
- Racine `LameSeydou`, maillages nommés `Metal`, `Prise` si une prise est créée, sans caméra / éclairage / environnement exportés. Nommer les repères de manipulation `PriseMain` et `AppuiEnclume` pour ne pas confondre un mesh et un marqueur. Documenter positions et orientations locales exactes.
- Le paquet est une ressource distincte, `ChiffonSeydou`, avec repères `Prise` et `PriseReception` compatibles avec les attaches de tissu déjà utilisées dans le jeu. Une pose fermée, une pose ouverte stable et, si nécessaire, une petite armature de dépliage ; ne pas dépendre d'une simulation Blender absente dans Godot.
- Proposition de budget pour ce petit accessoire : lame ≤2 000 triangles au plus près, variante légère ≤700 ; chiffon ≤1 500, variante légère ≤500 ; au plus deux matériaux par lame, un pour le tissu. Ce sont des cibles de travail à confronter au budget du projet, pas une autorisation d'alourdir les scènes.
- Textures originales, 1 024² au maximum par petit ensemble sauf justification visible ; base color sans lumière peinte, normal tangent correctement orientée, occlusion / roughness / metallic documentés. Pas de dépendance externe manquante. Les deux états partagent leurs textures quand possible.
- Aucun script de jeu, aucune scène canonique, aucune statistique modifiée. Branche artistique distincte, sans fusion ; integration coordonnée ensuite pour préserver la branche de mise en scène.

## Ce qui permet d'accepter la livraison

Manifeste : dimensions réimportées, axes, nombre de triangles par niveau, matériaux, textures, provenance / droits et noms des marqueurs. Images de la même lame dans les deux états à échelle identique, puis vidéo de dépliage et de prise **après réimport dans Godot**. Vérifier les normales, le côté visible du tissu, les intersections, l'absence de changement d'échelle et la stabilité des marqueurs.

Une belle image Blender seule ne suffit pas. Le jugement final se fera avec Abena, Kamé, leurs vraies mains et le panneau de dialogue, sous l'éclairage de Sombe, en 1170 × 540 et 960 × 540. Les captures QA doivent rester isolées, minimisées et sans son. La pièce doit se lire sans effet lumineux et sans texte ; si un geste impose de traverser le tissu ou de tricher sur la longueur des bras, simplifier le geste avant d'ajouter du spectacle.
