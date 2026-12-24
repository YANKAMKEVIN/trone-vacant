# Programme combat et beauté — 90 points

Autorisé par Kevin le 18 décembre 2026. Objectif principal : réaliser les 90 points,
par lots vérifiés, jusqu'à demande d'arrêt. Même branche `codex/cour-ekondo-3d`,
commits distincts, sans fusion. Tests locaux headless/Dummy ; captures natives
distantes sans son. Pas de validation sur téléphone demandée.

## Référence et méthode

Référence : enregistrement de 72,96 s du combat contre Renoir, fourni par Kevin.
Copie de travail hors des assets : `references/combat/expedition33-renoir-reference.mov`
dans l'espace de travail parent. Analyse : repères 0–72 s à 1 image/s ; passages
13–17, 49–54 et 64–67 s à 3 images/s. Aucun son. Ce n'est pas une analyse de
toutes les images sources à 120 Hz. L'extrait ne montre pas le menu complet
de sélection des techniques. Aucun contenu de cette référence n'entre dans le jeu.

Direction : finesse, élégance, profondeur, lumière et pouvoirs reconnaissables.
Conserver Ekondo : pierre/bois/laiton, technologie ancienne turquoise/or,
3D stylisée peinte ; ne pas reproduire les personnages ou décors de la référence.

`[ ]` signifie restant à démontrer au niveau attendu, même si une base existe.
Un point global n'est pas terminé parce qu'un seul pilote le satisfait.
Une livraison comprend : périmètre, code/données, tests liés et preuve relue
pour les changements visibles. Les réglages de présentation sont [D] ; les règles
de progression, coûts et conséquences narratives restent explicites dans les données.

## Ordre de fabrication

1. Achever le duel adulte existant : caméra de récupération, UI aérée, film combiné.
2. Identifier les familles et distances de toutes les techniques existantes ; pilotes
   lance à projection/contact, sans changer silencieusement les dégâts ou déblocages.
3. Chorégraphie complète, effets fins, caméras et défenses des pilotes.
4. Harmoniser la cour, lumière et matières avec les personnages ; réutiliser les outils.
5. Décliner aux armes/personnages/ennemis, groupes et progression documentée.
6. Transitions narratives, déclinaison 2D et contrôles de durée/performance sans téléphone.

## État des pilotes au 18 décembre — ne vaut pas clôture des points globaux

| Pilote | Démontré | Encore ouvert |
|---|---|---|
| Lance adulte, trois contacts | Prises, bonds, récupération, caméras distinctes et contacts fins relus | Déclinaison autres ennemis/âges/groupes |
| Trait du père | Préparation au fer, aiguille depuis la pointe, contact fin, film relu | Progression visuelle et variantes de contexte |
| Cercle de lance | Éventail, quatre vrais trajets, un coût/contact, film relu | Autres groupes et configurations |
| Garde lointaine | Corps/poussées, deux rangs couverts, front géométriquement régulier | Front au contact et extinction relus ; autres contextes/progression à décliner |
| Sabre, Frapper | Deux coupes/timings réels, UI aérée relue | Masquage corrigé (film 19/12) ; lame du coup 1 et bras gauche du coup 2 à reprendre |
| Masse, trois gestes | Prises120Hz, contacts, coûts, six actions×1/×2, cadrages | Fer sombre et mat (20/12), poids lisible hors éclat de réussite ; Frapper penché dans le coup (gain modeste, bras encore tendu), puis effets |
| Serment du ciel | Prototype isolé, phases complètes et raccords de garde relus | Intégration de campagne et progression non décidées |

Les armes jouables du lot actuel sont **lance, sabre et masse**. La hache citée au point04
reste une proposition ; elle n'est pas ajoutée au catalogue par ce programme.
Les preuves et leurs sources exactes sont dans [le journal QA](../qa/duel-adulte-journee-3d.md).

## Attaques et pouvoirs

- [ ] 01. Déplacement choisi par technique : sur place, projection ou contact. _(classement de 223 techniques verrouillé par `test_presentation_distances.gd` : exceptions documentées `remous`, `semer_pieges` ; reste la revue visuelle de chaque famille)_
- [ ] 02. Prolongements surnaturels de la lance.
- [ ] 03. Bonds réservés aux attaques de contact appropriées. _(test : tout bond est de contact ; reste à relire visuellement)_
- [ ] 04. Langage distinct pour lance, hache et épée.
- [ ] 05. Projectile, vague, frappe verticale, explosion, invocation et aérien.
- [ ] 06. Préparations identifiables par leur silhouette. _(masse : Frapper latéral, Fracas au-dessus de la tête, Tambour bas, lues le 20/12 ; sabre : lame levée lisible ; lance relue le 21/12 : distincte seulement au dernier instant en plan large, préparations presque identiques avant ; reste le plan large du sabre, les projections et incantations)_
- [ ] 07. Évolution visuelle des techniques avec le niveau.
- [ ] 08. Ultimes en phases complètes.
- [ ] 09. Origines et symboles des pouvoirs cohérents avec Ekondo.

