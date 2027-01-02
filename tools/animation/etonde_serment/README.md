# Robe d’Étondè pendant le serment

Correctifs du seul tissu sous la ceinture, issus de seize relevés de la pose réelle dans Godot. Neuf formes correctives, deux actives au plus ; aucune simulation. La forme de repos, les dix tableaux d’attributs, les 25 528 triangles, les 68 nœuds, les trois clips et les textures d’origine sont identiques au modèle source. La géométrie des mains, bras et visage est protégée.

Les relevés compressés sont dans `tools/assets/fixtures/etonde_serment/`. Ils appartiennent au prototype de calibration sur `66c3c706`, avant le décalage temporel de la préparation et avant la correction des appuis de pieds ; les mêmes poids de flexion sont ensuite réutilisés. Ils ne constituent pas une capture de campagne. `generation.json` en conserve les empreintes exactes ; `identite.json` vérifie les invariants de l’asset.

Régénération depuis la racine du dépôt, avec Blender en arrière-plan (numpy et mathutils) :

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python tools/animation/etonde_serment/build.py -- --project . --samples tools/assets/fixtures/etonde_serment --selection tools/assets/fixtures/etonde_serment/selection.json --target /private/tmp/etonde-rebuilt.glb --report /private/tmp/etonde-rebuilt-report.json --base-commit 66c3c70622af033dba6747c7191e3e7a590d4101
```

Cette commande a été exécutée : le GLB régénéré est strictement identique au dérivé intégré, SHA-256 `0fa50112a63e30bdcc856e97a43396c407f684a13c8cf0f12b48d00400ae10c8`. Le générateur contrôle aussi les 1 655 occurrences de coutures dupliquées par Godot : position, UV, normales, poids, articulations et pose doivent être équivalents, aucune occurrence distincte n’est ignorée.

`select.py` permet de refaire le masque de tissu depuis le masque de peau et les UV, si la ressource source change. Ne pas réutiliser les anciens relevés après une modification du modèle, du rig ou de la flexion. Après réimport isolé/headless/Dummy, exécuter `test_etonde_oath.gd` sur les profils haut et moyen, puis revoir le geste et le vrai dialogue en natif minimisé/muet. Une projection sans traversée ne vaut pas drapé artistique terminé.
