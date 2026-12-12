# Entraînement, déséquilibre et capitaine (11 décembre 2026)

Complément du 12 décembre : [contacts synchronisés et coaching](ressenti_combat.md).

Chantier demandé par Kevin, sur la branche Codex rebasée sur `main` (`174f8e3`). Pas de fusion
ni de validation sur téléphone dans ce lot. Les réglages proposent quatre onglets : Jeu, Son,
Affichage, Accessibilité. Jeu → S’entraîner ouvre l’arène depuis le titre ou le menu en pause.

## Exercices sans conséquence

`PracticeScreen` possède son propre `SubViewport` et monde 3D, avec traitement même en pause.
Le rendu 3D du monde couvert est suspendu, puis restauré à la fermeture de l’arène.
`PracticeCatalog` copie les données ; il ne prend aucune référence au sac ou à l’équipe de la
partie. La scène n’a pas de `party`, ne donne pas d’expérience et n’affiche pas le bilan normal.
Recommencer remplace le monde ; quitter rend la main au menu sans lever sa pause.

- Attaque : garde immobile, choix des actions et vrais timings offensifs.
- Parade / esquive : les alliés défendent automatiquement ; le garde frappe en boucle.
- Saut : vrai coup au sol, seule la touche SAUTER protège.
- Capitaine : combat libre en trois gardes, avec le même moteur de combat que le récit.

Les exercices défensifs enregistrent les vrais jugements ; l’écran compte les réactions
réussies. Auto est remplacé par Au toucher dans l’exercice seulement, sans écrire les réglages.
PV, force, sac et textes des exercices : `data/battle/pratique.json` ([D]). Aucun nouvel asset.

## Déséquilibre et Allégeance

`BattleMomentum` est un état propre au combat, sans champ de sauvegarde. Activé par
`BattleScene.create`, puis configuré avec une copie des drapeaux dans `EncounterField`.
La simulation pure historique reste sans ce module activé ; les nouveaux tests l’activent
explicitement, y compris pour le rejeu des décisions.

Valeurs [D] dans `data/battle/elan.json` : jauge de 100, +10 pour un coup allié qui enlève des
PV, +25 sur une faiblesse, +25 après une séquence de parades parfaites. À 100, OUVERTURE : le
prochain coup direct allié fait ×1,30, consomme la jauge et recommence à la remplir. Pas de
remplissage par dégâts absorbés, dégâts périodiques ou soutien, ni sur un ennemi mort.

Un compagnon actif et debout, dont le drapeau d’Allégeance vaut au moins 40 [D], peut intervenir :
- réduire de moitié un coup ennemi fatal au héros, une fois par compagnon et par combat ;
- après une séquence parfaite du héros, donner 10 Énergie au héros et à lui-même pour préparer
  une attaque liée, une fois par compagnon et par combat.

La réduction peut rester fatale face à un coup trop puissant. Ni loyauté ni ressource de la
partie ne change à cause du module. Aucun pourcentage de loyauté n’est affiché.

## Ennemi de référence et lisibilité

Le capitaine d’Essomba reçoit deux changements de garde si son profil n’a pas déjà ses phases :
sous 65 % des PV, Taillade à deux temps ; sous 30 %, Crochet du Traqueur (coup, feinte, coup).
La liste de techniques et le cycle changent réellement ; pas seulement l’annonce. Le même
capitaine existe dans l’exercice. Les autres boss et leurs scripts/planchers restent intacts.

Les défenses annoncent coup, enchaînement, feinte ou balayage, en plus de la place dans la
séquence. Gestes et bruitages existants sont conservés. Pendant une réaction, frise et vitesse
s’effacent, les plaques s’atténuent. Plaques dans les limites de l’écran, filet turquoise sur la
cible choisie, commandes sobres et chiffres détourés. Les réglages gardent leurs commandes et
le bot révèle leur onglet avant de les chercher.

Un défaut visible au démarrage a été corrigé : les rampes de feu et de brume remplaçaient
l’alpha minuscule du préchauffage, provoquant un gros éclair. Le préchauffage atténue maintenant
une copie des rampes ; les effets du vrai combat sont inchangés.

## Vérification

Tests purs : `test_battle_momentum`, `test_practice_catalog`, `test_plate_layout`.
Tests jouables : `test_practice_screen` (pause, recommencer, vrais touchers, partie inchangée),
`test_settings_layout` (FR/EN, 1920/2340), suites attaque/défense et mise en scène.
Captures reproductibles : `tools/capture/capture_pratique.gd`.
Les captures sur Mac ne certifient ni les timings ressentis ni la performance sur téléphone.

Captures de revue (rendu mobile Metal sur Mac, référence 2340×1080) :

![Exercices](captures/pratique_exercices.png)
![Capitaine et commandes](captures/pratique_capitaine.png)
![Réaction défensive](captures/combat_reaction.png)
![Réglages en onglets](captures/reglages_jeu.png)

Les sorties Godot gardent des avertissements de ressources/orphelins à la fermeture, déjà
présents dans le socle ; ce lot ne prétend pas résoudre toutes les fuites du projet.
