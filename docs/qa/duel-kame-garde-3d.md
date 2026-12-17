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

Local uniquement headless / audio Dummy : **25 tests /816 assertions** pour garde,
attaques, raccords, cadrage, approche, cadence et murs réussis. Contrôle supplémentaire
des origines des deux pieds sur deux boucles : **1 test /30 assertions**, dérives
**0,019 et 0,010 mm** (ce ne sont pas des mesures de semelles ou d'intrusion du manche).
Cibles basses et limites du lieu : **2 tests /21 assertions** réussis.
La prise réelle reste à **1,04 mm à ×1 /0,39 mm à ×2**, seuil de 5 mm conservé.
Réglages [D] dans les données : entrée sans fondu supplémentaire, sortie sur 60 ms,
contact doré `e6c58e`. Les animations procédurales gardent leurs fondus usuels.

La CI précédente a décelé un cache technique 2D oublié dans le classement des traductions :
corrigé ; **11 tests /193 assertions** réussis. Données, taille et budget vérifiés.
Le banc compile avec les autoloads du jeu ; trois tests Python rejettent notamment
une action refusée ou des dégâts sans réaction corporelle.

Le banc complet isole deux combattants dans la vraie cour (pas une preuve de campagne).
Huit secondes d'attente, deux estocs encadrant une riposte, retours complets, HUD du jeu.
Les combattants actifs sont désignés avant chaque décision ; les règles appliquent
réellement les dégâts et `BattleScene.show_impact` affiche les conséquences du jeu,
chute et secousse comprises. La victoire finale est exigée par le vérificateur.
Exécution headless à 30 Hz : **36,28 s**, même corps sur les trois actions,
excursion de buste **17,24 mm**, dérive finale des trois racines **0 m**.
Dégâts réels **79 /58 /82**, deux réactions de buste d'environ **12°**, puis chute.
Le vérificateur exige aussi les images de l'approche, du contact, du recul et du retour,
une image non noire et un MP4 sans piste audio. La cadence est imposée, ce n'est pas
une mesure de fluidité du jeu.

## Revue native

Rendu Xvfb distant / audio Dummy et film sans piste audio : en attente.
Ne pas considérer la qualité visuelle finale comme validée sur les seuls contrôles headless.
Le pagne, les doigts, la prise source et les futurs transferts artistiques restent hors de ce lot.
