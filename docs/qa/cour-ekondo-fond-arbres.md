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
57 /219 910, contre 55 /217 006 précédemment. Aucun nouvel asset externe.
Tests locaux headless/Dummy, rendu distant Xvfb/Dummy ; pas de fenêtre locale ni son.
**54 tests GUT /40 032 assertions uniques et 11 tests Python réussis**.
Après la mise en forme finale du profil de ciel : 29 tests /35 213 assertions réexécutés
avec succès (cour, formes et ciel), sans changement des résultats uniques.
Budgets du chapitre aux trois niveaux, accès, places du récit et cadre 2D couverts.
Contrôles données, taille, traductions et budget d’assets conformes. Import sans erreur
de script ; avertissements macOS de certificat et de réglages éditeur hors sandbox.
Avertissements de rétention ObjectDB à la fermeture de certains tests encore présents.
Images natives à compléter après la revue visuelle.

Premier rendu `50151341317`, source `40ec846b` : fond moins voilé et houppiers élargis,
mais feuilles lointaines trop grandes. Correction : taille nominale 1,05 → 0,58 m,
48 → 100 feuilles par houppier lointain, groupes centraux rapprochés de l’axe sans
obstruer la sortie. Test de taille maximale ajouté. Nouvelle capture requise.
