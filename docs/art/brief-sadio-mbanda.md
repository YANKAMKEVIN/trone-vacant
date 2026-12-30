# Sadio — un enfant propre au chapitre des Lacs

## Problème constaté

Référence : source `25d07221`, [revue du chapitre 6](../qa/captures/campagne-2026-12-24/reprise18-continuite-142-c6/REVUE.md). Le modèle `sadio` du registre `data/personnages/modeles.json` utilise actuellement `assets/personnages/mariam/mariam.glb`, taille 1,34 m, texture `variantes/sadio.jpg`. La coiffure, le visage et la silhouette restent ceux de Mariam. Le texte de `ch6_03_soins` décrit explicitement « un garçon d'une dizaine d'années ». Il faut corriger la ressource, sans réécrire le personnage pour justifier le remplacement actuel.

Cette demande prépare une ressource ; elle ne remplace aucun modèle dans le jeu et n'autorise aucune fusion.

## Direction visuelle

Créer un garçon d'environ dix ans, reconnaissable en silhouette dans le village et dans la brume. Conserver comme référence de gabarit la hauteur actuelle de 1,34 m, puis vérifier les proportions dans Godot avec Sika et Bintou. Crâne, mâchoire, épaules, cage thoracique, mains et membres doivent exprimer l'enfance ; éviter de réduire uniformément un adulte. Le visage doit lire inquiétude, attention puis soulagement sans sourire permanent.

Conserver la palette et les éléments identifiants de sa tenue actuelle ; proposer séparément toute nouvelle tenue. Les Lacs appellent un vêtement léger permettant de courir, une silhouette claire et des attaches crédibles. La sophistication d'Ekondo peut apparaître dans un fermoir ou une couture discrète, sans ajouter une armure ni inventer un équipement narratif. Coiffure distincte de Mariam, lisible à la distance du dialogue. Peau mate, détails sobres, aucun reflet métallique sur la peau ou le tissu.

## Situations à couvrir

| Passage | Intention à rendre lisible |
| --- | --- |
| `ch6_03_soins` | Traverse le village avec un pli serré contre lui ; urgence contenue, regard vers sa destination. |
| `ch6_04_coumba` | Acculé au bord du replat ; peur et appuis prudents, sans agitation comique. |
| `ch6_05_fragment` | Proximité rassurante de la vieille, main à portée réelle. |
| `ch6_09_otages` | Reste derrière Sika ; reconnaître le soldat par le regard, sans avancer dans son corps. |
| `ch6_q_cache_*` | Repos attentif, accroupissement et petite course compatibles avec le cache-cache. |

Livrer des clips séparés `repos`, `marche`, `course`, `parler`, `accroupi`, `peur_retrait`, `pli_tenu`, avec transitions ou repères d'entrée/sortie. Le pli doit être un accessoire séparé si sa présence change selon la scène. Les semelles restent au sol ; pas de translation de racine cumulée avec le déplacement du moteur. La course doit fonctionner en boucle et freiner proprement.

## Contrat d'intégration

- Nouvel identifiant et dossier de ressource ; ne pas modifier Mariam, ses textures partagées, les statistiques, les choix, les répliques ou l'identité 2D de Sadio.
- Fournir le squelette compatible avec les noms d'os déjà utilisés, notamment `Hips`, `Head`, bras et doigts. Si une adaptation est nécessaire, la décrire explicitement avec le retargeting fourni.
- Respecter les unités, axes, hauteur, appuis et orientation après import Godot ; le registre actuel applique un `yaw_offset_deg` de 180°. Vérifier le résultat avant de changer ce paramètre.
- Fournir des textures distinctes avec droits et provenance documentés. Ne pas écraser `variantes/sadio.jpg` pendant la proposition.
- Mesurer et déclarer triangles, matériaux, résolution des textures et taille des fichiers. Le modèle Mariam actuel compte environ 15 543 triangles ; c'est un témoin de coût, pas une obligation de conserver sa géométrie.

## Livraison et acceptation

Livrer le `.blend`, le `.glb`, les textures, le manifeste de droits et d'export, ainsi qu'une scène de comparaison Godot. Montrer repos, marche, course, pli tenu, accroupissement et échange de regard, avec Sika et Bintou à leur taille réelle. Ajouter vues de face/profil/dos, pieds et mains en contact.

La validation se fait dans le vrai lieu avec le vrai panneau aux formats 1170 × 540 et 960 × 540 : visage lisible, absence de clipping, mains proportionnées et pli réellement tenu. Captures natives minimisées dès la création, audio Dummy, profil QA isolé ; aucune modification du volume système. Une belle image Blender seule ne valide pas la ressource. Conserver les échecs visibles dans le bilan et identifier le commit source du parcours.
