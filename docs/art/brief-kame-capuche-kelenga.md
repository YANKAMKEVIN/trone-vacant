# Kamé — capuche de voyage pour la reconnaissance par Koffi

## Défaut constaté, pas nouvelle intrigue

Film QA du C5, source `c3a837ac`, parcours `chapitre5_kelenga` : Koffi dit « Baisse ta capuche, voyageur. … Non. Remets-la. », puis reconnaît les yeux de sa mère. Le modèle adulte actuel a la tête découverte. Conserver cette réplique et l’identité de Kamé ; ne pas remplacer le geste par une révélation de nom. Le correctif de jeu retenu d’Assiatou / Koffi ne résout pas cette ressource manquante.

## Ressource attendue

Une capuche originale accordée à la tenue adulte de Kamé : tissu indigo désaturé, envers plus sombre, petite lisière dorée mate. Réutiliser la palette et les proportions de son manteau actuel. Silhouette sobre de voyageur, sans couronne ni emblème révélant son rang. Ne pas changer le visage, les cheveux, le corps ou le squelette existants.

Fournir un accessoire séparé et réversible, avec quatre états cohérents : relevée, début du retrait, abaissée sur les épaules, relevée de nouveau. La capuche relevée doit réellement abriter le front et les tempes sans couvrir les yeux / le nez. La version abaissée repose sur le haut du dos ; elle ne devient pas un col rigide ni une écharpe géante. Garder la lance et les bras libres. Éviter les cheveux traversants aux tempes et à la nuque ; prévoir une stratégie explicite de visibilité des mèches concernées plutôt qu’une retouche du visage.

Livrer le GLB à l’échelle réelle et un manifeste des nœuds, matériaux, points de prise, os et éventuelles formes de déformation. Ne pas cuire le geste dans une caméra ou un personnage de remplacement. Budget initial proposé : ≤3 000 triangles, une texture atlas ≤1024², matériaux mats compatibles Godot Mobile. Ce budget est un objectif à vérifier, pas une mesure de la ressource actuelle.

## Geste et mise en scène attendus

Koffi inspecte le visage à voix basse ; Kamé écarte / abaisse brièvement la capuche avec une main, sans posture de victoire. Lorsqu’il ordonne de la remettre, la main accompagne son retour, puis redescend. Préparation, contact main–lisière, transition et immobilité finale doivent être lisibles au-dessus du vrai panneau. Aucun flottement du vêtement ou saut entre états ; aucun masque posé devant les yeux. Préférer un geste simple et physiquement crédible à un drapé spectaculaire.

Tester au minimum au repos, en rotation de tête ±35°, en marche, en course et avec la lance. Capturer aussi retrait / remise de profil et de trois quarts, avec les vrais cheveux et le vrai modèle. Documenter les limites sans corriger par un cadrage qui cache tous les contacts.

## Critère d’acceptation dans le jeu

La première réplique de Koffi correspond à ce que l’on voit, même texte masqué. Kamé reste reconnaissable après le retrait ; sa tenue de voyage reste cohérente au retour au contrôle. Fournir une preuve après réimport Godot, en 1170×540 et 960×540, avec le panneau réel. Passage rapide, reprise et mouvements réduits doivent restaurer un état final clair. Les règles de dévoilement du visage avant cette rencontre et dans les autres chapitres doivent être décidées séparément avant une activation générale.
