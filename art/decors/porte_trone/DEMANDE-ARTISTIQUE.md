# Porte de la salle du trône : préparer un vrai franchissement

## Défaut et périmètre

Dans `ch14_palais_02_antichambre`, Essomba annonce la salle du trône puis les acteurs sont retirés au retour au contrôle. Le raccord visuel est amélioré au commit `88f886e9` : une destination existe désormais. Il ne montre pas encore leur entrée. Ne pas considérer la porte statique comme une animation terminée. Ne modifier ni récit, ni drapeaux, ni déclencheur OUVRIR, ni déblocage Les Deux Moitiés.

La ressource actuelle `assets/decor/prologue/porte_palais.glb` contient **un nœud Mesh_0, un mesh, une primitive, un matériau, aucune animation**. Les deux vantaux ne sont pas articulables séparément dans cette livraison. Ne pas faire pivoter le cadre entier et ne pas ouvrir sur le mur plein actuellement placé derrière.

## Identité à préserver

Conserver bois sombre, spirales sculptées, anneaux et cadre clair géométrique de la porte actuelle. Ne pas refaire le décor global. Créer une ressource dérivée dédiée à la salle du trône, sans modifier l’asset partagé par les autres lieux. Image native de référence jointe, véritable panneau de dialogue visible.

Dimensions source mesurées : boîte approximative 1,6377 m de large × 1,9024 m de haut × 0,3276 m de profondeur ; ce sont les unités du GLB actuel, pas sa taille finale. Godot normalise sa hauteur à **3,60 m**, soit environ **3,10 m de large**. Dans `data/lieux/antichambre_trone.json`, axe X transversal, Y vertical, Z profondeur ; centre au sol `[0,0,-7.75]`, rotation Y=0. L’antichambre est côté Z positif, salle du trône côté Z négatif.

## Livraison demandée

- Root stable à l’origine du seuil, échelle appliquée, Y vertical et sol Y=0 après import.
- Cadre fixe et deux vantaux indépendants ; pivots sur les véritables charnières extérieures, poignées et décors enfants des vantaux.
- Modèle fermé identique à la référence ; passage central réellement vide à l’ouverture, aucune plaque résiduelle derrière. Fournir la largeur utile et les angles ouverts. Viser au moins 1,40 m utile en taille Godot finale pour un passage individuel crédible.
- Clips `porte_ouvrir`, `porte_ouverte`, `porte_fermer`, sans mouvement de root ni de cadre. Proposer une ouverture lourde de 0,8–1,2 s, réglable ; pas de rebond comique ni de lumière ajoutée pour masquer la géométrie.
- Revers des vantaux et tableaux de l’embrasure finis pour les angles obliques. UV, matériau du bois et pierre propres ; aucune géométrie brillante flottante. Pas de nouvelle ressource externe sans origine / licence documentée.
- GLB dédié, fichier Blender ou script reproductible, manifeste : unités, dimensions, nœuds, pivots, clips et durées, matériaux, nombre de triangles et origine des ressources. Aucun outil payant ni génération distante nécessaire pour cette demande.

## Contrôle dans le jeu, après livraison

L’intégration doit créer une vraie ouverture dans le mur nord ; le prop seul ne suffit pas. Préparer les collisions fixes autour du passage et l’état des vantaux ouvert / fermé, sans rendre OUVRIR inaccessible. Prévoir un fond sombre ou un raccord maîtrisé vers la salle du trône, sans montrer un vide non construit.

Essomba finit actuellement près de `[0,0,-5.7]`, Akissi près de `[1,0,-3.9]`. La dernière caméra est `antichambre_range.inserts.essomba_dos` ; autre cadre réel pour `range`. À partir des vrais corps et tailles, mesurer avant de figer les trajets. Aucune traversée du bois, du cadre ou d’Akissi. Choisir ensuite un court départ cadré / coupe au seuil si le trajet intégral n’est pas crédible. Le serment des jumeaux reste devant la porte et doit conserver l’ordre et le sens des textes.

Vérifier dernière réplique, départ, récupération du contrôle, approche d’OUVRIR, serment, transition de lieu et rechargement. Passage rapide et mouvements réduits doivent aboutir au même état sans rejouer l’ouverture. Sauvegardes et déblocages identiques. Planche fermé / mi-course / ouvert, vue latérale des pivots, et vidéo muette depuis les vraies caméras avec vrai panneau, aux formats 16:9 et paysage large. Fenêtres minimisées et audio Dummy pendant les captures ; ne jamais changer le volume système.

Livrer sur branche / PR sans fusion. Cette demande ne valide ni une nouvelle mise en scène narrative ni la qualité finale du raccord.
