# Cour d’Ekondo — reliefs naturels et bosquets

Même branche `codex/cour-ekondo-3d`, PR #340, sans fusion.

## Intention et critères de revue

Comparer la vue native au concept et à `native_v6` :
- Collines arrondies, sans mur ni bandes raides.
- Masses végétales irrégulières plutôt qu’arbres régulièrement alignés.
- Plans distingués par les formes, couleurs et brume.
- Duel, ombres et menu lisibles.

Les tests ne valident pas la beauté. Le bilan doit distinguer les progrès et les
critères encore insuffisants, sans annoncer que toute la 3D est finalisée.

## Réalisation [D]

Grille 48×4 par relief au lieu de 32×2, pentes arrondies en profondeur, crêtes sinueuses
à bruit non périodique, normales de pente et variations locales de teinte. Texture
d’herbe des Monts conservée. Douze bosquets sur deux plans, troncs et trois lobes de
canopée par arbre, regroupés par matière, sans ombre dans la cour.
Branches proches : 7 côtés au lieu de 9, brindilles 5 au lieu de 7, mêmes courbes,
densité des houppiers à 452 feuilles au lieu de 480. Marge réinvestie dans le relief et les masses du lointain.
Aucun nouvel asset externe, aucun changement de lumière ni d’espace jouable.

## Vérification

Tests locaux headless/Dummy ; images distantes Xvfb/Dummy, sans fenêtre locale ni son.
Une erreur de typage d’un tableau dans la construction des canopées a été corrigée
avant livraison ; régression sur la construction réelle et les normales ajoutée.
**57 tests GUT /42 024 assertions uniques et 11 tests Python réussis**, sélection complète
réexécutée après remplacement des couronnes, puis 32 tests de formes et ciel après élargissement des pentes. Budgets du chapitre aux trois niveaux, formes, passages,
positions du récit, profil de ciel et cadre 2D couverts. Import sans erreur de script ;
contrôles taille, données, traductions et budgets d’assets conformes. Salle seule :
59 appels /219 718 triangles, sous les plafonds antérieurs 160 /220 000.
Avertissements de rétention ObjectDB à la fermeture de certains tests encore présents.
Revue native et verdict sur les critères à compléter après réception des images.

## Premier verdict natif — refus des bosquets

Run `50161367725`, source `73b2ea05` : couronnes simplifiées trop lisses, en losanges,
non cohérentes avec le feuillage des arbres proches. Critère végétation non satisfait.
Correction : géométrie des feuilles existantes assemblée en amas irréguliers à la place
des ellipsoïdes. 32 feuilles par amas, 3 amas par bosquet. Densité des arbres proches
légèrement réduite (480 → 452 par houppier) pour réinvestir le budget dans ces détails.
Aucun verdict artistique global accordé sur le premier rendu.

Versants élargis en profondeur (36, 72 et 120 m) sans relever les crêtes pour éviter
l’effet de falaise herbeuse ; régression sur la pente des épaules (<35° au point témoin).

Rendu `50163043259`, source `77109722` : amas de feuilles plus cohérents, pentes adoucies,
mais sol de nouveau trop ombragé. Critère lumière/lisibilité non validé. Projection de
l’arbre hors champ retirée, ombres des autres arbres, de l’architecture et des personnages
conservées ; régression ajoutée. Nouvelle capture pour vérifier le sol.
