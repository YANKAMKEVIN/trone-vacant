# Attaques signatures — premier pilote 3D

Direction validée par Kevin le 18 décembre : Expedition 33 reste la référence de qualité
pour le rythme et la sensation ; pouvoirs visibles et armes immédiatement reconnaissables.
Même branche, commits distincts, sans fusion. Tests sans fenêtre locale ni son.

## Ordre de travail

Le duel ordinaire a été relu. Finaliser uniquement le pilote de lance jusqu’aux quatre
critères ci-dessous, puis s’arrêter à la demande explicite de Kevin. Les autres familles
restent des propositions pour une reprise autorisée.
Le choix de l’arme doit changer le geste, le rythme et le rôle tactique, pas seulement la teinte.
Le critère visuel : masquer le menu et reconnaître l’arme, le geste et la force du contact.

## Pilote : Percée, imprégnation de foudre

Kamé seul, vraie lance et vrai squelette. Technique existante : coût 25 Énergie, puissance120,
ignore 30 % de Défense, variante de Commandement inchangée. Conditions d’accès du récit et
activation de l’imprégnation conservées. Pas de nouveau pouvoir donné au prologue.
La Foudre possède déjà sa traversée des Boucliers et une chance de Paralysie de 20 % avant
maîtrises : rendre cette menace lisible sans changer ces règles dans la passe artistique.
La Lance d’orage reste une attaque liée de Kamé et Sika, débloquée plus tard ; elle ne devient
pas une technique solo. La lire comme première proposition solo aurait contredit ses règles.

Constat de code : `BattleStaging.plan_for` ajoute actuellement la présentation de l’imprégnation
seulement à la catégorie `frapper`. Percée n’en reçoit pas l’habillage, même si les règles de
l’imprégnation restent traitées par la résolution. La correction devra avoir sa régression
et ne pas appliquer les effets de Kamé aux autres combattants ou aux soutiens.

Réglages de présentation [D] à contrôler en mouvement :
- préparation lisible, appuis abaissés et pointe tenue à deux mains ; charge concentrée sur
  le fer et le manche, d’abord contenue, sans écran blanc ni nuage masquant les doigts ;
- propulsion brève, trajectoire de lance linéaire et précise ; le geste conserve sa lisibilité
  physique, y compris sans les effets ;
- décharge brève au vrai contact, raccordée à la pointe et au corps de la cible, avec une
  silhouette de recul distincte ;
- récupération complète et retour à une garde prête, sans glissement ni téléportation.

Caméra basse gardant l’arme, les corps et les pieds ; rapprochement mesuré au contact.
Aucun bouleversement des timings actifs, de la résolution unique des dégâts ou des parades.
Respect des mouvements réduits et du niveau graphique. Aucun faux film hors du moteur.

Preuve attendue : Frapper ordinaire puis Percée imprégnée dans la même vraie cour, vrais
personnages et HUD, ×1 et contrôle ×2. Examiner anticipation, déplacement, contact et reprise.
Des étincelles supplémentaires seules ne suffisent pas à accepter le pilote.

## Familles suivantes proposées

- Épée/sabre : fluidité, coupes aux directions distinctes, enchaînement et riposte.
- Arme lourde : engagement, préparation plus massive, chute de poids et rupture de garde.
  La hache évoquée dans la discussion est une piste de cette famille, pas une nouvelle arme
  ajoutée implicitement à l’équipement canonique de Kamé (lance, sabre, masse).

Les noms « Percée du Souffle », « Danse des échos » et « Sentence de terre » de la discussion
restent des propositions ; aucun renommage, chiffre d’équilibrage ou déblocage nouveau n’est
considéré implémenté par ce document.
