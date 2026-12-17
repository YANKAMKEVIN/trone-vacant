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
même nombre de feuilles. Marge réinvestie dans le relief et les masses du lointain.
Aucun nouvel asset externe, aucun changement de lumière ni d’espace jouable.

## Vérification

Tests locaux headless/Dummy ; images distantes Xvfb/Dummy, sans fenêtre locale ni son.
Une erreur de typage d’un tableau dans la construction des canopées a été corrigée
avant livraison ; régression sur la construction réelle et les normales ajoutée.
Résultats et revue des images à compléter après les vérifications.
