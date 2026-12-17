# Cour d’Ekondo — végétation dense et lumière

Même branche `codex/cour-ekondo-3d`, PR #340, sans fusion.

## Changements [D]

Cinq arbres conservés, de 1 680 à 3 360 feuilles chacun, longueur nominale 26 à 34 cm.
Feuille pliée à deux triangles au lieu de quatre : coût des canopées inchangé.
Six massifs de 240 feuilles derrière les murs, regroupés en un seul MultiMesh ;
axe du passage est dégagé. Palette plus verte et variée, vent conservé.
Soleil du matin : énergie 1,25 → 1,65, élévation 28° → 38°, azimut 250° → 235° ;
soleil chaud et ambiance bleutée plus faible pour séparer lumière et ombre.
Brume basse 0,08 → 0,012 ; aucune règle météorologique ni autre lieu modifié.

## Vérification

Plafonds de la salle inchangés : <160 appels /220 000 triangles. Estimation :
55 appels /217 006 triangles (53 /213 670 auparavant). Aucun nouvel asset externe.
Tests locaux headless/Dummy, rendu distant Xvfb/Dummy ; pas de fenêtre locale ni son.
**41 tests GUT /39 919 assertions réussis** après la correction finale, ainsi que
11 tests Python. Chapitre 1 et ses budgets aux trois niveaux, volumes, passages,
positions du récit et cadre 2D couverts. Données, traductions, taille et budgets
assets conformes. Avertissements de rétention ObjectDB à la fermeture de certains
tests encore présents. Import sans erreur de script ; avertissements macOS de
certificat et de sauvegarde des réglages éditeur hors sandbox.
## Revue native finale

[Run 50148824185](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50148824185),
code `a61e9cef`, artifact `17159712880`. Deux PNG bruts haut/1920×1080 relus en entier,
caméra, personnages et HUD du jeu. Preuves, empreinte et JUnit :
`art/environnements/cour_ekondo/native_v4/`.

Canopées plus pleines, tiges des massifs visibles, feuillage et personnages éclairés
par un soleil chaud. Ombres franches des combattants et des canopées au sol ; galerie
plus sombre que l’aire de duel. Kamé et le garde sont entiers, leurs lances et le menu
à droite restent lisibles. Pas de retouche des PNG. La comparaison emploie la même
résolution et le même niveau graphique que `native_v3`.

Le banc complet haut compte **149 appels /260 519 triangles /une lumière à ombre**,
contre 146 /257 183 précédemment. La salle seule reste à 55 /217 006 ; ces estimations
couvrent des ensembles différents et ne mesurent pas les FPS.

Limites : fond encore brumeux, silhouettes des arbres simples, peu de strates dans
le lointain comparé au concept. Cette passe améliore la densité et le contraste ;
elle ne reproduit pas toute la peinture. CI complète encore en cours, aucune fusion.

![Vue native](../../art/environnements/cour_ekondo/native_v4/cour_menu.png)
![Avant/après](../../art/environnements/cour_ekondo/native_v4/avant-apres.jpg)

Premier rendu `50147280860`, source `34302b34` : canopées et contraste améliorés,
mais touffes de sous-bois paraissant flotter. Correction : tiges courbes et ramifications
regroupées en un lot ; test ajouté dans le même commit. 16 tests /35 100 assertions réussis.
Le rendu final confirme les ramifications reliant les touffes aux tiges. 41 tests /39 917 assertions
passés avant cette correction, 11 tests Python réussis.
