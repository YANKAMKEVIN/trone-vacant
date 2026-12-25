# Le Trône vacant

RPG d'aventure narratif **3D original**, fait pour être **vendu** (Play Store). Godot 4.7, rendu
mobile, GDScript. Android en paysage d'abord, iOS ensuite.

Kevin est le **directeur du jeu** : il conçoit (souvent avec ChatGPT), Claude implémente. Toute
décision de game design non documentée → la lui poser, ne pas l'inventer.

## À lire avant de travailler

- `docs/etat-projet.md` — **où en est le projet, prochaine étape, questions ouvertes.** En début de session.
- `docs/design/vision.md` — constitution du jeu, **source de vérité du design** (validée par Kevin le 2026-12-09).
- `docs/tech/socle.md` — architecture du code, sauvegarde, niveaux de graphismes, bot, CI.
- `docs/tech/equipe.md` — **l'équipe d'agents** (`.claude/agents/` : directeur artistique, metteur en scène, animateur, architecte) et la **critique croisée** : celui qui critique n'a jamais fabriqué, deux tours, désaccords portés à Kevin.
- `docs/tech/budget-s21.md` — budget de perf : S21 comme plancher, haut de gamme (S23 à S25) non bridé ; personnages en deux versions (`<id>_haut.glb` détaillé, `<id>.glb` allégé). **Produire en haute qualité, puis dégrader pour le S21.**
- `docs/tech/combat_actif.md` — combat actif au toucher : timings offensifs, défenses annoncées, bots et validation.
- `docs/tech/combat.md` — combat d'équipe : architecture, règles appliquées, interprétations [D], équilibrage.
- `docs/tech/chapitre1.md` — chapitre 1 jouable : étapes, combats, déblocages, Allégeance en silence.
- `docs/tech/chapitre3.md` — chapitre 3 (Sika) : héros joué, une équipe par héros (sauvegarde v6), voies ouvertes par les fragments.
- `docs/tech/chapitre5.md` — chapitre 5 (Hautes Savanes) : lots, huit lieux, portes, [D].
- `docs/tech/chapitre7.md` — chapitre 7 (Collines de fer) : lots, lieux, combats, étapes, province, [D].
- `docs/tech/chapitre8.md` — chapitre 8 (Forêt des Racines) : lots, dix lieux, Pénombre, portes, [D].
- `docs/tech/chapitre9.md` — chapitre 9 (Grand Fleuve) : lots, onze lieux, bestiaire, crue, [D].
- `docs/tech/chapitre10.md` — chapitre 10 (Hautes Terres) : lots, dix lieux, bestiaire, Feu de berger, seconde trahison, province, jour/nuit, [D].
- `docs/tech/chapitre11.md` — chapitre 11 (le gué) : lots, trois lieux, combat des jumeaux, Kouassi, [D].
- `docs/tech/chapitre14.md` — chapitre 14 (le siège) : armée, fin et être cher, bataille des couloirs, conseil, [D].
- `docs/tech/chapitre12.md` — chapitre 12 (rallier) : camp de l'Aube, voyage par la carte, bannières, quêtes, [D].
- `docs/tech/chapitre13.md` — chapitre 13 (la chambre scellée) : lots, infiltration à rebours, liées 10 à 14, drapeaux partagés.
- `docs/tech/chapitre14_palais.md` — fin du chapitre 14 (palais, duel contre Essomba, trois fins) : lots, duel en trois phases, raccord avec le siège, [D].
- `docs/tech/mise_en_scene.md` — mise en scène des dialogues en 3D : plan par réplique, champ-contrechamp, gros plans, postures et regards selon l'humeur.
- `docs/tech/cinematiques.md` — cinématiques en motion design (intro « la légende d'Ekondo ») : tableaux peints animés dans le moteur, données, règles de lisibilité, fabrication.
- `docs/tech/deux_d.md` — **Le Trône vacant 2D** (seconde appli, peint HD) : cartes peintes, récit partagé par [StoryHost], bot 2D, appli Android séparée.
- `docs/tech/premieres_minutes.md` — premières minutes : aides posées sur la commande pendant le prologue (seulement si le geste n'est pas fait), sceau de sauvegarde, [TutorialCoach].
- `docs/tech/faune.md` — faune ambiante des lieux en plein air : bêtes du bestiaire, oiseaux, insectes, poissons qui réagissent à Kamé ; données, perf, [D].
- `docs/tech/bestiaire.md` — bestiaire du menu du royaume : paliers, données, sauvegarde v8, faune aperçue, [D].
- `docs/tech/lexique.md` — lexique d'Ekondo, quatrième onglet des Chroniques : mots ouverts par le récit, données, [D].
- `docs/tech/manette.md` — manette reconnue sur Android, jamais exigée : disposition [D], parcours des écrans au focus, aides et icônes qui suivent l'appareil, bots à la manette.
- `docs/tech/photo.md` — mode photo (menu du royaume, 3D) : caméra libre bornée, filtres, flou, galerie Android, [D].
- `docs/tech/exploration.md` — le corps du héros en exploration : pieds droits, arrêt et demi-tour, compagnons qui suivent, gestes contextuels ; lots et [D].
- `docs/design/carte-royaume.md` — carte du royaume (validée) : régions, rives, routes ; données `data/monde/carte.json`.
- `docs/tech/decors-en-profondeur.md` — méthode de composition et de revue des décors en couches, réutilisable entre les scènes ; module `ForestLayers`, échecs et limites documentés.
- `docs/tech/lointain.md` — le lointain autour des lieux en plein air (voie C) : relief de région, anneaux, repère, panorama.
- `docs/tech/region.md` — régions continues sans écran noir : générateur, relief d'avance, volumes gris, règles.
- `docs/tech/vitrine_kelenga.md` — vitrine 3D : Kélenga au soir puis la salle du trône ; étapes, terrain usé, prairie, plaine.
- `docs/tech/ciel.md` — le ciel peint des lieux en plein air : une peinture par région et moment, accord avec la lumière, nuages qui dérivent, lune.
- `docs/tech/traces.md` — tracé des routes d'un lieu en plein air (voies, paliers, détours, hautes herbes, trouvailles) : méthode et outils.
- `docs/tech/lumiere.md` — lumière indirecte cuite (LightmapGI, `tools/cuire_lumiere.sh`) et matières en relief (`tools/assets/relief.py`).
- `docs/tech/decor_modele.md` — formes modelées des bâtisses (maisons, murets, rochers) : lumière cuite dans les sommets, boîtes cachées sous les cuissons, plan « relever le rendu ».
- `docs/tech/visage.md` — visages HD des héros vus de près (lot B3) : découpe, subdivision, texture 2048, repeinture recollée, budget.
- `docs/tech/coiffure.md` — coiffures HD des héros (suite de B3) : mèches modélisées sans crédit, crâne, matière, budget.
- `docs/tech/peaux.md` — charte de rendu des peaux noires : matériau, masque, palette d'Ekondo, planche des quatre ambiances en CI.
- `docs/tech/artisanat.md` — récolte, foyer et forge : données, règles [D], sauvegarde v5.
- `docs/tech/climat.md` — climat de chaque région (« Climats et milieux » v1, validé) : données, états de terrain en combat.
- `docs/droits/registre.md` — droits commerciaux de chaque outil et de chaque asset.
- `docs/droits/banques_libres.md` — banques d'objets 3D libres (CC0) : verdict par banque, sélection par région, chaîne `nature_quaternius.py`.
- `docs/tech/son_2d.md` — audit du son des lieux 2D (chapitres 12 à 14), sons à générer, fondus, contrôle des droits (`tools/check_droits.py`) ; fiche boutique : `docs/boutique.md`.
- `docs/tech/mixage.md` — passe de mixage mesurée : niveaux LUFS et crêtes, cibles par famille (`data/audio/mixage.json`), contrôle `tools/check_audio.py`.
- `docs/tech/traduction.md` — le jeu en français et en anglais : tables de traduction, règle, glossaire.
- Plan de production : https://claude.ai/artifact/4WoouoGjB6Djb9ap9ieSdG
- Images cibles : `docs/design/reference/` (la DA et la composition, jamais la vérité fonctionnelle).
- Dossier des systèmes v0 (validé) : https://claude.ai/artifact/MyLVCaz9Eqa1BHaJfzjfG6 — combat, progression, Allégeance ; chiffres [D] → `data/`.
- Bible UI/UX v0 (validée) : https://claude.ai/artifact/JfqrDPM4HtRhQFwaPdnPid — jetons dans `data/ui/tokens.json`, skill `ui-theme-trone`.

## Règles de travail

1. **Validation sur téléphone par lot** (Galaxy S24, ou S21 s'il n'est pas là) : les tâches
   liées s'enchaînent, puis une seule validation de Kevin à la fin du lot. Exception : la
   **sauvegarde** (tout ce qui peut perdre une partie) est validée **seule**. Jamais trois systèmes à la fois.
2. Une tâche n'est finie que si : l'import est sans erreur, les tests liés passent
   (`tools/test.sh -f <motif>`), et **avant chaque fusion la CI GitHub est verte** (contrôles,
   tests GUT, bot, APK). Si c'est visible : une capture relue, jointe à la PR. **Avant toute livraison sur téléphone** (décision de Kevin du 2026-12-14) : contours blancs vérifiés sur toutes les planches 2D (`test_planches_contours.gd`) et un combat de nuit relu à l'œil.
3. **Chaque bug trouvé devient un test**, dans le même commit que le correctif.
4. **Sur téléphone, on valide le fonctionnel** (ça marche, c'est lisible, c'est bien placé). Une
   remarque de rendu hors du lot va dans `docs/etat-projet.md` (« Reportés »).
5. **Petites questions → valeur par défaut [D]** (durées, positions, tailles, couleurs), notée dans
   le commit et `docs/etat-projet.md`. Seules les vraies décisions de game design bloquent.
6. **`docs/etat-projet.md` est mis à jour dans le même commit que chaque tâche terminée** et reste
   **court** : on remplace ce qui change, on n'empile pas.
7. Données (personnages, techniques, objets, lieux, dialogues, réglages) = `data/`, jamais en dur.
8. Logique pure (`core/`) séparée de la présentation (`game/`) : testable sans écran.
9. **Aucun fichier de code au-delà de 400 lignes** (`tools/check_size.py`, bloquant en CI).
10. **Une seule main artistique** : aucun dessin provisoire dans une version jouée par Kevin pour
    juger le rendu ; les volumes neutres du socle servent seulement à valider la technique.
11. **Droits** : un asset entre dans `assets/` seulement avec sa ligne dans
    `docs/droits/registre.md` ; sans droit commercial vérifié, il ne part pas dans la version vendue.
12. **Prix annoncé avant toute génération payante** (Runway, Higgsfield, Kling, ElevenLabs).
13. **Crédits Higgsfield réservés aux pièces uniques** (décision de Kevin du 2026-12-10) : le décor
    courant (murs, marches, rochers, clôtures, maisons simples) est bâti dans le moteur
    (`KitBuildings`, section `batisses`) ou sur le Mac, et habillé de textures Kling.
14. **Tout texte vu par le joueur existe en anglais** (docs/tech/traduction.md). On écrit le
    français dans `data/` (ou `I18n.t("…")` dans le code, jamais une chaîne affichée en dur), puis
    `python3 tools/i18n.py --maj` et on remplit les `""` de `data/i18n/en/` avec le glossaire, dans
    le même commit. La CI (`tools/i18n.py`) refuse un texte sans traduction, une traduction
    orpheline ou des `{jetons}` différents. Un nouveau `static var` qui garde des textes va dans
    `I18n.CACHES`.
15. **Environnement vivant (décision de Kevin du 2026-12-14)** : en 2D, chaque fois que c'est possible, le décor bouge (eau, flammes, brume, lucioles, feuillages, bannières), via `Ambience2D` et `data/deux_d/ambiances/<lieu>.json`. Un lieu neuf reçoit ses zones vivantes ; le contrôle avant livraison le vérifie.

## Décisions techniques

| Sujet | Valeur |
|---|---|
| Moteur | Godot **4.7.2**, 3D, rendu `mobile`, physique Jolt |
| Écran | paysage, 1920×1080 de référence, stretch `canvas_items`, aspect `expand` |
| Graphismes | trois niveaux `data/graphics/tiers.json` : **haut** (S24), **moyen** (S21), **bas** (téléphones plus anciens, hors cible) ; choix par modèle, modifiable par le joueur. **Cible minimale : Galaxy S21** (décision de Kevin du 2026-12-11 ; A53 et A17 ne sont plus des cibles) |
| Budget de perf | `data/perf/budget.json`, **mesuré sur le S21 au niveau moyen** ; vérifié sur la scène en CI et sur téléphone (`tools/profile_device.sh`) |
| Déplacement | libre au joystick (3D), caméra à la troisième personne tournée par le pouce droit |
| Sauvegarde | enveloppe versionnée + somme FNV-1a + migrations + copie de secours + écriture atomique ; sauvegarde à la mise en arrière-plan ; témoins `tests/fixtures/save/` |
| Tests | GUT 9.7 (`addons/gut`) ; bot `tools/bot.sh` |
| Version | `project.godot` = source unique (`tools/version.py`) ; code Android `MAJEUR×10000+MINEUR×100+CORRECTIF` |
| Package Android | `dev.kevin.tronevacant`, arm64, clé de débogage du dépôt (`tools/android/`) |
| Animations | Mixamo (squelette standard), décision de Kevin du 2026-12-09 |

## Arborescence

```
core/      logique pure : save/, state/, graphics/, perf/, movement/, bot/, boot/, world/, battle/, climate/, craft/, allegiance/
game/      nœuds : autoload/ (InputSetup, Graphics, Saves), boot/, world/, player/, ui/, bot/, debug/, battle/, camp/
data/      graphics/, perf/, lieux/, bot/, debug_start/, player/, input/, ui/ (jetons), battle/, climat/, artisanat/, provinces/, allegeance/
tests/     unit/, integration/, helpers/, fixtures/save/
tools/     test.sh, bot.sh, build_android.sh, profile_device.sh, check_*.py, version.py, ci/, capture/
docs/      etat-projet.md, design/ (vision, références), tech/, droits/
```

## Commandes

```bash
godot --headless --path . --import          # réimport, détection des erreurs de scripts
tools/test.sh                               # suite complète (avant une PR)
tools/test.sh -f save,bot                   # tests ciblés pendant une tâche
tools/bot.sh                                # le bot joue la salle du trône, sauvegarde et relit
tools/bot.sh salle_du_trone_combat --depart=salle_du_trone_combat   # la nef avec ses gardes : combat sur place
tools/bot.sh chapitre1 --depart=chapitre1   # le bot joue tout le chapitre 1
tools/bot.sh chapitre5_justice --depart=chapitre5_justice   # le chapitre 5 entier (aussi chapitre5_pardon)
tools/bot.sh chapitre7 --depart=chapitre7   # le bot joue tout le chapitre 7 (BOT_TIMEOUT=600)
tools/bot.sh chapitre7_fourneau --depart=chapitre7_fourneau   # voie du Fourneau éteint (BOT_TIMEOUT=400)
tools/bot.sh chapitre9 --depart=chapitre9_briser   # tout le chapitre 9, Briser la chaîne (aussi chapitre9_racheter ; BOT_TIMEOUT=1200)
tools/bot.sh chapitre10 --depart=chapitre10_hospitalite   # tout le chapitre 10, l'Hospitalité (aussi chapitre10_renvoi ; BOT_TIMEOUT=1700)
tools/bot.sh chapitre11 --depart=chapitre11   # le bot joue tout le chapitre 11 (BOT_TIMEOUT=1200)
tools/bot.sh chapitre12 --depart=chapitre12   # tout le chapitre 12 (BOT_TIMEOUT=1200)
tools/bot.sh chapitre12_rallier --depart=chapitre12_rallier   # chapitre 12 : secondes chances, peurs, frères, compagnons
tools/bot.sh chapitre13 --depart=chapitre13   # tout le chapitre 13 (BOT_TIMEOUT=600)
tools/bot.sh chapitre14 --depart=chapitre14   # chapitre 14 : conseil, plaine, brèche (aussi chapitre14_couronnement, chapitre14_exil ; BOT_TIMEOUT=900)
tools/bot.sh chapitre14_palais --depart=chapitre14_palais   # palais, duel, fin du prix fort (aussi _couronnement, _exil ; BOT_TIMEOUT=1500)
tools/cuire_lumiere.sh salle_du_trone [deuil]   # cuit la lumière indirecte d'un lieu (à relancer si son architecture change)
tools/bot.sh banc_foyer --depart=banc_foyer   # récolte, foyer et forge
tools/bot_combat.sh essai_gardes            # le bot joue une rencontre entière (combat)
tools/bot.sh salle_du_trone --manette       # le même parcours, événements de manette seulement
tools/bot_combat.sh essai_gardes manette    # un combat joué à la manette, comme par une personne
tools/bot2d.sh prologue        # Trône vacant 2D : le bot joue le parcours (data/deux_d/bot/)
godot --headless --path . -s tools/sim/sim_combat.gd -- --combats=300   # équilibrage des rencontres
godot --headless --path . -s tools/sim/sim_fins.gd   # répartition des trois fins (seuils de l'armée)
python3 tools/check_size.py && python3 tools/check_data.py && python3 tools/check_budget.py
python3 tools/check_audio.py                # mixage : sons dans leur plage, crête ≤ -1 dBTP
python3 tools/audio/mesure_niveaux.py       # remesure les sons changés (ffmpeg) ; --corriger : règle les volume_db
python3 tools/i18n.py                       # traductions complètes (CI) ; --maj : ajoute les "" à remplir
tools/build_android.sh                      # APK debug → build/trone-vacant-debug.apk
tools/profile_device.sh --graphismes moyen  # mesure de perf sur le téléphone branché
tools/version.py show|check|set X.Y.Z       # version unique
godot --path . -s tools/capture/capture.gd -- --depart=salle_du_trone --graphismes=haut  # capture
```

Options de lancement du jeu : `--depart=<lieu>`, `--bot=<parcours>`, `--graphismes=<niveau>`,
`--mesure-perf=<secondes>`, `--manette` (avec `--bot`), `--climat=<région>:<moment>` (seul : banc d'essai du climat), `--langue=en`, `--combat=<rencontre>` (`--depart=salle_du_trone_combat` : combat sur place) (après `--`, ou dans `user://lancement.txt` sur un APK debug).

## Gestion des sessions

- **Une session neuve par lot**, qui repart de ce fichier, de `docs/etat-projet.md` et du plan du lot.
- **Avant de rendre la main** : `docs/etat-projet.md` à jour, tout commité et poussé, PR ouverte
  ou fusionnée (CI verte), puis proposer à Kevin le prompt de reprise.
- **Deux jalons en parallèle au plus**, sur des parties qui ne se touchent pas, chacun dans sa branche.
- **Modèle** : Opus pour toutes les sessions et les sous-agents ; pas de Fable pour le moment.
- **Fusion** : Kevin autorise la fusion de toute PR dès que sa CI est verte.
- Agents en parallèle : chacun dans sa copie ; n'arrêter que ses propres processus (par PID).
