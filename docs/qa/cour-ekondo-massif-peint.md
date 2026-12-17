# Cour d’Ekondo — massif forestier continu

Même branche et PR #340, sans fusion. Suite au verdict artistique partiel de `native_v7`.

## Méthode

Habillage original ImageGen intégré : forêt continue à canopées irrégulières, vrai alpha.
Source et prompt dans `art/environnements/cour_ekondo/massif/`. Asset de 2048×683,
2,6 Mo, compression VRAM et mipmaps ; trois plans fixes éclairés par le lieu, découpés à
l’alpha et sans ombre. Teintes et positions différentes pour séparer les distances.
Les douze bosquets isolés sont remplacés ; terrain, arbres proches et personnages restent
volumiques. Aucun nouveau texte joueur. La méthode et ses limites sont documentées dans
`docs/tech/decors-en-profondeur.md`, avec le module réutilisable `ForestLayers`.

## Critères et vérification

Mêmes critères : relief naturel, masse forestière crédible, profondeur lisible, duel dégagé.
Les panneaux sont un habillage du lointain ; vérifier leurs raccords et les angles de caméra.
Résultats et revue native en cours. Tests headless/Dummy, rendu distant Xvfb/Dummy,
sans fenêtre locale ni son, sans fusion ni validation téléphone.
