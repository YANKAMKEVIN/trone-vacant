# Premières minutes de la 2D : audit, corrections et preuves (18/12/2026)

Séquence visée : exploration, rencontre, dialogue, premier combat, retour à l'exploration (prologue,
appartements de l'Aube, couloir des servantes, jardins du fleuve, forêt). Rendus natifs sous Xvfb,
sans son et sans téléphone : `tools/capture_premieres_minutes_2d.sh`, lancé par le workflow CI
(`workflow_dispatch`, `premieres_minutes=true`). Les images « avant » viennent du code de `main`
avec le même outil de capture ; les images « après », de cette branche.

## Défauts relevés, corrections, preuves

| Défaut vu | Correction | Preuve |
|---|---|---|
| Regard des gardes en aplat opaque aux arêtes dures, qui barre la forêt | éventail fondu, franc au pied du garde (`VisionFan2D`) | [forêt](premieres-minutes-2d/08b_foret_regard.jpg) |
| Le combat s'ouvre par un rideau sans prévenir | temps d'alerte : « ! » sur chaque garde et regard allumé, 0,55 s (0,3 s en mouvements réduits), avant le rideau (`AlertMark2D`) | [alerte](premieres-minutes-2d/06b_jardins_alerte.jpg) |
| Gardes battus qui disparaissent d'un coup au retour | fondu de 0,5 s (instantané en mouvements réduits) | test `test_beaten_guards_fade_out_instead_of_vanishing` |
| Kamé vu en discrétion : saut de caméra au départ | retour sous le rideau d'encre (immédiat sans écran, pour les bots et les tests) | test `test_seen_while_sneaking_goes_back_behind_the_ink_curtain` |
| Texte des dialogues à vitesse fixe, sans respiration | pauses après les fins de phrase (0,2 s) et les virgules (0,08 s) | `tests/unit/test_typewriter_rythme.gd` |
| Couloir des servantes : rideaux figés, brasero sur sa caisse sans flamme animée | quatre rideaux qui respirent, flamme du brasero | [couloir](premieres-minutes-2d/05_couloir_servantes.jpg) |

## Vérifié et laissé tel quel

Dialogue : le panneau, les portraits (entrée en fondu et glissement) et le titre de lieu fonctionnent déjà.
Déplacements : `test_acces_2d` (3 tests) passe en local : chaque déclencheur et poste des six lieux est
atteint depuis le départ. Le script rapide `tools/art/verifie_acces.py`, plus strict (20 px), signale
dans les appartements de l'Aube le coffre, le lit et le rideau (meubles à toucher, atteints par leur rayon
d'action dans le vrai test) ; aucun passage bloqué n'a été vu. Les indications d'interaction n'ont pas
été retouchées.
Combat : règles, équilibres et fichiers de combat partagés non touchés.

## Limites restantes

- Les gardes d'exploration viennent encore du rendu 3D (peau plus lisse que Kamé) ; les repeindre
  d'après leurs poses de combat demande de la génération d'images, hors de cette PR.
- Le temps d'alerte et le retour sous rideau sont testés par la suite, mais leur rythme réel
  (durées en secondes) reste à juger en jouant sur appareil.
- Les autres lieux du prologue (grande cour, salle du trône) n'ont pas reçu de nouvelle vie de décor.
