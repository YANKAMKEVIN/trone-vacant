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
57 tests GUT /39 824 assertions et 12 tests Python réussis ; sélection complète réexécutée après le regroupement et les raccords. Données, traductions, taille et budget d’assets conformes :
368,1 Mo 3D +14,5 Mo haut +92,6 Mo 2D. Salle seule : 59 appels /217 252 triangles,
sous les plafonds antérieurs 160 /220 000. Les assertions des anciennes couronnes sont
remplacées par celles des couches découpées, éclairées et hors du praticable.
Avertissements de rétention ObjectDB à la fermeture de certains tests encore présents.
## Revue native finale

[Run 50175904930](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50175904930),
code `4e110684`, artifact `17172832694`. Quatre PNG bruts haut/1920×1080 relus :
deux vues à caméra de jeu inchangée et deux diagnostics statiques de raccord à ±2 m.
Preuves, empreinte et JUnit dans `art/environnements/cour_ekondo/native_v8/`.
Le contrôle headless a aussi été exécuté, mais n’est pas utilisé comme preuve visuelle.

| Critère | Verdict sur les vues contrôlées |
|---|---|
| Relief et masses | La pente herbeuse n’est plus le seul fond : une couverture forestière continue habille les volumes. |
| Végétation crédible | Masses détaillées et irrégulières ; les bosquets isolés ont été remplacés. |
| Profondeur et raccords | Strates plus froides superposées ; bord vertical gauche corrigé et contrôlé depuis les deux décalages. |
| Duel et lumière | Personnages et lances entiers, menu dégagé et ombres lisibles sur les deux vues principales. |

**Intégration du lointain validée pour les cadrages contrôlés.** Cela ne valide pas toute
la 3D comme décor final. Les peintures sont réservées au lointain ; le premier plan reste
plus stylisé et doit encore gagner en cohérence avec le concept. Les vues décalées sont des
diagnostics de raccord, pas des propositions de cadrage du combat : les acteurs peuvent y
sortir du cadre ou passer près du menu. Aucun parcours complet d’exploration, rendu nocturne
ni mesure FPS/téléphone n’est annoncé.

Banc complet haut : **152 appels /260 765 triangles /une lumière à ombre**, contre
152 /263 231 auparavant ; salle seule : 59 /217 252, ensembles différents.
La méthode et les limites sont réutilisables via `ForestLayers` et le guide du dépôt.
CI complète à attendre avant toute fusion ; PR en brouillon, aucune fusion.

![Vue réelle](../../art/environnements/cour_ekondo/native_v8/cour_menu.png)
![Comparaison](../../art/environnements/cour_ekondo/native_v8/avant-apres.jpg)
[Contrôle gauche](../../art/environnements/cour_ekondo/native_v8/raccord_gauche.png) ·
[Contrôle droit](../../art/environnements/cour_ekondo/native_v8/raccord_droite.png) Tests headless/Dummy, rendu distant Xvfb/Dummy,
sans fenêtre locale ni son, sans fusion ni validation téléphone.

Premier rendu `50174154998`, source `6659bce9` : forêt continue et lumière lisible,
mais bord vertical du panneau à gauche près de la galerie. Correction : couverture
latérale supplémentaire et alpha de sommets atténué aux bords, régression sur les
bords et l’orientation des faces. Nouveau rendu requis avant validation des raccords.

Les strates sont regroupées en un seul maillage/matériau, teintes et miroirs inscrits dans
les sommets et UV. Deux vues diagnostiques de la caméra décalée de ±2 m sont ajoutées
à la capture, distinctes des deux images principales à caméra réelle inchangée.
