# Cour d’Ekondo — volumes et végétation

Même branche et PR #340, sans fusion. Suite de la passe matières.

Porte plus basse, piédroits évasés, profils chanfreinés et vantaux épais entrouverts.
Galerie plus profonde, bois courbes, poteaux sculptés et trois couches de chaume.
Cinq arbres à branches courbes et petites feuilles opaques, houppiers irréguliers,
sol extérieur raccordé. Passage utile de 2,4 m conservé ; troncs hors de la zone jouable.

## Vérifications

39 tests ciblés /23 106 assertions réussis (chapitre 1, décor, capture, matériaux,
montagne, cadre 2D et nouvelles géométries). Après ajustement du centre des houppiers :
14 tests /18 287 assertions réussis. Fermeture et orientation des faces, passage des
vantaux, hauteur des feuilles, limites de complexité du décor contrôlés.
Le pilote Dummy ne restitue pas les matrices du MultiMesh : les tests contrôlent le
tableau CPU effectivement transmis au moteur ; la végétation doit aussi être relue en rendu natif.
11 tests Python réussis. Données, traductions, taille et budgets d’assets conformes.
Tests locaux headless/Dummy ; aucune fenêtre ni sortie sonore. Avertissements de
rétention ObjectDB à la fermeture de la suite intégration encore présents.

## Revue visuelle

Deux PNG natifs bruts 1920×1080, niveau haut, caméra réelle, personnages et menu réels,
relus intégralement. Run [50139463082](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50139463082)
réussi, code `a732ebe2`, artifact `17156457235`. Empreinte et JUnit archivés dans
`art/environnements/cour_ekondo/native_v3/`.

La galerie a une silhouette plus épaisse et organique ; ses trois couches et les
courbes de charpente sont visibles. La porte montre des piédroits évasés et des
vantaux épais ouverts ; son passage reste lisible. Petites feuilles modelées et
branches remplacent les grandes cartes polygonales. Kamé et le garde sont entiers,
les lances et le menu à droite restent dégagés sur les deux vues.

Limites : végétation encore clairsemée, feuillage de fond plus simple et éclairage
plus plat que la peinture. Cette passe rapproche les volumes sans reproduire tout
le concept. La vue ne mesure ni les FPS ni la stabilité en jeu prolongé.

Le banc complet en haut estime **146 draw calls, 257 183 triangles, une lumière à
ombre** (contre 123 /224 883 auparavant). Le test de salle seule respecte ses plafonds
160 /220 000 ; ces chiffres ne couvrent pas les mêmes nœuds. Aucun nouvel asset externe.
La CI complète de la PR est encore en cours à la rédaction ; aucune fusion.

![Vue native](../../art/environnements/cour_ekondo/native_v3/cour_menu.png)
![Comparaison à niveau et résolution identiques](../../art/environnements/cour_ekondo/native_v3/avant-apres.jpg)
