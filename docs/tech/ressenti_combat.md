# Contact, rythme et apprentissage (12 décembre 2026)

Suite demandée par Kevin sur la branche Codex, sans fusion ni validation téléphone.
Le lot règle d'abord le combat actif et ses exercices ; les trois profils d'adversaire sont
proposés dans l'arène, sans changer l'équilibrage des rencontres du récit.

## Un contact par coup

Avant ce lot, `_action` attendait les jugements de toute la partition, puis jouait tous les
sons et effets d'impact. Une séquence pouvait donc sembler frapper après les touchers.
`BattleContact` joue maintenant les effets, le son et la réaction du corps à chaque contact,
avant d'attendre un éventuel toucher tardif. Le signal `impact_reached` expose cet instant pour
le banc de mesure. Le son générique des dégâts n'est pas rejoué en rafale au bilan final.
Les parades au toucher jouent leur son au jugement ; leur replay normal le joue une seule fois.
Les liées jouent leurs effets au temps d'impact de la cinématique, avant l'attente de jugement.

La résolution logique reste unique après tous les timings : mêmes bonus, mêmes dégâts,
mêmes décisions enregistrées. Les dégâts chiffrés restent donc groupés au bilan de l'action ;
les contacts visuels et sonores, eux, sont espacés. Auto conserve son fonctionnement sans
sollicitation offensive. Les mouvements réduits coupent les petites secousses ajoutées.

## Le cercle suit la mise en scène

Additionner des durées au départ ne suffit pas : la transition entre élan, déplacement,
feinte et projectile peut consommer ou ajouter une image. `impact_retimed` recale l'instant
prévu aux transitions physiques et aux temps de la liée. Au contact réel, le cercle se pose
sur son anneau avant toute attente de toucher tardif. Les fenêtres actualisent leur cercle
sans rouvrir l'entrée : le premier toucher reste le seul retenu. Le jugement utilise toujours
l'heure réelle du contact, avec les fenêtres et la compensation de latence existantes.

`test_battle_contact` mesure coups, feintes et projectiles aux vitesses ×1, ×1,5 et ×2,
avec un contrôle supplémentaire à 30 images/s. Le banc exige une dérive au plus égale à une
image observée (plancher de 50 ms, marge d’échantillonnage de 10 ms) et journalise les pauses
de la machine. Une image retardée sous charge ne doit pas être confondue avec un défaut de
synchronisation ; elle reste une limite de réactivité. Ce sont des mesures sur ordinateur, pas une certification
de latence tactile ou sonore d'un téléphone. Le même test vérifie que les effets et le son
existent avant chaque jugement, et que la résolution ne se répète pas.

## Conseiller et progresser pendant une séance

`ReactionFeedback` classe trop tôt, trop tard, absence de toucher et mauvaise réaction.
Un saut sur un coup normal, ou une parade sur un balayage, n'affiche jamais une réussite,
même si l'instant du toucher est parfait. Le combat et l'arène utilisent ces diagnostics.

`PracticeCoach` garde les résultats de la séance en mémoire. Cinq réactions correctes d'affilée
[D] donnent la mention ACQUIS et le bouton Exercice suivant. Une parade réussie dans l'exercice
Esquive ne compte pas comme un progrès d'esquive. Gagner en frappant sans réussir les timings
ne permet pas de contourner l'objectif de l'exercice Attaque. Les défis demandent une victoire.
Fermer l'arène efface ces mentions ; aucun PV, objet, point d'expérience ou drapeau n'est écrit.

Trois défis utilisent des copies des profils et assets existants :
- Rapide : deux frappes successives, vitesse 38 [D].
- Lourd : feinte puis coup lourd, vitesse 18 [D].
- À distance : projectile du porte-brandon, vitesse 30 [D].

Leur configuration est dans `data/battle/pratique.json`. Conseils, série de cinq, écart d'impact
et secousse de contact de 0,025 [D] : `data/battle/ressenti.json`. Tous les textes sont en FR/EN.
La grille d'exercices et les quatre commandes après acquisition tiennent à 1920 et 2340.
Passer immédiatement au suivant annule les délais appartenant à l'ancienne scène ; sa boucle
ne peut pas démarrer après son retrait de l'arbre.

## Vérification

Tests purs : `test_reaction_feedback`, `test_practice_catalog`.
Parcours et mesures : `test_battle_contact`, `test_practice_screen` et suites existantes
attaque, défense, mise en scène, santé, récit, menus, son et mouvements réduits.
`tools/capture/capture_pratique.gd` joue de vrais touchers, prend un conseil après un toucher
précoce, puis la mention acquise après cinq réussites. `--langue=en` produit les captures anglaises.
Aucun nouvel asset ni génération payante. Les avertissements d'orphelins/ressources du socle
restent un chantier distinct.

