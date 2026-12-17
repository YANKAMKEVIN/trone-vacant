# Cohérence de peinture — Kamé et garde 2D

17 décembre 2026. Diagnostic demandé par Kevin ; aucune peinture du jeu remplacée.

![Deux peintures de combat à une échelle commune](captures/coherence-gardes-2d.jpg)

Comparaison des premières poses sur fond neutre, couleurs conservées, à 200 px/m selon
le calibrage du jeu. Agrandissement de diagnostic avec Lanczos ; le jeu emploie le filtrage
linéaire avec mipmaps. Le rendu de combat existant `avant_garde.png` du lot
`outputs/trone-vacant-qualite-validation/combat-2d-reference/` a également été relu.
Cette ancienne capture sert au diagnostic, pas à une nouvelle validation de HEAD.

## Constat

Kamé en combat (`kame_lance.webp`) présente des contours francs, un modelé simplifié,
des ombres découpées et un visage très dessiné. Le garde (`garde_lance.webp`) présente
des transitions plus douces et une texture plus modelée ; il paraît plus flou en jeu.
L'écart est visible dans les sources, avant éclairage ou effets du moteur. Les figures
d'exploration ont leur propre traitement plus détaillé : l'écart concerne aussi le passage
exploration/combat et ne se réduit pas au rouge du costume contre le bleu.

Les proportions d'un adulte et d'un enfant diffèrent normalement. Harmoniser la peinture
ne signifie pas donner au garde la tête, l'âge ou les proportions de Kamé.

| Planche de combat | Grille totale | Taille d'une case | Fraction de corps calibrée | Taille du personnage |
|---|---|---|---:|---:|
| Kamé | 3 × 4 | 578 × 420 px | 0,924 | 1,35 m |
| Garde | 6 × 2 | 341 × 260 px | 0,776 | 1,75 m |

Les grilles comprennent les deux orientations ; `lignes=2` de Kamé désigne les deux
rangées de gestes par orientation. L'étalonnage est celui de `BattleStage2D._wear` :
`hauteur_case × part_corps / hauteur_m`. Il donne environ 287 contre 115 pixels par mètre
de corps debout, soit une définition linéaire environ **2,5 fois plus faible pour le garde**.
Ce calcul utilise le calibrage déclaré, pas une mesure de netteté ou de qualité artistique.

## Recommandation de production

1. Prendre Kamé combat comme référence proposée pour ce duel : contours, simplification
   des volumes, netteté et lumière peinte. Conserver le costume et l'identité adulte du garde.
2. Refaire une seule pose de garde en haute définition. Viser au moins la même densité
   linéaire utile que Kamé : environ 503 px de corps debout pour un garde de 1,75 m [D].
   Avec le cadrage actuel et `part_corps=0,776`, cela demande une case d'environ 648 px
   de haut ; la largeur doit laisser la lance entière. Un agrandissement du fichier actuel
   ne crée pas les détails manquants.
   C'est une cible pour la source artistique. Le budget actuel limite les textures à
   2048 px au niveau courant et 4096 au niveau haut : le conditionnement des poses doit
   être étudié avant intégration, sans simplement multiplier par 2,5 l'atlas à six colonnes.
3. Comparer à l'échelle du jeu, côte à côte dans le même décor, puis sur fond neutre.
   Vérifier aussi ombres au sol, contours sur fond clair/sombre et vue de nuit.
4. Après revue de cette pose, décliner élan, frappe, parade, touché et victoire en gardant
   visage, costume, lumière et ligne de pied cohérents. Recalculer les repères de lance et
   d'appuis si la taille des cases change ; ne pas conserver des coordonnées en pixels périmées.

Une correction de contraste ou de netteté seule ne suffit pas à harmoniser ces peintures.
Diagnostic initial conservé ci-dessus. La pose pilote a ensuite été validée par Kevin,
puis les cinq autres poses demandées et intégrées. Sources, prompts et calibrage dans
[`art/deux_d/garde_lance/`](../../art/deux_d/garde_lance/README.md).
Le conditionnement retenu atteint environ 450 px de corps debout, soit 257 px/m,
contre 115 auparavant et 287 pour Kamé ; atlas courant de 2040 ×2048, sans dépasser le budget.
