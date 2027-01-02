# C9 — chute de Pa Eboa sur la berge

La prise `rive_perche` garde ses personnages, sa durée, le coup, la chute et l’immobilité finale. Textes, choix, récompenses et conditions narratives restent inchangés.

Le clip source dure 2,73 secondes. Sa vitesse est calée à 1,13 sur les 2,45 secondes disponibles, pour atteindre naturellement sa dernière image avant la réplique. Le dernier repère ne masque plus 0,77 seconde de mouvement par un saut à la fin.

## Corps et terrain

Le maintien des pieds convenait à la position debout ; pendant le clip de chute, il pouvait descendre le bassin jusqu’à enfouir le buste. La pose `chute_appuyee` utilise `_sol` pour les appuis du corps entier. Cela corrige l’essentiel, mais la mesure indépendante de la vraie peau révélait encore des traversées entre les instants les plus visibles.

L’option `_appuis_corps` emploie donc le lecteur existant d’enveloppes de peau, dans son groupe séparé `corps`. Le groupe historique `pieds` reste le défaut. Pour le corps de Sekou utilisé par Pa Eboa, 31 points exacts de peau / tissu sont calibrés sur cette trajectoire. Le bassin remonte uniquement quand cette enveloppe passe sous la hauteur locale du terrain, avec la marge existante de 1 mm. Les bras et les jambes conservent leurs longueurs ; aucun mesh ni asset modifié.

La calibration porte sur cette chute. Elle ne constitue pas un réglage universel de toutes les poses de Sekou. [Atelier et limites](../../tools/animation/rive_pa_eboa/README.md). La validation indépendante relit les maillages complets du buste et de la tête à 21 instants ; elle ne se contente pas des points du runtime. Passage rapide, mouvements réduits et restauration retrouvent le même corps final sans ajouter de conséquences ou de statistiques.

## Décor et caméra

Un palétuvier traversait le corps et masquait le coup. Son unique point visuel proche de la berge et son collider associé sont retirés ensemble. Le mécanisme existant `herbes.vides` dégage seulement 3,4 × 4,6 mètres autour du tableau ; le reste de la mangrove reste semé de la même façon. `fleuve_stage_clearance.apply` applique ce réglage sans double ajout lors d’une régénération du lieu. Son contrôle Python vérifie aussi la conservation des plantes et collisions voisines.

Les plans montrent l’arrivée de Modou, puis suivent la descente du corps ; l’insert final garde la perche, le corps et le vrai panneau à l’image. Ce cadrage ne répare pas à lui seul les autres gestes de la rive.

## Ce qui reste ouvert

La poussée ne touche pas encore correctement la coque, la pirogue ne dérive pas avec le geste, les deux mains d’Ekwalla suivent mal la pagaie et le coup de Modou reste une pose à recalibrer. Ces points empêchent encore de déclarer l’ensemble de la rive scène de référence. Les funérailles et le serment final ont leur propre chantier ; aucune note 18/20 automatique.
