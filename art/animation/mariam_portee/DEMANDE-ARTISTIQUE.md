# Mariam portée par Bakary — ressource requise, prototype rejeté

Le texte canonique du couronnement annonce Mariam sur les épaules de Bakary, rappel de la fête sept ans auparavant. Ne pas modifier le texte, l’âge, les identités, les conditions narratives ou la taille des personnages pour résoudre le problème.

## Sources et périmètre pour Claude / Blender

- Mariam : `assets/personnages/mariam/mariam.glb`, profil EXISTANT `mariam_grande` (taille Godot **1,40 m**, yaw_offset 180°), tenue bleue et motifs conservés.
- Bakary : `assets/personnages/bakary/bakary.glb`, profil existant **1,85 m**, yaw_offset 180°. Aucun changement de son identité ou de son visage demandé.
- Le portage n’existe que dans la scène `ch14_palais_06_couronnement`, capitale régionale, et seulement si `ch14.bakary=rallie`. Ne pas toucher aux autres apparitions, notamment Mariam enfant et l’évasion.
- Branche de travail séparée, sans fusion ; ne pas écraser la branche Codex. Livrer un modèle / clip dédié et un manifeste, pas une modification globale des deux GLB.

## Défaut constaté, à reproduire

Les trois images jointes sont des REJETS, pas une cible. V9 masque Bakary ; V11 a les genoux croisés ; V12 sépare les genoux mais étire la jupe dans le visage et le cou de Bakary. Le contact osseux et les paumes peuvent passer les tests sans résoudre le tissu. Le patch conservé reproduit l’essai, il n’est pas appliqué au jeu.

## Résultat artistique attendu

1. Mariam assise à califourchon sur les épaules : bassin soutenu, cuisses de part et d’autre du cou, genoux séparés, tibias descendant devant le haut du torse. Aucun pied sur la tête, aucun membre traversant le visage.
2. Bakary debout avec appuis stables ; mains autour / sous les mollets, coudes dégagés de ses yeux. Son visage, sa bouche et sa direction de regard doivent rester visibles pendant sa réplique.
3. Corriger le poids / volume de la jupe en position assise : elle couvre Mariam naturellement sans former une plaque entre ses genoux, traverser le cou, étirer les motifs ou se rabattre devant les yeux de Bakary. Adapter le maillage dédié ou ses poids si nécessaire ; une rotation d’os seule a déjà échoué.
4. Mains de Mariam posées sur ses cuisses ou en équilibre léger, doigts détendus. Respiration subtile des deux personnages, aucune grande oscillation qui décolle l’assise.
5. Gaze partagé vers Kamé ; bref regard tendre de Mariam vers Bakary possible, sans torsion extrême du cou. La relation doit être lisible sans texte.

## Repères techniques et livraison

- Export GLB en mètres, transformations appliquées, squelette et noms d’os conservés, UV / textures / matériaux empaquetés ou explicitement référencés. Ne pas exporter une mise à l’échelle qui modifie les autres scènes.
- Dans le banc rejeté, le bassin visait le milieu des os `LeftArm` / `RightArm` de Bakary + environ **0,34 m en hauteur et 0,11 m vers l’arrière**. Ce sont des repères de départ à CALIBRER SUR LES SURFACES, pas une validation anatomique. Les tailles Godot doivent être respectées lors de la comparaison Blender.
- Proposer un profil dédié `mariam_portee` / un clip `portee_epaules` et si nécessaire `bakary_portage`, avec une boucle neutre d’au moins 4 s. Garder la première et dernière pose raccordables. Le jeu peut poser l’assise sur les épaules réelles ; la tenue doit fonctionner dans cette pose.
- Livrer `art/animation/mariam_portee/manifest.json` : sources, versions Blender, transformations, unités, armature, noms / durées des clips, textures, droits, limites connues et instructions d’import Godot.
- Fournir vues de face, trois-quarts, profil et dos, puis film muet de 8 s après réimport Godot. Inclure un cadre 1170×540 avec panneau de dialogue sur les 120 derniers pixels : DEUX visages et les mains de soutien visibles au-dessus.
- Vérifier les contacts sur au moins 20 images consécutives, pas une seule pose ; pas d’intersection jupe / tête / cou / bras, pas de pied flottant du porteur. Conserver une vue sans texte.

## État

34 tests / 675 assertions de la suite ciblée passaient sur V12, mais **rejet visuel**. Code, données et tests expérimentaux retirés de la version jouable ; patch archivé uniquement pour reproduction. La scène canonique livrée reste incomplète sur ce point tant que cette ressource n’a pas passé une revue native. Aucune note 18/20.
