# Cour d’Ekondo — fond brumeux et silhouettes des arbres

Même branche `codex/cour-ekondo-3d`, PR #340, sans fusion.

## Changements [D]

Deux profils de couronne larges et irréguliers remplacent les bouquets verticaux,
avec des branches à plusieurs hauteurs, une courbure du tronc, une inclinaison et une
orientation par arbre. Nombre de feuilles des cinq arbres proches inchangé.
Un plan de quatre arbres simplifiés en vrais volumes derrière la porte, hors de
l’espace jouable, apporte une strate boisée entre l’enceinte et les montagnes.
Deux lots partagés, ombres distantes du feuillage désactivées. Sol étendu à 40 m.

Les nappes régionales de brume froide causaient le voile clair malgré la faible
densité locale. `brume_intensite` atténue leur opacité et leur contribution au
brouillard uniquement dans l’étalonnage matinal de la cour (0,22). Par défaut 1,
les autres lieux restent identiques. Les conditions météorologiques, l’assombrissement
et le caractère essentiel de la brume sont conservés.

## Vérification

Plafonds de salle conservés : <160 appels /220 000 triangles ; estimation
57 /218 662, contre 55 /217 006 précédemment. Aucun nouvel asset externe.
Tests locaux headless/Dummy, rendu distant Xvfb/Dummy ; pas de fenêtre locale ni son.
Résultats et images natives à compléter après les vérifications.
