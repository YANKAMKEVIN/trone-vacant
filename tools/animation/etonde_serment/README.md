# Robe d’Étondè pendant le serment

Correctifs du seul tissu sous la ceinture, issus de seize relevés de la pose réelle dans Godot. Trois formes correctives, deux actives au plus ; aucune simulation. La forme de repos, les dix tableaux d’attributs, les 25 528 triangles, les 68 nœuds, les trois clips et les textures d’origine sont identiques au modèle source. La géométrie des mains, bras et visage est protégée.

Les relevés compressés sont dans `tools/assets/fixtures/etonde_serment/`. Ils appartiennent au prototype de calibration sur `572d081b`, après correction des jambes et chevilles (prototype I). La scène finale utilise ensuite une surface d’appui réelle et affine la cheville gauche de 82° à 80° ; les correctifs du tissu restent issus de ces relevés, vérifiés sur la pose finale. Ils ne constituent pas une capture de campagne. `generation.json` en conserve les empreintes exactes ; `identite.json` vérifie les invariants de l’asset.

Régénération depuis la racine du dépôt, avec Blender en arrière-plan (numpy et mathutils) :

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python tools/animation/etonde_serment/build.py -- --project . --samples tools/assets/fixtures/etonde_serment --selection tools/assets/fixtures/etonde_serment/selection.json --target /private/tmp/etonde-rebuilt.glb --report /private/tmp/etonde-rebuilt-report.json --base-commit 572d081b8f578bf8292aff67eb303d7f376da8e3
```

Cette commande a été exécutée : le GLB régénéré est strictement identique au dérivé intégré, SHA-256 `9043b6917dac619b194da89e8ca5caf2df24cf2dbb4eca7f556646dad44817a5`. Le générateur contrôle aussi les 1 655 occurrences de coutures dupliquées par Godot : position, UV, normales, poids, articulations et pose doivent être équivalents, aucune occurrence distincte n’est ignorée.

`select.py` permet de refaire le masque de tissu depuis le masque de peau et les UV, si la ressource source change. Ne pas réutiliser les anciens relevés après une modification du modèle, du rig ou de la flexion. Après réimport isolé/headless/Dummy, exécuter `test_etonde_oath.gd` sur les profils haut et moyen, puis revoir le geste et le vrai dialogue en natif minimisé/muet. Une projection sans traversée ne vaut pas drapé artistique terminé.
