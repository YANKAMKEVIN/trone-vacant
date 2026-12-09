# État du projet

_Mis à jour le 2026-12-09._

## Où on en est

**Phase 1, jalon A — socle technique : en revue.** Dépôt, CI bloquante (contrôles, tests GUT,
bot, APK), sauvegarde v1, trois niveaux de graphismes, budget de perf, bot squelette dans une
salle du trône en volumes neutres, registre des droits. Détail : `docs/tech/socle.md`.

En parallèle, **jalon B — conception** (autre fil) : `docs/design/vision.md` v1 et bible UI/UX v0
validées (jetons dans `data/ui/tokens.json`, skill `ui-theme-trone`) ; dossier des systèmes v0
validé le 9 décembre (https://claude.ai/artifact/MyLVCaz9Eqa1BHaJfzjfG6) : sa section « Données
et tests » guide la phase 2, ses chiffres [D] iront dans `data/`.

## Prochaine étape

1. Kevin installe l'APK de la CI et valide **la sauvegarde seule** (porte de la phase 1) :
   marcher, quitter par le bouton accueil, relancer → même position ; installer un APK plus
   récent par-dessus → la partie reste.
2. Mesurer la perf sur l'A53 au niveau moyen (`tools/profile_device.sh --graphismes moyen`),
   puis sur le S24 et l'A17, et ajuster `data/graphics/tiers.json`.
3. Phase 2 (tranche verticale), le dossier des systèmes étant validé : modèle de Kamé et
   animations Mixamo, salle du trône modelée d'après `DA_TRONE_ROYAL`.

## Questions ouvertes pour Kevin

- **Tripo** : `KAME_3D.glb` vient-il d'une formule payante ? Sinon il ne peut pas être vendu
  (`docs/droits/registre.md`, question 1).
- **ElevenLabs** : la musique doit être générée sur une formule payante (Starter ou plus).
- **Dépôt public** : à passer en public pour que la CI soit gratuite (décision du 9 décembre).

## Valeurs par défaut [D] du jalon A

Réglages des trois niveaux et du budget (`data/graphics/`, `data/perf/`) ; vitesses de marche
2,0 m/s et de course 4,8 m/s, course quand le joystick est poussé au bout (`data/player/motor.json`) ;
caméra à 6,5 m, inclinée de 28°, champ de 55° ; Android inconnu → niveau moyen ; un seul
emplacement de sauvegarde ; APK ≤ 150 Mo ; package `dev.kevin.tronevacant`.

## Reportés (rendu)

- Le trône doré paraît vert sous les braseros turquoise (volumes neutres, sans importance avant la phase 2).
