---
name: godot-conventions
description: Conventions de code et d'architecture Godot 4.7 (3D, rendu mobile) / GDScript du Trône vacant — typage, nommage, séparation core/game, données, tests GUT déterministes. À charger avant d'écrire ou de relire du GDScript dans ce dépôt.
---

# Conventions Godot — Le Trône vacant

Godot **4.7**, 3D, rendu `mobile`, physique Jolt. Reprises de Pokemake, adaptées à la 3D.

## GDScript

- **Typage statique partout** ; `:=` quand le type est évident. Tabulations, lignes ≤ 100 caractères.
- Ordre : `class_name` → `extends` → doc `##` → signaux → enums → constantes → variables → `_privées` → méthodes virtuelles → publiques → `_privées`.
- Fichiers `snake_case`, classes `PascalCase`, constantes `SCREAMING_SNAKE`, privé `_`. Signaux au passé.
- Identifiants de code en anglais ; commentaires, docs et textes en français (textes du jeu en données, FR et EN).
- **400 lignes au plus par fichier** (`tools/check_size.py`, bloquant en CI) : découper avant.

## Architecture

- `core/` : logique pure (`RefCounted`), sans arbre de scènes ni rendu → testable en unitaire.
  Sauvegarde (`core/save`), état (`core/state`), niveaux graphiques (`core/graphics`), budget
  (`core/perf`), déplacement (`core/movement`), bot (`core/bot`), options de lancement (`core/boot`).
- `game/` : nœuds et scènes, qui affichent et relaient. Autoloads : `InputSetup`, `Graphics`,
  `Saves` — un rôle chacun, pas de référence circulaire.
- `data/` : tout le contenu et les réglages (niveaux graphiques, budget, lieux, parcours du bot,
  départs directs, entrées). Jamais de valeur de jeu codée dans la logique.
- Nouveau champ sauvegardé → `SaveMigrations.CURRENT + 1`, une étape de migration, et un témoin
  `tests/fixtures/save/vN.json` écrit par la build d'avant.
- Nouveau lieu → `data/lieux/<id>.json` + `data/debug_start/<id>.json` + un parcours du bot.

## Tests (GUT 9.7)

- `tests/unit/test_<sujet>.gd` (core), `tests/integration/` (scènes, `add_child_autofree`).
- **Chaque bug trouvé devient un test**, dans le même commit que le correctif.
- Durées en temps simulé (`wait_physics_frames`, pas `wait_seconds`) ; le bot standalone tourne
  en `--fixed-fps 60` (`tools/bot.sh`), indépendant de la vitesse de la machine.
- Après tout changement : `godot --headless --path . --import` sans ligne `ERROR`, puis
  `tools/test.sh -f <motif>` pendant la tâche, `tools/test.sh` avant la PR.
