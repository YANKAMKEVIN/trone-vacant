---
name: android-deploy
description: Construire l'APK du Trône vacant, l'installer sur le téléphone de Kevin (Galaxy S24, ou S21, cible minimale) et mesurer la performance par niveau de graphismes. À charger pour toute validation sur téléphone.
---

# APK et téléphone

- **APK de la CI** : chaque PR et chaque commit sur `main` produisent l'artefact
  `trone-vacant-<version>-<commit>` (onglet Actions, tâche « APK Android »).
- **Sur le Mac** : `tools/build_android.sh` → `build/trone-vacant-debug.apk` (Godot 4.7.2,
  modèles d'export et SDK Android installés).
- **Même clé de débogage partout** (`tools/android/debug.keystore`, mot de passe public
  « android ») : un APK plus récent s'installe par-dessus sans désinstaller, la sauvegarde reste.
  Ne jamais changer cette clé : Kevin perdrait sa partie à la mise à jour suivante.
- Installer : `adb install -r build/trone-vacant-debug.apk` (package `dev.kevin.tronevacant`).

## Niveaux de graphismes

Choisis au premier lancement selon le modèle (`data/graphics/devices.json`) : S24, S23 et plus récents → haut,
S21 et S22 → moyen, A53 et A17 (hors cible) → bas, autre Android → moyen. Forcer : option `--graphismes=<niveau>`.

## Mesure de performance

```bash
tools/profile_device.sh                         # niveau choisi par le jeu
tools/profile_device.sh --graphismes moyen      # mesure de référence sur le S21
```
Dépose les options dans `user://lancement.txt` (APK debug seulement), lance la salle du trône,
lit la ligne `PERF {…}` du journal et la compare au budget (`data/perf/budget.json`). Résultat :
`build/perf/<modèle>-<niveau>.json`. Le budget de référence se mesure **sur le S21 au niveau moyen**.

## Journal

```bash
adb logcat -s godot:I        # « Graphismes : niveau … », « PERF … », erreurs GDScript
```
