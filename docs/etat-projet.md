# État du projet

_Mis à jour le 2026-12-09._

## Où on en est

**Phase 1, jalon A — socle technique : fusionné le 9 décembre (PR 1), CI verte, APK de 27 Mo.** Dépôt, CI bloquante (contrôles, tests GUT,
bot, APK), sauvegarde v1, trois niveaux de graphismes, budget de perf, bot squelette dans une
salle du trône en volumes neutres, registre des droits. Détail : `docs/tech/socle.md`.
**Sauvegarde validée par Kevin sur le S24 le 9 décembre** (porte de la phase 1) : on relance et on
retrouve sa position, et la partie reste quand on installe un APK par-dessus. Le joystick, qui ne
réagissait pas sur téléphone, a été corrigé au passage (PR 6).

En parallèle, **jalon B — conception** (autre fil) : `docs/design/vision.md` v1 et bible UI/UX v0
validées (jetons dans `data/ui/tokens.json`, skill `ui-theme-trone`) ; dossier des systèmes v0
validé le 9 décembre (https://claude.ai/artifact/MyLVCaz9Eqa1BHaJfzjfG6) : sa section « Données
et tests » guide la phase 2, ses chiffres [D] iront dans `data/`.

**Phase 2, tranche verticale — lot 1 « Kamé animé » (PR en cours).** Kamé remplace la capsule :
modèle Runway rigué par Mixamo (`assets/personnages/kame/kame.glb`, 1,35 m), repos, marche et
course mélangés selon la vitesse réelle, phase de pas commune réglée sur la distance parcourue
(pieds posés immobiles, vérifié par `test_kame_model`), inclinaison dans les virages, caméra et
lumière de personnage en données (`data/player/locomotion.json`, `camera.json`).

## Prochaine étape

1. Mesurer la perf sur l'A53 au niveau moyen (`tools/profile_device.sh --graphismes moyen`),
   puis sur le S24 et l'A17, et ajuster `data/graphics/tiers.json`.
2. Kevin valide Kamé sur le S24 (marche lente, marche, course, virages ; pieds qui ne glissent
   pas), avec le lot « joystick et éclairage » de l'autre fil.
3. Lot 2 : salle du trône modelée d'après `DA_TRONE_ROYAL` (trône à têtes de lions, colonnes à
   glyphes, braseros, bannières, tapis) ; mode de production des décors à décider par Kevin.

## Questions ouvertes pour Kevin

- **ElevenLabs** : la musique doit être générée sur une formule payante (Starter ou plus).

## Valeurs par défaut [D] du jalon A

Réglages des trois niveaux et du budget (`data/graphics/`, `data/perf/`) ; vitesses de marche
2,0 m/s et de course 4,8 m/s, course quand le joystick est poussé au bout (`data/player/motor.json`) ;
caméra à 6,5 m, inclinée de 28°, champ de 55° ; Android inconnu → niveau moyen ; un seul
emplacement de sauvegarde ; APK ≤ 150 Mo ; package `dev.kevin.tronevacant`.

## Valeurs par défaut [D] du lot « Kamé animé »

Vitesses = vitesses naturelles des animations : marche 1,2 m/s, course 3,73 m/s (foulées mesurées
par `tools/assets/mesurer_foulees.gd`) ; seuils de mélange de la démo ; inclinaison 12° au plus ;
caméra à 6 m, 28°, champ 42°, visée à 1 m ; lumière de personnage 0,6 ; capsule 1,35 × 0,25 m.

## Reportés (rendu)

- La tenue du modèle 3D (tunique bleue) ne suit pas encore `DA_KAME` (prince en violet et or,
  brassards, demi-clé) : modèle de démo à refaire avant le jeu (registre des droits).

- Le trône doré paraît vert sous les braseros turquoise (volumes neutres, sans importance avant la phase 2).
- Salle éclaircie le 9 décembre après le premier essai sur S24 (ambiance [D] : 51626e × 1,5, exposition 1,3, torches 6,0 sur 13 m) ; le vrai éclairage viendra avec la salle modelée.
