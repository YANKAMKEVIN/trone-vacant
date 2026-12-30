# Hampe tenue par deux paumes

`performance_two_hand_prop.gd` est un modificateur de squelette exécuté après la pose du corps. Une phase d’accessoire peut demander `prise_deux_mains: true` et un `rayon_hampe` en mètres. L’objet possède un repère `Prise` ; son axe Y va de la main gauche vers la droite. Le repère corrige le recentrage automatique du modèle par PropPlacer.

Les paumes proviennent des vrais os / surfaces disponibles. Les poignets accompagnent l’axe avec le solveur de contact ; la longueur des segments du bras est conservée. L’objet reste rigide, les mains peuvent glisser sur sa hampe. Le modificateur calcule la transformation dans le monde, puis la publie aussi sur les maillages avant le rendu forcé. Cela évite de dépendre d’une attache d’os mise à jour une image plus tard.

Le système est opt-in, chargé à la demande : la 2D et les accessoires ordinaires ne chargent pas ce rig. Une transition vers une phase posée libère le modificateur. Le transfert entre deux prises garde le même accessoire et son propriétaire ; l’ancienne prise ne le détruit pas. La destruction du modèle libère son modificateur.

## Référence C6

La pagaie de Ndèye est un accessoire original en bois, sans changement de son arc ou de ses statistiques. Les portages de mains existants amènent les poignets au-dessus du bord du bateau ; la pose de récupération abaisse la main droite. Une flexion de doigts accompagne la prise. La coque proche, haute et lointaine conserve ses autres faces et couleurs, avec la seule perche statique retirée par le générateur déterministe `tools/assets/pirogue_chenal.py`. Seule la bâtisse `pirogue_15` emploie cette variante.

Les tests échantillonnent les 6,4 secondes du geste tous les 0,1 s : distance peau–hampe, rigidité, longueur du bras, épaule fixe, absence d’intersection entre la hampe et les vrais triangles de la coque, et entrée effective de la pale dans le plan d’eau. Les reprises et mouvements réduits conservent un seul objet et les règles de partie.

## Limites

Un contact mathématique ne garantit pas une bonne interprétation. Chaque nouvel usage doit être revu dans sa vraie caméra, avec panneau réel : courbure des doigts, lisibilité de l’objet, appuis et récupération. Le solveur ne crée pas les os absents et ne remplace pas un modèle de main plus fin. Cette première pagaie n’ajoute ni sillage ni déplacement dynamique de la pirogue.
