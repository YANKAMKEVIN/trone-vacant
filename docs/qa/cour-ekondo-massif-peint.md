# Cour d’Ekondo — massif forestier continu

Même branche et PR #340, sans fusion. Suite au verdict artistique partiel de `native_v7`.

## Méthode

Habillage original ImageGen intégré : forêt continue à canopées irrégulières, vrai alpha.
Source et prompt dans `art/environnements/cour_ekondo/massif/`. Asset de 2048×683,
2,6 Mo, compression VRAM et mipmaps ; trois strates principales et deux raccords latéraux, regroupés en un lot éclairé par le lieu, découpé à
l’alpha et sans ombre. Teintes et positions différentes pour séparer les distances.
Les douze bosquets isolés sont remplacés ; terrain, arbres proches et personnages restent
volumiques. Aucun nouveau texte joueur. La méthode et ses limites sont documentées dans
`docs/tech/decors-en-profondeur.md`, avec le module réutilisable `ForestLayers`.

## Critères et vérification

Mêmes critères : relief naturel, masse forestière crédible, profondeur lisible, duel dégagé.
Les panneaux sont un habillage du lointain ; vérifier leurs raccords et les angles de caméra.
57 tests GUT /39 718 assertions et 11 tests Python réussis ; 32 tests de formes/ciel
réexécutés après l’import VRAM. Données, traductions, taille et budget d’assets conformes :
368,1 Mo 3D +14,5 Mo haut +92,6 Mo 2D. Salle seule : 61 appels /217 228 triangles,
sous les plafonds antérieurs 160 /220 000. Les assertions des anciennes couronnes sont
remplacées par celles des couches découpées, éclairées et hors du praticable.
Avertissements de rétention ObjectDB à la fermeture de certains tests encore présents.
Revue native en cours. Tests headless/Dummy, rendu distant Xvfb/Dummy,
sans fenêtre locale ni son, sans fusion ni validation téléphone.

Premier rendu `50174154998`, source `6659bce9` : forêt continue et lumière lisible,
mais bord vertical du panneau à gauche près de la galerie. Correction : couverture
latérale supplémentaire et alpha de sommets atténué aux bords, régression sur les
bords et l’orientation des faces. Nouveau rendu requis avant validation des raccords.

Les strates sont regroupées en un seul maillage/matériau, teintes et miroirs inscrits dans
les sommets et UV. Deux vues diagnostiques de la caméra décalée de ±2 m sont ajoutées
à la capture, distinctes des deux images principales à caméra réelle inchangée.
