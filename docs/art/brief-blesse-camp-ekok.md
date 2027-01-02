# Ressource demandée — blessé du camp d’Ekok

## Intention

La prise `ekok_soin_blesse` rend maintenant le soin d’une main compréhensible, mais le corps générique ne porte pas de blessure lisible. Le texte canonique évoque des coupures de lance et une jambe brûlée. Produire **un blessé adulte distinct**, sobre et digne, sans changer l’identité, le récit ou la quête optionnelle. Cette ressource reste à créer et à valider ; ce document n’annonce aucune livraison artistique.

## Base et séparation

- Personnage régional actuel : identifiant `camp_blesse`, rôle `jeune_rebelle`, profil `jeune_ekok`, taille **1,76 m**. Base actuelle : `assets/personnages/modou/modou.glb`, texture `assets/personnages/variantes/jeune_ekok.jpg`.
- Créer une variante séparée, par exemple `assets/personnages/variantes/jeune_blesse_ekok.glb`. **Ne pas remplacer Modou**, personnage important du chapitre suivant, ni écraser son corps, ses textures ou ses animations.
- Garder le squelette compatible, les noms Mixamo existants et les proportions de bras / mains ; aucun os supplémentaire requis. Conserver un adulte, sans miniature ni changement de sexe. Éviter la simple copie reconnaissable du visage de Modou.
- Réemployer la tenue verte du camp avec usure localisée. Les peaux gardent un modelé doux et une rugosité naturelle, sans plaques brillantes ni grandes zones délavées.

## Blessures lisibles et retenues

1. Une petite coupure en cours de fermeture au milieu de la **paume gauche offerte** : environ 3 cm, sombre et superficielle, sans écoulement. Elle doit se lire quand les doigts de Sika approchent et rester visible sans la lueur de la Source.
2. Une brûlure ancienne ou soignée sur une jambe, partiellement protégée par un linge simple. Le récit ne précise pas laquelle : documenter ce choix artistique dans le manifeste. Ne pas ajouter de mutilation, de blessure spectaculaire ou de saignement.
3. La main droite peut reposer naturellement ; aucune nouvelle arme ni accessoire encombrant dans la zone des contacts.

La cicatrice suit la vraie peau skinnée ; aucun autocollant flottant, aucune plaque qui traverse les doigts. Les doigts et le pouce doivent rester séparés pendant l’ouverture de la main. Le pansement ne doit pas faire disparaître le volume de la jambe ni traverser les genoux dans la marche.

## Prise réelle à préserver

Sika arrive depuis sa position jouable, contourne le blessé et s’arrête à sa droite. Il offre sa main gauche ; elle baisse le regard, pose légèrement les doigts droits, la Source répond, puis elle se retire. Le blessé baisse la main, tourne et s’éloigne avant la rumeur nocturne. La scène est ensuite composée avec le vrai panneau de dialogue. Voir `docs/tech/soin-blesse-ekok.md` et la revue QA associée pour les positions, les captures et leurs commits.

Les coordonnées de contact actuelles sont calibrées pour le corps existant. Après tout changement de peau ou de proportions, **recalibrer les contacts à partir des triangles réimportés dans Godot**, puis vérifier les approches et retraits, pas seulement la pose centrale. Cible : appui visuellement joint, pas de traversée d’arêtes au-delà de la tolérance documentée et aucune extension artificielle du bras. Les anciennes reprises doivent garder le patient dégagé du visage de Sika.

## Livrables attendus

- Variante GLB et textures séparées, chemins et licence / provenance dans un manifeste. Pas d’animation ou de texture extraite d’un jeu commercial.
- Captures réimportées dans Godot : repos, main offerte de face / profil / dessus, doigts au contact sans lueur, retrait et pas de départ, aux deux formats 1170×540 / 960×540.
- Film muet montrant le cycle complet et la reprise de dialogue, avec personnages et UI du jeu. Un rendu Blender seul ne valide pas cette ressource.
- Mesures des surfaces / intersections sur les instants critiques, coût mémoire et taille. Préférer des textures réemployées ; toute hausse sensible du budget doit être explicitée.

Intégration sur une branche dédiée ou la branche autorisée, commits clairs, sans fusion automatique. Les choix narratifs majeurs restent à proposer séparément.
