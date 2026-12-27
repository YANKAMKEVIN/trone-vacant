# Compléments artistiques des scènes de référence

Ce dossier prépare une intervention artistique ; il ne signifie pas que les scènes atteignent 18/20. Les corrections de code, cadrage, contacts et continuité se poursuivent sans attendre ces ressources. Ne pas modifier le récit, les gains, les silhouettes ou les âges établis ; le prologue se déroule à douze ans. Vérifier l’âge de chaque séquence avant de réutiliser un corps adulte.

## Priorité 1 — matière de peau cohérente

Comparer les captures `tamo-reference-*`, `essomba-lumiere-*` et le premier Soin dans `docs/qa/captures/campagne-2026-12-24/`. Les défauts à traiter sont les ruptures entre visage, cou, bras et mains, les blancs plaqués sur la peau et les reflets déjà peints qui résistent au changement de lumière. L’objectif est une peau crédible dans la vraie lumière d’Ekondo, avec des vêtements distincts et une lecture des doigts.

Sources à inspecter avant de repeindre :

- Tamo utilise **le corps de Modou**, `assets/personnages/modou/modou.glb`, avec `assets/personnages/variantes/tamo.jpg` et une taille déclarée de 1,62 m. Ne pas retoucher le modèle partagé pour corriger uniquement Tamo. Identifier d’abord le raccord UV et le masque de peau appliqué à cette variante.
- Essomba : `assets/personnages/essomba/essomba.glb`, `essomba_0.jpg`, `essomba_peau.png`, `essomba_visage.jpg`, `essomba_visage_peau.png`, `essomba_buste.jpg` et `essomba_buste_peau.png`. Le visage HD et le corps doivent donner la même impression de matière au cou.
- Akissi : `assets/personnages/akissi/akissi.glb`, `akissi_0.jpg` et `akissi_peau.png`. Vérifier notamment sa main sur le visage d’Essomba dans la salle réelle.
- Ndèye : `assets/personnages/ndeye/ndeye.glb`, `ndeye_0.jpg`, `ndeye_peau.png` ; le niveau haut possède `ndeye_haut_0.jpg`. Conserver son identité et sa taille déclarée de 1,66 m.

Contrôler d’abord si la rupture vient de la texture, du masque, de l’import ou du shader. Si elle vient du raccord moteur, documenter le diagnostic au lieu de compenser en peignant une autre lumière sur le personnage. Conserver les UV utiles aux mimiques, ou livrer explicitement leur correspondance mise à jour dans `data/personnages/mimiques.json`. Ne pas ajouter de brillance peinte pour simuler un matériau.

Livrer les sources éditables, les exports séparés, un manifeste des fichiers touchés et des aperçus **après réimport dans Godot**, sous la lumière du soin de Tamo et sous la variante `siege` de la salle du trône. Comparer face, trois quarts et mains, avec une exposition identique entre avant/après. Garder les budgets de `data/personnages/budget.json`, les droits et la provenance dans le registre du projet.

## Priorité 2 — clip de Ndèye au sol et récupération

La récupération actuelle a été simplifiée dans le moteur : dos soutenu → coude → assise soutenue → retrait de la paume et orientation vers Sika. Le contact, la chronologie et les raccords doivent être conservés. Une animation dédiée peut améliorer le poids du bassin, le passage de l’épaule, le tissu et les doigts ; elle doit être évaluée dans la scène et ne pas remplacer un problème de cadrage par une nouvelle contorsion.

Cadre de travail : `source_region`, sol à **7 m** dans cette zone. Racine de Ndèye **[-97.75, 7, 96.95]**, orientation de récit **−48°** pendant l’appui, puis pivot progressif vers **−150°** après l’assise. La paume gauche soutient le relevé vers **[-97.85, 7.06, 96.85]** jusqu’à environ 3,3 s. La blessure est sur **l’avant-bras droit**, entre `RightForeArm` et `RightHand`. Sika pose ses deux paumes vers les fractions 0,3 et 0,7 de cet avant-bras. Ne pas inverser les bras.

Livrer deux mouvements retargetés sur le squelette existant :

1. Une pose de soin sur le dos, stable et respirante : bassin et épaule soutenus, nuque relâchée, avant-bras droit accessible, aucun pied ou coude sous le sol. Les mains de Sika doivent pouvoir atteindre la zone sans étirer leurs bras. Montrer les points d’appui en vue latérale, pas seulement en vue de dessus.
2. Une récupération d’environ **4,8 s** : la main de Sika se retire d’abord, Ndèye trouve son appui puis s’assied ; elle libère ensuite sa paume avant de se tourner progressivement vers Sika. La main gauche doit porter une partie du poids avant que le buste monte. Éviter la translation glissée du bassin, le genou qui traverse le ventre et le bras droit levé derrière la tête. Terminer dans une pose pouvant rester plusieurs secondes pendant la lecture.

Racine sans déplacement ni changement d’échelle ; conserver la hiérarchie et le nom des os Mixamo. Ne pas cuire une seconde fois le `yaw_offset_deg` du modèle. Exporter le clip et le `.blend` séparément, sans remplacer toutes les animations du personnage. Fournir les temps du premier appui, du transfert de poids et du dernier retrait.

Preuves demandées : film muet à cadence documentée, aperçu dans Godot avec Sika, Tano, la caméra et le panneau réels ; vues rapprochées des paumes et des appuis aux temps critiques. Une présentation Blender seule ne valide pas l’intégration. Vérifier aussi la pose finale en mouvements réduits et à la reprise de sauvegarde. Aucun changement de récit ou de règle pour adapter le jeu au clip.


## Complément rig — main d’Essomba dans l’antichambre

Inspection du squelette réellement importé : Essomba n’a que `mixamorig_LeftHand`, `LeftHandIndex1/2/3` et leur équivalent droit. Aucun os de pouce n’est présent ; ne pas supposer que le rig comprend tous les doigts Mixamo. Le moteur peut construire un repère de paume approché à partir du poignet, de l’index et du repos en T, mais cela ne permet pas une préhension indépendante du pouce.

Pour une prise fine de la main de Ngono, livrer une extension compatible du rig existant avec chaîne de pouce et pondérations propres, sans changer l’échelle, les UV, les noms ou l’ordre relatif des os déjà utilisés. Garder les clips et vérifier après réimport la tenue du couteau/sabre, la main tendue et le poing ; aucune ressource existante remplacée en bloc. Montrer les deux paumes en contact dans la vraie antichambre, pendant plusieurs secondes de lecture, avec le visage de Ngono et le panneau. Le mouvement doit rester crédible sans texte ; ne pas masquer une prise impossible par un effet lumineux.


## Complément — main côte à côte des jumeaux

Le serment devant le trône emploie la main gauche de Kamé et la main droite de Sika, doigts vers le bas dans le même sens, paumes face à face et coudes sous les épaules. Les paumes sont jointes dans le moteur, mais les maillages et doigts restent grossiers en gros plan. Préparer une pose de doigts douce et asymétrique compatible avec les rigs actuels, sans changer l’échelle ni les longueurs de bras. Ne pas transformer la prise en poignée de main frontale. Vérifier les volumes du pouce, des phalanges et des bracelets dans `serment-jumeaux-mains.jpg`, puis la tenir pendant dix secondes avec les deux visages et le panneau réel. La lumière doit souligner le contact, jamais le cacher ; conserver les couleurs or et turquoise, avec filaments fins plutôt que particules denses. Aucun changement de récit ou de règle pour adapter le geste.
