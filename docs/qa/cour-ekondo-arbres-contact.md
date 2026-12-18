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
60 tests GUT /25 062 assertions et 12 tests Python réussis. Chapitre 1, budgets aux trois
niveaux, formes, accès, places du récit, profil de ciel et cadre 2D couverts. Import sans
erreur de script ; contrôles taille, données, traductions et budget d’assets conformes :
370,6 Mo 3D +14,5 Mo haut +92,6 Mo 2D. Salle seule : 62 appels /219 270 triangles,
sous les plafonds antérieurs 160 /220 000. Le nombre d’assertions change avec les nouvelles
cartes de rameaux et ne représente pas une mesure de qualité artistique.
Avertissements de rétention ObjectDB à la fermeture de certains tests encore présents.

## Revue native

Run [50191029096](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50191029096),
source `4c24bde4`, artifact `17179203164`. Quatre PNG bruts haut/1920×1080 relus
individuellement, caméra principale du jeu et deux diagnostics décalés de ±2 m.
[Avant/après](../../art/environnements/cour_ekondo/native_v9/avant-apres.jpg),
[provenance](../../art/environnements/cour_ekondo/native_v9/provenance.json).

- Feuillage nettement moins géométrique que `native_v8`, écorce plus lisible, absence
  de frange opaque visible sur les quatre images. Certaines fourches restent régulières.
- Contact des murs discret : petites pousses, terre et éclats périphériques, sans
  bande sombre uniforme visible ni débordement au centre. La galerie masque une partie
  du raccord et les racines ne sont pas toutes visibles depuis le duel.
- Corps, lances, menu et soleil préservés dans les deux vues principales. Les diagnostics
  latéraux contrôlent le décor ; ils ne valident pas la composition des acteurs.

Banc complet : **155 appels /262 783 triangles /une lumière à ombre**, contre
152 /260 765 dans `native_v8`. Ce sont des estimations de scène, pas des FPS.
Validation de cette passe sur ces cadrages seulement : pas de parcours complet de caméra,
de rendu nocturne ni de téléphone. Enseignements ajoutés au guide réutilisable ; les autres
scènes ne sont pas modifiées. PR en brouillon, sans fusion ; CI complète distincte de ces tests.
