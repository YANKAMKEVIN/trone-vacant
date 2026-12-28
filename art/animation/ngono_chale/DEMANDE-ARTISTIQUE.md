# Ngono : un châle qui accompagne réellement le corps

La scène est `ch14_palais_02_antichambre`, surtout les prises `antichambre_ngono`, `antichambre_fils`, `antichambre_retrait_main` et le tableau `antichambre_corps`. Les images jointes viennent du banc natif `codex-ngono-claude-v1`, 32 et 36 s. Elles montrent le problème du vêtement ; elles ne certifient pas la scène complète.

## Défaut observé

Le châle brun devient une grande surface rigide au-dessus de la poitrine quand Ngono est couchée. Il masque une partie du cou et se lit comme une plaque. Le petit élément turquoise est sa broche : le conserver, ne pas le traiter comme un marqueur d’interface.

## Source et identité à préserver

- Entrée `ngono` de `data/personnages/modeles.json`, taille 1,62 m, corps et visage d’Ahou ; étoffe `assets/personnages/variantes/kadi.jpg`. Foulard clair, palette actuelle, broche turquoise, identité et âge narratifs inchangés.
- Accessoire actuel : `assets/personnages/variantes/acc_chale.glb`, attaché à `Spine2`, taille 1,12. Ne pas modifier cet accessoire ni `ahou.glb` globalement : ils sont partagés.
- Produire un vêtement propre à Ngono, ou un modèle dérivé dédié, sur son vrai squelette. Les outils de châle / vêtement de Mère Aya (`corps_aya.py`, `habit.py`) sont une base technique possible ; ne pas lui attribuer l’identité ou le costume de Mère Aya.

## Résultat demandé

Un tissu souple qui reste porté autour des épaules et retombe sur le thorax et les côtés en position couchée. Bord du cou dégagé, plis lisibles, épaisseur discrète, aucune pointe dans la gorge, aucune intersection avec les bras ou la main tenue. Pas de disparition du vêtement pour masquer le défaut. La broche suit le tissu sans flotter. Ne pas changer le geste du fils ni déplacer les corps pour compenser le vêtement.

Contrôler debout, interposition devant la lame, chute, main tenue, fermeture des yeux, immobilité finale et reprise sauvegardée. Réimporter dans Godot et vérifier au niveau haut et bas, avec le vrai panneau de dialogue. Respecter le budget de la classe `nomme` de `data/personnages/budget.json`, les noms d’os / clips existants et la charte de peau du projet.

## Livraison

GLB dérivé et textures éventuelles dans un dossier dédié ; script reproductible ou fichier Blender ; manifeste des dimensions, os, matériaux et clips ; planche comparative des poses ci-dessus et courte vidéo muette depuis les vraies caméras. Aucun changement de récit, récompense ou statistiques. Branche / PR séparée, sans fusion ; préciser la source exacte et les limites encore visibles.
