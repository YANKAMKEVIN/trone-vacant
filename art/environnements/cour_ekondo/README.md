# Cour de combat d’Ekondo — première construction native

Direction choisie par Kevin le 17 décembre 2026 à partir de `concept.png`.
Ce concept est une intention artistique ; seule la preuve native montre le moteur.

## Fabrication

- Architecture : `game/world/ekondo_courtyard.gd`, atelier de maçonnerie `ekondo_mesh.gd`.
- Paramètres [D] : `data/decor/cour_ekondo.json`, implantation réelle `data/lieux/cour_armes.json`.
- Dallage de 8,7 m de rayon, douze bandes de dalles séparées par des joints de 25 mm.
- Galerie au nord, de 9,2 × 3,5 m, bois et chaume avec charpente de bronze, claustra en volume.
- Porte à l’est, passage de 2,4 m libre, piédroits modelés, mécanisme de bronze/céramique.
- Conduits lumineux restreints à l’enceinte et au mécanisme ; sol lisible sous les attaques.
- Peintures du chapitre 1 et végétation déjà enregistrées ; aucun nouveau modèle externe.
- Assemblage par matière et par module, pas un nœud par dalle ou barre de treillis.
- Ancienne LightmapGI retirée du lieu : ses UV et ses ombres ne correspondent plus aux volumes.

## Direction du concept

Outil : ImageGen intégré. Référence : panneau droit de
`art/animation/kame_garde_vivante/native/cadrage-avant-apres.jpg`.

Demande : vue 16:9 depuis la caméra de combat, Kamé bleu au premier tiers gauche,
un garde rouge en face, aire centrale dégagée, menu futur à droite sans personnage dessous.
Architecture originale d’Afrique centrale imaginaire : terre rouge, pierre sombre,
bois sculpté, chaume et écrans tressés, bronze et conduits d’énergie turquoise intégrés
aux équipements. Porte monumentale fonctionnelle, galerie ombragée, sol concentrique usé,
lumière chaude oblique, végétation aux marges. Éviter les signes sacrés réels,
les pyramides égyptiennes, les décors copiés d’une franchise, le néon partout,
les poteaux devant les combattants et les fausses interfaces.

## Limites

La finesse de l’image générée n’est pas reproduite automatiquement. Cette construction
réutilise les matières disponibles et les vrais modèles de Kamé et du garde ; elle ne
remplace ni leurs modèles ni leurs animations. Budget statique et captures à cadence fixe
ne mesurent pas la fluidité d’un Galaxy S21. Aucune validation sur téléphone dans ce lot.

Passe de revue : sens horaire du dallage corrigé, terre autour du cercle, parvis
au-delà du portail, manguiers du prologue réemployés. Collisions des murs et du banc
raccordées aux volumes visibles, porte et positions du récit vérifiées.

## Livraison native

Deux PNG bruts dans `native/`, caméra et HUD réels, source `97e1829a`, run
`50114123538`. Provenance, empreintes et JUnit archivés. Éclairage du matin local
à 250° pour montrer la façade, sans modifier la lumière des autres lieux.
