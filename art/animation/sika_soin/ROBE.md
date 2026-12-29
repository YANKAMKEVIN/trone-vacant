# Sika — robe du soin de Tamo

Dérivé de `alma_adulte.glb`, source SHA-256 dans le manifeste. Modèle original intact. La version dérivée conserve les positions au repos, UV, textures, squelette et clips ; elle ajoute des correctifs de tissu, sans simulation physique. Aucun nouveau son. Les textures JPEG existantes sont référencées par URI relative, sans copie ni nouvelle palette.

## Fabrication reproductible

Les outils sont dans `tools/animation/robe_tamo/`. Exécuter uniquement dans une copie QA du projet, en profil isolé, `--headless --audio-driver Dummy`. Le conducteur `capture.gd` exporte la géométrie de base, les matrices réelles de skinning et le terrain en `/private/tmp/sika-cloth-{d01..d16,b01..b08,u01..u08}.json`. Il ne mesure pas les formes déjà appliquées : les vérifications finales indépendantes, elles, les incluent. La préparation, les appuis et les positions de scène doivent être ceux du candidat.

```sh
godot --headless --audio-driver Dummy --path COPIE_QA -s res://tools/animation/robe_tamo/capture.gd
blender -b --python tools/animation/robe_tamo/select.py -- --project COPIE_QA --sample /private/tmp/sika-cloth-d16.json --output /private/tmp/robe-selection.json
blender -b --python tools/animation/robe_tamo/build.py -- --project COPIE_QA --samples /private/tmp --selection /private/tmp/robe-selection.json --target COPIE_QA/assets/personnages/alma_adulte/soin/alma_adulte.glb --report /private/tmp/robe-manifeste.json --base-commit COMMIT_SOURCE
```

Blender 5.3.1 fournit numpy et mathutils ; aucune installation réseau nécessaire. Contrôler les marqueurs `CLOTH_DUMP_COMPLETE`, `CLOTH_SELECTION_COMPLETE`, `CLOTH_MORPHS_COMPLETE`, car un code de sortie Blender nul ne garantit pas l’absence d’erreur Python. Réimporter dans Godot puis rejouer les contrôles de surface et de contacts.

Sélection : zone de robe entre 0,22 et 0,90 m au repos, hors masque peau ; toutes influences de main / tête / bras protégées dans le générateur. La correction projette doucement le tissu sur le terrain avec marge 4 mm et transition 8 mm ; elle ne déplace ni os ni appuis. Inversion des matrices de skinning pour retrouver les deltas locaux ; normales recalculées en préservant les normales artistiques initiales hors de la déformation. Sommets non utilisés du GLTF conservés. Les formes sans effet sont omises.

Les courbes d’activation sont dans `data/personnages/tissu_soin_sika.json` ; deux formes voisines au plus sont actives. Les valeurs sont remises à zéro à la libération de leur propriétaire. Formes réservées au soin et au relevé de Tamo ; reste du jeu au repos identique. Ce n’est ni une robe simulée dans tous les mouvements, ni une validation de performance sur téléphone.

## Validation

Voir `tests/integration/test_tamo_cloth_surface.gd`, `test_tamo_foot_support.gd` et les tests existants de peau / regard / caméra. La sonde de surface mesure tout le bas du corps réellement déformé, sans reprendre la sélection de tissu de l’auteur ni sa formule de projection. Les tests ne suffisent pas à déclarer la scène artistiquement achevée : film natif et continuité de campagne requis.
