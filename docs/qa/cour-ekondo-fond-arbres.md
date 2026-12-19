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
**54 tests GUT /40 033 assertions uniques et 11 tests Python réussis**.
Après la correction de taille du feuillage lointain, la sélection complète de neuf scripts a été réexécutée avec succès.
Budgets du chapitre aux trois niveaux, accès, places du récit et cadre 2D couverts.
Contrôles données, taille, traductions et budget d’assets conformes. Import sans erreur
de script ; avertissements macOS de certificat et de réglages éditeur hors sandbox.
Avertissements de rétention ObjectDB à la fermeture de certains tests encore présents.
## Revue native finale

[Run 50152735314](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50152735314)
réussi, code `37cc6df0`, artifact `17162021784`. Deux PNG bruts haut/1920×1080 relus
intégralement, caméra, corps et menu réels. Preuves, empreinte et JUnit archivés dans
`art/environnements/cour_ekondo/native_v5/`. Les preuves antérieures sont conservées.

Les couronnes sont plus larges, étagées et asymétriques ; elles encadrent la porte.
Le plan boisé se lit derrière l’enceinte et dans le passage, avec des feuilles plus
fines que sur le premier essai. La galerie et les murs perdent le voile blanc proche.
La brume régionale reste visible au loin. Kamé et le garde sont entiers, leurs lances
et le menu à droite sont dégagés sur les deux vues.

Limites : sol davantage ombragé sous les canopées, branches encore stylisées et plan
boisé peu dense ; lointain et ciel des Monts conservés, différents de la peinture.
Il ne s’agit pas d’une reproduction complète du concept.
Le banc complet haut compte **152 appels /263 423 triangles /une lumière à ombre**,
contre 149 /260 519 auparavant. Les chiffres de salle seule concernent un ensemble
différent ; aucune mesure de FPS ni validation téléphone annoncée.
CI complète encore en cours ; PR en brouillon, aucune fusion.

![Vue native](../../art/environnements/cour_ekondo/native_v5/cour_menu.png)
![Comparaison](../../art/environnements/cour_ekondo/native_v5/avant-apres.jpg)

Premier rendu `50151341317`, source `40ec846b` : fond moins voilé et houppiers élargis,
mais feuilles lointaines trop grandes. Correction : taille nominale 1,05 → 0,58 m,
48 → 100 feuilles par houppier lointain, groupes centraux rapprochés de l’axe sans
obstruer la sortie. Test de taille maximale ajouté. Capture finale relue : les pointes sont réduites, le plan boisé reste stylisé.