## Animation

- [ ] 10. Appuis et transferts de poids.
- [ ] 11. Engagement du corps entier.
- [ ] 12. Rythmes préparation/accélération/récupération.
- [ ] 13. Poses intermédiaires et trajectoires.
- [ ] 14. Réceptions avec absorption et stabilisation.
- [ ] 15. Continuation après contact et mouvements secondaires.
- [ ] 16. Gardes vivantes propres aux personnages. _(duels adultes : quatre gardes respirantes et distinctes, lance, sabre, masse et garde d'Essomba, verrouillées par `test_living_guards.gd` ; les autres personnages attendent leur modèle adulte)_
- [ ] 17. Regards orientés vers la cible/menace. _(BattleGaze, 21/12 ; à relire en film)_
- [ ] 18. Réactions selon direction, hauteur et force.
- [ ] 19. Réactions adaptées à la nature de l'ennemi. _(bêtes : recul à leur mesure, BeastHitReaction, 21/12 ; à relire en film)_
- [ ] 20. Retours sans glissement ni rupture.

## Caméra

- [ ] 21. Cadrage par phase du geste.
- [ ] 22. Signatures par famille d'attaque. _(neuf plans de pilotes tous distincts, verrouillés par `test_camera_signatures.gd` ; reste la revue visuelle des autres familles)_
- [ ] 23. Contre-plongées pour élévations/pouvoirs célestes. _(plan « ciel » pour la foudre, 21/12 ; à relire en film)_
- [ ] 24. Plongées pour chutes/zones. _(plan « chute » sur le dernier ennemi qui tombe, 21/12 ; à relire en film)_
- [ ] 25. Attaquant et cible lisibles au contact.
- [ ] 26. Origine et destination des projections lisibles.
- [ ] 27. Transitions fluides et coupes choisies.
- [ ] 28. Secousses/flou/déformations dosés.
- [ ] 29. Défense cadrée avec appuis et menace visibles. _(anneau de menace sous l'allié visé, BattleThreatRing, 21/12 ; à relire en film)_
- [ ] 30. Cadrages de groupes. _(plan « zone » dès deux cibles, 21/12 ; à relire en film)_

## Effets

- [ ] 31. Contours et formes effilés, filaments et fragments.
- [ ] 32. Traînées sur la vraie trajectoire d'arme.
- [ ] 33. Préparation, trajet et impact distincts.
- [ ] 34. Matière propre à chaque pouvoir.
- [ ] 35. Palette limitée par technique.
- [ ] 36. Lumière locale temporaire.
- [ ] 37. Réaction du sol. _(traces au sol, FxResidue, 21/12 ; à relire en film)_
- [ ] 38. Résidus et extinction progressive. _(FxResidue, 21/12 ; à relire en film)_
- [ ] 39. Silhouettes préservées sous les effets.
- [ ] 40. Hiérarchie entre technique courante et pouvoir supérieur. _(bandes de cinéma sur les attaques liées, BattleLetterbox, 21/12 ; à relire en film)_

## Défenses et ennemis

- [ ] 41. Préparations ennemies identifiables. _(lecture de l'arme + anneau de menace au sol, 21/12 ; à relire en film)_
- [ ] 42. Enchaînements aux rythmes apprenables.
- [ ] 43. Parade, esquive et coup reçu distincts. _(trace propre à chaque défense, DefenseSignature, 21/12 ; à relire en film)_
- [ ] 44. Attaques d'équipe et réactions individuelles. _(réactions en vague, BattleHitStagger, 21/12 ; à relire en film)_
- [ ] 45. Invocations/structures changeant les priorités.
- [ ] 46. Phases et nouvelles configurations des boss.
- [ ] 47. Anticipation et respiration avant les impacts.
- [ ] 48. Présence des alliés hors tour. _(voisins qui resserrent leur garde, BattleAllyBrace, 21/12 ; à relire en film)_

## Environnements

- [ ] 49. Silhouette architecturale mémorable par arène.
- [ ] 50. Composition en profondeurs.
- [ ] 51. Grandeur par proportions et lointains.
- [ ] 52. Technologie intégrée aux matériaux et usages.
- [ ] 53. Références africaines précises et identité originale.
- [ ] 54. Surnaturel intégré au paysage.
- [ ] 55. Végétation composée en masses et respirations.
- [ ] 56. Matières enrichies et cohérentes.
- [ ] 57. Raccords au sol crédibles.
- [ ] 58. Atmosphère en profondeur.
- [ ] 59. Décor légèrement animé.
- [ ] 60. Aire de combat lisible.

## Lumière

- [ ] 61. Séparation personnages/fond.
- [ ] 62. Palette d'arène accordée aux pouvoirs.
- [ ] 63. Contrastes hiérarchisés.
- [ ] 64. Détails lisibles dans les ombres et sous les effets.
- [ ] 65. Points lumineux structurant le décor.
- [ ] 66. Beauté vérifiée sans effets.

## Interface

- [ ] 67. Panneaux allégés, filets et typographie hiérarchisée.
- [ ] 68. Menu d'attaque à droite adapté à la composition.
- [ ] 69. Centre dégagé pendant les animations. _(fiches et ordre des tours atténués pendant l'action, BattleHudPhase, 21/12 ; à relire en film)_
- [ ] 70. Fiches compactes et ressources lisibles.
- [ ] 71. Ordre des tours fin et acteur actif identifiable. _(anneau doré sous le héros actif, BattleActorMarker, 21/12 ; à relire en film)_
- [ ] 72. Explications contextuelles temporaires. _(première faiblesse, esquive, parade : une phrase puis rien, BattleTips, 21/12 ; à relire en film)_
- [ ] 73. Dégâts et notifications sans accumulation gênante. _(BattleFloatCap : 3 par combattant, 8 à l'écran, 21/12 ; à relire en film)_
- [ ] 74. Timings dans l'esthétique d'Ekondo.
- [ ] 75. Interface adaptée aux phases. _(BattleHudPhase : action / choix, 21/12 ; à relire en film)_
- [ ] 76. Lisibilité et cibles de sélection préservées.

## Transitions narratives

- [ ] 77. Entrée en combat propre à Trône vacant.
- [ ] 78. Apparition progressive de l'interface. _(BattleHudReveal, 21/12 ; à relire en film)_
- [ ] 79. Préparation des armes et gardes avant le premier tour. _(mise en garde en avançant à sa place, BattleOpeningGuard, 21/12 ; à relire en film)_
- [ ] 80. Réactions/répliques contextuelles.
- [ ] 81. Raccords combat/récit sans rupture visuelle.
- [ ] 82. Fins d'action et combat expressives. _(plan de fin victoire/défaite, BattleOutcomeShot, 21/12 ; à relire en film)_

## Production et vérification

- [ ] 83. Fiche artistique par attaque.
- [ ] 84. Validation des animations sans particules.
- [ ] 85. Revue dense des moments décisifs et vitesse normale.
- [ ] 86. Comparaisons dans des conditions identiques.
- [ ] 87. Décor/corps/caméra/effets/menu examinés ensemble.
- [ ] 88. Déclinaison des principes en 2D.
- [ ] 89. Performance et lisibilité sur la durée.
- [ ] 90. Combat de référence réutilisable comme standard.

## Lots et couverture du pilote

Aucune ligne ci-dessous ne clôt une case globale à elle seule. La preuve acceptée est
attachée à une source ; les changements ultérieurs demandent leur propre revue.

| Lot | Points principalement servis | État vérifiable |
|---|---|---|
| UI aérée |67–71,75–76|Deux vues natives6e0d19b4 relues ; FR/EN, quatre alliés et2D testés ; annonces/plaques1c6ca4bd relues ; listes adultes FR/EN0dcb5268 relues sur six vues, contrastef32061db accepté|
| Défense et retours |14,18,20,25,27,29,41,43,47|Témoinb1332c0e relu jusque chaque image13,7–14,7s ; lot textures/annonces1c6ca4bd relu,28échantillons cadrés|
| Garde et trois contacts |3,6,10–16,18,20,84|Trois clips, prises, appuis et réactions testés ; nouvelle garde et prise1c6ca4bd relues, détails encore perfectibles|
| Trait du père |1–2,6,12,26,31,33,35,39|Source1c6ca4bd : six PNG et4,27s relus, trait effilé accepté ; concentration55770087 relue ; essai e1812367 écarté ; contact f0de413d relu/native_v3, Cercle natif9b1abe5b relu :6PNG/4,63s, quatre vraies cibles|
| Serment du ciel |8,11–15,21,23–24,31,36–40|Prototypev5 relu ; raccord de vraie garde1c6ca4bd relu/native_v6, aucun déblocage canonique|
| Caméras distinctes |21–22,25,27|Trois plans de contact testés,22tests/4071assertions ; sixPNG et deux fenêtres6images/s source71d5ceab relues|
| Garde lointaine |1–2,6,12,26,30–35,39|Source92ae2d40 relue :6PNG/4,47s. Corps acceptés, front anguleux rejeté ; courbe peinte testée5/182, nouveau rendu requis|
| Frapper/sabre adulte |3–4,6,10–16,20–22,25|Deux coupes opposées liées et garde à une main,5tests/70assertions ; deux timings×1/×2, positions stables. Film ae82c799 en production|
| Inventaire et fabrication |83–87,90|223techniques,230cas moteur,12fiches prioritaires ;216tests/15440assertions consolidés|

Les essais rejetés et les empreintes des archives restent dans
[le bilan des preuves](../qa/duel-adulte-journee-3d.md).

Ordre suivant : corriger le contraste défensif, relire les nouvelles listes adultes, puis
achever Garde lointaine ; décliner sabre/masse puis Sika ; valider groupes,
composition de la cour et transitions ; étendre la2D et les contrôles de durée.
