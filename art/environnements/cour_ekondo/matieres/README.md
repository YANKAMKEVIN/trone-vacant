# Matières dédiées — cour d’Ekondo

Trois textures originales produites avec ImageGen intégré le 17 décembre 2026 : enduit
latéritique, grès de dalle sans joints peints, bronze patiné. Les prompts exacts sont
archivés dans `prompts.json`, les PNG générés dans `sources/`.

Préparation technique reproductible, sans génération API :

```sh
python3 tools/assets/cour_ekondo_textures.py
```

Dépendances : Pillow et NumPy, déjà utilisées par `tools/assets/relief.py`.
Chaque source est réduite à 1024 ×1024 pour le jeu, avec mipmaps ; les normales OpenGL
et la rugosité sont calculées par la chaîne de relief existante. Les JPEG finaux et leurs
imports sont dans `assets/decor/ekondo/textures/`. Aucune fissure de pavage n'est peinte
sur le grès : les joints sont ceux du dallage modelé dans Godot.

Les lanternes, ferrures, gravures, poteries et attaches sont une géométrie originale.
Les tentures réemploient la natte tissée du prologue, déjà au registre des droits.
La sonde de reflet de la cour se calcule une fois à l'arrivée, uniquement au niveau haut ;
les niveaux moyen et bas gardent le métal éclairé directement sans sonde locale.

Revue native de cette passe : `../native_v2/` et `docs/qa/cour-ekondo-matieres.md`.
Les PNG sont bruts ; les planches sont des recadrages de présentation.
