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

Rendu natif distant Xvfb/Dummy en cours ; ne pas confondre les tests headless avec une preuve visuelle.
