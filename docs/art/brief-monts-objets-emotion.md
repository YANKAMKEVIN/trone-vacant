# Monts — ressources artistiques pour les scènes émotionnelles

Constats reproduits sur le parcours continu `1548593a`, 30 décembre 2026. Ce brief n’ordonne aucune fusion. Garder les modèles et les règles existants ; livrer chaque ressource dans un lot distinct et signaler ses limites. Une géométrie ajoutée ne suffit pas à valider la scène.

## Priorité 1 : l’inscription enfantine de Ndoumbé

**Problème visible.** C1, vers 750 s du film `sediment://file_00000000d25491f4b35a7e6084506478` : la caméra d’insert vise une face presque vide. La révélation est entièrement portée par le panneau. Le prototype typographique de Codex est rejeté : lettres modernes régulières, superposition avec les losanges et la veine turquoise. Ne pas l’intégrer tel quel.

**Source réelle.** `data/lieux/monts_region.json`, bâtisse `inscription`, type `stele_monts`, position `[5.51, 0, -70.82]`, rotation Y 328°, taille `[1.5, 1.5, 1]`. Le terrain est à 44 m dans cette zone : les hauteurs artistiques sont à mesurer au-dessus du terrain, sans ajouter deux fois ces 44 m. Source de la pièce : `tools/blender/monts.py::stele`, export `tools/blender/jeu_monts.py` ; variantes dans `assets/decor/monts/stele_monts*.glb`. Ne pas modifier toutes les stèles du jeu pour cette seule inscription.

**Texte canonique intégral** : « Ndoumbé, douze ans. J’ai tenu le poteau jusqu’au soir. » La scène `data/recit/scenes/ch1_05_secret.json` conserve ensuite « Père… », le secret, l’objectif et le voyage. Ne pas ajouter de date, de prophétie ni changer le sens de cette phrase.

**Traitement demandé.** Une petite gravure personnelle d’enfant, irrégulière mais lisible : profondeur réelle ou normal / albédo cohérents, arêtes usées, poussière dans quelques entailles. Pierre identique au décor. Marque distincte des motifs technologiques ; aucune émission, aucun aspect de panneau imprimé. Garder une face dégagée et un accès naturel à hauteur d’enfant. Si une plaque ou un éclat de pierre est ajouté, son assemblage doit appartenir visuellement à la stèle, sans objet flottant. Conserver la silhouette, l’emprise et les collisions de la stèle existante.

**Caméra et jeu.** Kamé approche depuis environ `[4.2, -68.2]` ; sa tête ne doit pas masquer la lecture. Proposer un axe rapproché devant la gravure, puis un raccord au visage sur « Père… ». Fournir position de la cible, position de la caméra et FOV en repère Godot, hauteurs relatives au terrain. Éviter les coupes d’axe arbitraires. La gravure doit rester lisible au-dessus du vrai panneau de dialogue, en 1920×1080 et 2340×1080 ; vérifier également le rendu réduit 1170×540. Ne pas juger avec un cadre Blender qui retire l’UI.

**Livraison.** Variante de modèle dédiée, textures et sources Blender ; manifeste des dimensions, orientation, origine et budgets. Si c’est un accessoire indépendant, fournir son ancrage exact sur la stèle et une preuve qu’aucune partie ne flotte ou ne la traverse. Objectif indicatif : ≤ 2 000 triangles supplémentaires, texture ≤ 1024, une matière supplémentaire ; dépasser uniquement avec une justification visuelle et un profilage. Conserver la licence de la police / source éventuelle et des textures. Pas de ressource récupérée sans droits vérifiés.

**Preuves attendues.** Gros plan avant / après dans Godot, plan avec Kamé et panneau réel, vidéo de l’approche et du raccord. Contrôler que la marque ne scintille pas en mouvement, ne traverse pas les motifs et reste lisible de jour. Livrer également le résultat aux niveaux normal et haut. Le texte en UI reste accessible même si la gravure est petite ; ne pas supprimer son équivalent narratif.

## Priorité 2 : le bol et la couverture de Sékou

**Problème visible.** `ch1_02_foyer` commence par « Il tend un bol fumant, puis pose une couverture sur les épaules de l’enfant. » Aucun accessoire dédié trouvé dans le catalogue et aucune action correspondante dans cette scène. La lumière a reçu une première passe ; ce geste n’est pas terminé.

**Cadre.** `refuge_maitres`, Sékou à `[-1.4, -1.2]`, Kamé enfant arrivant à `[1.8, 2.2]` ; foyer central. Modèles réels `assets/personnages/sekou/sekou.glb` et Kamé enfant sélectionné par le catalogue. Utiliser leurs tailles réelles. Ne pas déplacer le foyer, les collisions ou le point de sauvegarde pour masquer un problème de prise.

**Bol.** Diamètre indicatif 18–22 cm, profondeur 7–9 cm, bois ou céramique sombre usée, bord assez épais pour une vraie prise. Intérieur et revers modélisés, nourriture sobre ; origine documentée. Ne pas produire une sphère pleine ni une coupelle brillante métallique. Fournir l’orientation et le point de prise, un bol posé et un bol tenu. La vapeur sera discrète et locale ; aucun brouillard sur le visage.

**Couverture.** Tissu épais tissé, indigo / terre, cohérent avec l’École. Deux états exportables au minimum : pliée sur l’avant-bras et drapée sur les épaules de Kamé enfant. Dérivé de rig ou poses correctives si nécessaire ; pas de simulation dynamique coûteuse obligatoire en jeu. Garder le cou, la clé et le visage visibles. Vérifier épaules / bras / dos pendant la pose, puis assis ou debout selon le choix de mise en scène retenu. Ne pas masquer les mains avec une masse de tissu pour éviter de les animer.

**Animation.** Priorité au poids et au contact : Sékou rapproche le bol, attend la prise de Kamé, libère sa main ; ensuite seulement il pose la couverture. Si les deux gestes ne peuvent pas être crédibles, proposer une version plus simple et un découpage qui reste honnête. Pas de transmission instantanée par téléportation. Les doigts doivent soutenir le bol et ne pas le traverser. Préserver la durée de lecture et les conséquences de la scène ; tout changement de dialogue majeur reste une proposition séparée.

**Livraison et preuve.** Sources, GLB, textures, rig / prises ; manifeste des os / orientations / échelles, positions des contacts, comparaison sans texte et avec le vrai panneau. Validation dans Godot sur Kamé enfant, passage rapide, mouvements réduits et reconstruction d’un tableau. Livrer séparément du secret de la stèle. Aucun résultat n’est accepté sur le seul rendu Blender.

## Limites à conserver dans le bilan

Ni les accessoires ni un nouvel éclairage ne corrigent seuls les expressions de Sékou / Ngando, les arbres des Monts ou l’émotion ressentie. Les preuves attendues complètent les tests fonctionnels ; elles ne donnent pas automatiquement une note de 18/20. Les profils QA doivent rester isolés, muets et les captures minimisées dès création.
