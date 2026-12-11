# Socle technique (jalon A)

Ce que le dépôt garantit avant la première scène de jeu, et comment s'en servir.

## Démarrage

`game/boot/boot.tscn` lit les options de lancement ([LaunchOptions]), règle les graphismes
(`Graphics.setup`), ouvre l'emplacement de sauvegarde (`Saves.open`), puis pose le lieu de la
partie ([Place]). Un départ direct (`--depart=<lieu>`) ou le bot (`--bot=<parcours>`) écrivent
dans leur propre emplacement (`debug`, `bot`) : **ils n'écrasent jamais la partie du joueur**.

## Sauvegarde (à valider seule sur téléphone)

| Garantie | Où | Test |
|---|---|---|
| Enveloppe `{format, version, checksum, payload}`, somme FNV-1a 32 bits | `core/save/save_envelope.gd` | `test_save_envelope.gd` |
| Écriture atomique : temporaire écrit, relu, puis renommé | `core/save/save_system.gd` | `test_write_is_atomic_and_keeps_backup` |
| Copie de secours `.bak` ; reprise si le principal manque ou est abîmé | idem | `test_power_cut_between_renames_restores_backup` |
| Fichier abîmé mis de côté (`.corrupt`), jamais effacé | idem | `test_corrupt_main_is_kept_aside_and_backup_used` |
| Version plus récente refusée **et jamais écrasée** | idem + `Saves.can_write` | `test_newer_version_is_refused_and_never_overwritten` |
| Stockage plein : rien n'est touché | idem | `test_storage_full_touches_nothing` |
| Migrations en chaîne, étape manquante = refus sans toucher | `core/save/save_migrations.gd` | `test_migrations_run_in_order` |
| Chaque ancienne version reste lisible (témoins) | `tests/fixtures/save/v*.json` | `test_save_fixtures.gd` |
| Sauvegarde à la mise en arrière-plan (appel, accueil, écran éteint) et à la fermeture | `game/autoload/saves.gd` | `test_background_saves_with_capture` |

Format v1 ([GameState]) : lieu, position, orientation, temps de jeu, drapeaux d'histoire.
Format v2 (menus, lot 2) : + `party` ([PartyState]) : `actifs`, `reserve`, `membres`
(id → pv, arme, posture, imprégnation), `sac` (id → quantité), `cauris`. L'étape v1 → v2 pose
l'équipe de départ de `data/partie/depart.json`.
Emplacement unique `user://partie.json` [D] ; le nombre d'emplacements est une décision de design.

Format v3 (climat, lot 5) : + `moment` (moment de la journée, "" = celui du lieu). L'étape
v2 → v3 pose "" : le lieu garde son moment, comme avant.

Format v4 (progression) : + `xp` dans `party.membres.<id>` ([PartyProgress]). L'étape v3 → v4
pose l'Expérience du niveau du profil (`data/battle/combattants.json`), sans toucher un `xp` présent.

**Changer le format** : `SaveMigrations.CURRENT + 1`, une étape dans `step()`, et le témoin
`tests/fixtures/save/vN.json` de l'ancienne version, écrit **avant** le changement.

## Niveaux de graphismes

`data/graphics/tiers.json` ([D], à mesurer) :

| Réglage | haut (S24) | moyen (S21) | bas (plus anciens, hors cible) |
|---|---|---|---|
| échelle du rendu 3D | 1,0 | 0,75 | 0,7 |
| anticrénelage | MSAA 2× | MSAA 2× | FXAA |
| carte d'ombre de la lune | 2048, douce | 2048, douce | 1024 |
| ombres des torches | oui | oui | non |
| halo, brouillard | oui | oui | non |
| plafond d'images par seconde | 60 | 30 (décision de Kevin du 11 décembre) | 30 |

Choix au lancement : option `--graphismes`, sinon le choix gardé du joueur
(`user://reglages.json`), sinon le modèle (`data/graphics/devices.json`). Les réglages globaux
s'appliquent au viewport (`Graphics.apply`), ceux de la scène à chaque lieu
(`Graphics.apply_to_scene`).

## Budget de performance

`data/perf/budget.json`, référence **S21 au niveau moyen** (cible minimale depuis le 11 décembre ; relevé le même jour d'après les mesures publiées, à confirmer sur le S21 : `docs/tech/budget-s21.md`) :

| Niveau | temps d'image (95e centile) | appels de dessin | triangles | lumières à ombre |
|---|---|---|---|---|
| haut | 16,7 ms | 600 | 800 000 | 4 |
| moyen | 33,4 ms | 450 | 600 000 | 3 |
| bas | 33,4 ms | 200 | 250 000 | 1 |

- **En CI** : la salle est construite à chaque niveau et son coût estimé ([SceneStats]) doit
  tenir le budget (`test_scene_fits_every_tier_budget`). Ce test a déjà servi : il a refusé
  cinq lumières à ombre au niveau haut.
- **Sur téléphone** : `tools/profile_device.sh` mesure le temps d'image réel ([PerfProbe]).
- **Paquet** : images ≤ 2048 px et 4 Mo, modèles ≤ 20 Mo (`tools/check_budget.py`) ; APK sans plafond, sa taille est affichée en CI (décision de Kevin du 10 décembre).

## Bot

`tools/bot.sh` lance le vrai jeu sans écran (`--fixed-fps 60`, aussi vite que possible) avec
`--bot=salle_du_trone`. Le bot ([BotDriver], [BotRoute]) pousse le même joystick que le joueur,
suit `data/bot/salle_du_trone.json`, déclenche la zone du trône (drapeau d'histoire), sauvegarde,
relit le fichier et compare la position. Il quitte avec 0 ou 1 et écrit `user://bot_report.json`.
Il échoue s'il n'avance plus (`stuck_s`) ou dépasse `timeout_s`. Chaque nouveau lieu aura son
parcours ; à terme, le bot finit le prologue puis chaque chapitre.

## CI (`.github/workflows/ci.yml`)

Cinq tâches, toutes bloquantes : **contrôles** (400 lignes, données, budget, version), **tests GUT**
(import sans erreur, puis la suite), **bot**, **APK Android** (artefact téléchargeable,
`trone-vacant-<version>-<commit>`). Godot et ses modèles d'export sont vérifiés par leur somme
SHA-512.

## Ce que le socle ne fait pas encore (décisions de design ou phase 2)

Modèle de Kamé et animations Mixamo, joystick définitif (bible UI/UX), menus, dialogues,
combat, textes FR/EN, musique. Le joystick tactile actuel est un outil de test, au dessin minimal.