![Exercices](captures/pratique_exercices.png)
![Conseil après un toucher précoce](captures/pratique_conseil.png)
![Progression de séance](captures/pratique_acquis.png)

## Horloge du corps (12 décembre, branche Codex)

`KameModel.play_combat` applique le facteur de vitesse à une branche `AnimationNodeTimeScale`
placée sous le OneShot de combat. Sa durée rendue est aussi divisée par ce facteur ; les
branches de marche, d’exploration et de nage gardent leur horloge. La régression échantillonne
une animation de hanches sur le vrai squelette : même pose après 0,4 s / vitesse, à ×1/×1,5/×2.
Les 15 tests liés passent (91 assertions). Ce correctif n’ajoute aucun clip ni asset.

Les incantations ne jouent plus un clip pendant l’anticipation pour le relancer aussitôt au
contact. L’anticipation garde sa pose préparatoire ; `BattleGestures` lance ensuite le seul
clip d’incantation et rend son marqueur au directeur. La position et l’échelle accompagnent
ce temps, puis récupèrent. Sans clip, le mouvement court existant de 0,2 s reste le repli [D].
La prédiction des poses 2D utilise le même marqueur que leur lecture, sans lancer la pose.
Régression : phase du clip d’Alma au contact pour Soin/Foudre aux trois vitesses, lancement
unique, bilan unique et chemin automatique. Les 48 tests liés passent (3 525 assertions).

`BattleChoreography` recale les derniers gestes de contact de chaque corps avant le premier
impact d’une liée. La scène fournit les durées des vrais clips/poses disponibles. Les gestes
se terminent au même contact ; les sons, runes et plans préparatoires gardent leurs instants.
Si le contact arrive plus tard, la récupération qui suit se resserre uniquement quand elle
excéderait la limite de la scène (`cinematique_max` existant, 2 s [D]). Les clips gardent leur
vitesse ; aucune variante du catalogue ni règle de dégâts n’est modifiée.

`LinkedPlay` annonce la chronologie recalée et la lit sur une horloge absolue de tween,
plutôt que d’accumuler les retards de chaque attente. Le temps de jugement suspend cette
horloge, puis les effets de récupération reprennent. Un seul contact logique et un seul
bilan restent émis. Sans marqueur de clip, le geste procédural existant reste le repli.
Les 25 tests liés passent (3 443 assertions) : chronologies du catalogue bornées et intactes,
phase d’incantation du partenaire, estoc réellement porté et bilan unique à ×1/×1,5/×2.

### Fin réelle du mouvement (13 décembre)

La première suite globale a révélé une image de retard possible du tween d’estoc par rapport
à l’attente nominale. Les effets ne se contentent plus de cette durée : le contact attend
la fin réelle du tween de mouvement (ou le marqueur de l’incantation). L’horloge de la liée
est suspendue pendant cette attente, puis son cercle est recalé au contact avant le jugement.
Les sons et effets d’impact sont émis **après** cette attente. Une régression ralentit exprès
le tween d’estoc et observe la position du corps à la création des effets, ce qui évite de
valider seulement un signal placé après des effets déjà partis trop tôt.

## Validation finale du lot de synchronisation (13 décembre 2026)

- Suite complète finale : **1 692/1 692 tests**, **127 901 assertions**, 705,955 s.
- Contrôle limité à 30 images/s : 6 tests, 96 assertions, dont le mouvement retardé exprès.
- Bots du chapitre 1 et du palais : réussis ; contrôles taille, données, budget, personnages,
  traductions et version : réussis. Aucun nouveau clip ni asset de jeu.
- 54 images natives Metal : six techniques à ×1/×1,5/×2, trois instants chacune, sans HUD.
  Elles échantillonnent les gestes existants ; les marqueurs sont aussi contrôlés par les tests.
- APK reconstruit ; ZIP intègre, profil de test et override exclus. SHA-256 :
  `f1da10539d6a903adbc69938a215989ea994f9c60941ae1b21e5d8c8ec8c4896`.
- Les avertissements de ressources et orphelins à la fermeture de Godot subsistent.
  Aucune fusion ni validation téléphone ; la CI de la tête publiée reste un contrôle distinct.

Reproduction : `capture_attaques.gd -- --adultes --sans-hud --vitesse=1.5
--techniques=frapper_lance,foudre,soin,lance_d_orage,oeil_de_l_orage,bouclier_d_orage`.
Le manifeste conserve la vitesse et le temps de contact mesuré en secondes de jeu. Le script
`tools/capture/planche_attaques.py` compose les planches avec un Python disposant de Pillow.
La légende ne prétend plus que la capture vient du palais lorsque l’arène a été choisie.

![Contacts du duo à ×1](captures/contacts_duo.png)

![Incantations à ×2](captures/contacts_sorts_x2.png)
