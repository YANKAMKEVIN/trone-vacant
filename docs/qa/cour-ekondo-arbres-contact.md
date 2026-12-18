# Cour d’Ekondo — arbres proches et contact des murets

Même branche et PR #340, sans fusion. Suite au massif forestier de `native_v8`.

## Réalisation [D]

Écorce originale avec normales/rugosité, rameau détouré de cinq folioles. Troncs et
branches principales interpolés en courbes, normales radiales lissées et racines ;
les poutres de l’architecture gardent leur fabrication précédente par défaut.
Cartes pliées à quatre triangles avec découpe alpha, 216 rameaux par houppier au lieu
de 452 formes unies ; quantités du sous-bois ajustées pour conserver le budget.
Ombre de l’arbre hors champ toujours exclue pour protéger la lumière du duel.

Pied des murs : bande de terre irrégulière à bord alpha fondu, 48 petits éclats de pierre,
22 touffes de cinq pousses, sans collision ni ombre, hors du centre du terrain et de la
porte. Textures de terre et de pierre déjà présentes. Pas de nouveau texte joueur.
Sources et prompts : `art/environnements/cour_ekondo/arbres_proches/`.

## Critères

Arbres moins anguleux et plus cohérents avec le fond ; raccord sol/muret plus organique
sans long liseré uniforme ; sol du duel, silhouettes, porte et commandes dégagés.
Comparer les vues principales et les deux diagnostics latéraux à `native_v8`.
Tests locaux headless/Dummy, rendu distant Xvfb/Dummy ; pas de fenêtre locale ni son.
Résultats et revue des images en cours. Aucun rendu nocturne ni téléphone annoncé.
