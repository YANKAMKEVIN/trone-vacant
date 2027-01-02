# Enfant d’Ekok — ressource à préciser sans changer le récit

Le texte canonique `ch8_03_soir` dit « Mon fils brûle depuis trois jours. » Le corps régional existant est `enfant_bleu`, variante de Mariam en robe et coiffure à deux chignons. Cette incohérence est visible dans les captures du soin. Ne pas modifier le texte ni le rôle pour l’adapter à l’asset ; ne pas remplacer le corps sans recalibrer les contacts.

## Demande artistique

Créer un enfant identifiable comme le fils de cette mère, dans l’identité d’Ekok : vêtement bleu simple, matières tissées, silhouette distincte des enfants qui jouent derrière lui, sans équipement de combat. Son âge exact n’est pas fixé ici ; conserver la stature actuelle de **1,10 m** pour commencer et soumettre le dessin avant toute évolution de proportions. Fatigue et fièvre doivent se lire dans les épaules, les paupières et l’immobilité, sans grimace permanente ni blessure ajoutée.

Source actuelle : `assets/personnages/mariam/mariam.glb`, texture `assets/personnages/variantes/enfant_bleu.jpg`, profil `data/personnages/modeles.json`. Le nom de rôle `enfant_ekok`, les positions, les textes et les conséquences doivent rester inchangés. Fournir un nouveau fichier dédié ; ne pas écraser Mariam ou les variantes utilisées ailleurs.

## Contrat technique et validation

Conserver échelle en mètres, sol aux pieds, axe et orientation Godot, squelette Mixamo et noms d’os. Livraison GLB avec skin propre, idle / marche / parole compatibles, paumes et doigts pondérés, tête sans déformation sous les contacts. Une compatibilité de squelette ne suffit pas : la peau du front et la hauteur des cheveux changent la cible effective du soin.

Tester dans la vraie prise `ekok_soin_enfant`, sur `foret_region`, avec Sika et la mère réelles : arrivée, flexion, présentation des mains, contact gauche `[.04,.17,.15]` et droit `[-.04,.18,.17]` dans le repère de tête, retrait et réplique « … J’ai soif. ». Ces valeurs décrivent l’ancien corps et doivent être remesurées, pas imposées à la nouvelle tête. Aucune traversée du front, des cheveux ou des mains ; appuis au sol stables. Montrer les deux formats 1170×540 / 960×540 avec panneau réel, puis un film sans texte qui permet de comprendre le soin.

Fournir source Blender, GLB, textures, manifeste des changements et comparaison avant/après depuis la caméra du jeu. Documenter provenance / licence des ressources, budget du profil léger et éventuelle variante détaillée. Aucun nouvel asset présenté comme intégré ou validé dans ce brief ; aucune demande envoyée automatiquement à Claude.
