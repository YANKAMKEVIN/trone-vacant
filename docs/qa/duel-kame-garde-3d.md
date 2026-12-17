# Duel Kamé–garde : garde vivante et lecture du contact

Branche `codex/kame-garde-approche`, PR #339, sans fusion. Lot A de Claude intégré
sans remplacer le maillage actif ; les lots B/C restent attendus.

## Comportement livré

- Garde Frapper de 3,20 s bouclée, sans image figée ni respiration accélérée au retrait.
- Estoc avec son anticipation originale, récupération entièrement attendue ; deux mains
  sur la lance pendant l'approche et le retour. Les autres prises restent distinctes.
- Duel à deux : caméra plus latérale et plus basse, pieds inclus dans le calcul du cadre.
  Les limites des salles et l'option de mouvements réduits restent appliquées.
- Frapper de Kamé : plan de contact propre et huit petits éclats dorés de 0,16 s,
  au lieu du grand trait blanc et de la gerbe qui masquaient le manche.
  Percée, Balayage, techniques magiques, adultes et cibles basses gardent leur présentation.

## Contrôles

Local uniquement headless / audio Dummy : 12 tests /679 assertions pour l'intégration,
puis 13 tests /111 assertions de cadrage, approche, cadence et murs réussis.
Raccord de sortie complété : garde masquée sur la pose commune pendant l'estoc,
respiration reprise à vitesse normale après récupération. Régression aux deux vitesses :
**1,04 mm à ×1 /0,39 mm à ×2**, un test /10 assertions réussi (limite 5 mm).
Contrôles de données, taille et budget réussis. Le banc compile avec les autoloads du jeu.

Le banc complet isole deux combattants dans la vraie cour (pas une preuve de campagne).
Huit secondes d'attente, deux estocs encadrant une riposte, retours complets, HUD du jeu.
Exécution headless à 30 Hz : **36,27 s**, même corps sur les trois actions,
excursion de buste **17,24 mm**, dérive finale des trois racines **0 m**.
La cadence du film est imposée, ce n'est pas une mesure de fluidité du jeu.

## Revue native

Rendu Xvfb distant / audio Dummy et film sans piste audio : en attente.
Ne pas considérer la qualité visuelle finale comme validée sur les seuls contrôles headless.
Le pagne, les doigts, la prise source et les futurs transferts artistiques restent hors de ce lot.
