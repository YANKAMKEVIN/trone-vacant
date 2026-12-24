# QA 3D du prologue et des Monts — objectif 18/20, hors son

## Version examinée

Demande du 24 décembre : repartir du travail récent de `main`, examiner le prologue puis les chapitres 1 et 2, et améliorer tout ce qui peut l'être sans écoute humaine. Tests sans fenêtre locale ni son ; aucune fusion vers `main`.

Base récupérée : `origin/main` **535814e8**, intégrée dans `codex/kelenga-arrivee-tribut` par **41c8279d**. Les corrections QA antérieures sont conservées. Résolution des conflits : conserver les matières et le puits des Savanes tout en reprenant les kits régionaux, les feuilles et les feux libres de main ; conserver les deux ensembles de tests et les parcours régionaux. Les générateurs Python gardent leur protection contre l'exécution lors d'un import.

Nouvelle référence native : [51583973125](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51583973125), source **52c904a0**. Trois films distincts : `prologue`, `chapitre1_region`, `chapitre2_region`. Rendu mobile Godot sous Xvfb distant, lancement demandé à 960 × 442, 24 images/s, monde et combat ×1, pages lues, cinématiques non passées. Le paramètre générique `audit_fps=30` ne change pas la cadence du film, imposée à 24. Les films complets sont **en attente de revue**, pas encore une preuve de qualité artistique. Les prises courtes téléchargées sortent réellement en **1170 × 540** : la résolution effective est vérifiée dans les métadonnées, sans la déduire du seul argument de lancement.

L'ancien tournage `0ad60204` est une référence historique, antérieure aux changements de main ; il ne valide pas les nouveaux Monts ni les nouveaux effets de combat. Son rendu restant a été arrêté pour éviter de poursuivre une version dépassée.

## Défauts reproduits et corrigés

| ID | Gravité | Observation vérifiable | Correction |
|---|---|---|---|
| M-01 | Majeur, intégration | La région existe mais aucune scène de progression normale ne pose `region.monts`. La fin du prologue conduit encore aux petits lieux historiques. | **2c847d20** : poser le drapeau au passage vers le chapitre 1. La 3D redirige l'arrivée vers les nouveaux Monts ; la 2D continue d'utiliser son propre système de voyages. Les sauvegardes déjà engagées dans les anciens lieux ne sont pas migrées à leur chargement. |
| M-02 | Majeur, continuité | Dans une partie continue régionale, l'ellipse de sept ans est traitée comme une simple marche, car départ et arrivée sont au matin dans le même lieu. Le modèle enfant reste chargé sur la falaise ; le trajet du chapitre 2 ne peut pas commencer normalement. Reproduction dans `echec-ellipse-avant.json`. | **25689936** : cette arrivée du Sentier conserve son fondu, reconstruit le vrai modèle adulte et place le héros au pied du chemin. Le bot attend cette arrivée effective avant de contrôler la sauvegarde. |
| M-03 | Modéré, mise en scène | L'insert de `ch1_05_secret` demande `inscription`, absent des nouveaux Monts. Le cadrage retombe sur Kamé. Les pièces régionales légères n'ont pas non plus la métadonnée de dimensions attendue par la caméra. | **52c904a0** : identifier la stèle déjà présente près du déclencheur et mesurer ses vrais maillages quand la métadonnée manque. Aucun nouvel objet superposé au décor. Test du vrai lieu : cible proche, caméra au-dessus du terrain, trajet optique dégagé. Rendu natif encore à relire. |

Les sources génératrices sont mises à jour avec les JSON : une reconstruction de la région ne doit pas annuler ces corrections.

## Résultats fonctionnels

Enchaînement réel sur la même partie : **prologue → chapitre 1 régional → chapitre 2 régional**, réussi après correction. Aucun reset de partie entre ces phases, aucun combat ni drapeau de victoire injecté.

- **3784,73 secondes simulées après l'introduction**, **205 repères** de récit.
- Prologue : bilan réussi, arrivée dans `monts_region`.
- Chapitre 1 : bilan réussi, sauvegarde cohérente et modèle `kame_adulte.glb` effectivement chargé après l'ellipse.
- Chapitre 2 : bilan réussi, collecte des trois charbons, déblocages, apprentis à l'abri, Tchami épargné, serment de Tidiane et passage final à Sika.
- Le conducteur utilise les déplacements, déclencheurs, scènes et sauvegardes réels. Il lit les pages et laisse les cinématiques se dérouler ; les combats du parcours sont joués par l'IA et le soin automatique du banc reste actif. Ce parcours ne mesure donc ni la difficulté humaine ni l'économie de soin ressentie.
- Calcul headless à pas fixe pour cette répétition : le temps de calcul local n'est ni la durée humaine d'une partie ni une mesure de fluidité sur téléphone.
- Six objets restent retenus à la fermeture. Pas de validation mémoire sans réserve.

Suites complémentaires réussies, à ne pas additionner en un total unique car elles se recoupent :

| Lot | Résultat | Portée |
|---|---|---|
| Intégration de main | 23 tests, 8163 assertions | Régions, sorties de combat, objets et géométrie des menus |
| Branches et chapitre 2 | 49 tests, 1096 assertions | Scènes, choix, règles de combat du chapitre 2 et contrôles régionaux existants |
| Raccords et insert | 36 tests, 856 assertions | Arrivée régionale, ellipse, vraie stèle, cadrage et récit du chapitre 1 |

Les premiers essais de raccord et d'insert ont échoué avant correction. Les journaux conservés distinguent ces essais des passages réussis. L'avertissement de certificats macOS du banc n'est pas présenté comme un bug du jeu.

Preuves locales ignorées par Git : `build/qa-prologue-monts-18/`. Les films distants doivent être conservés avec leur `session.json`, leur journal et leur commit source.

## Critères du 18/20

Le 18 visé est une appréciation du périmètre **hors son**, pas une certification globale du jeu. Aucun score n'est déduit du nombre de tests. Grille constante pour les trois segments :

| Axe | Poids | Condition à examiner |
|---|---|---|
| Progression et confiance | 4 | Aucun blocage majeur, reprise cohérente, objectifs compréhensibles, transitions et conséquences exactes |
| UI et UX | 4 | Lecture sans effort, hiérarchie des actions, information avant engagement, annulation et retour au contrôle prévisibles |
| Direction artistique et caméra | 4 | Personnages et décors cohérents, silhouettes lisibles, plans motivés, absence d'occlusion et de rupture matérielle évidente |
| Animation et combat | 4 | Approches crédibles, gestes distincts, contact et réactions lisibles, récupération, effets qui renforcent l'action |
| Récit, rythme et émotion | 4 | Liens familiaux sensibles, décisions comprises, temps des pertes respecté, progression dramatique au-delà de l'empilement de leçons |

Un défaut majeur non résolu empêche de déclarer l'objectif atteint, même si la moyenne paraît favorable. La validation visuelle demande les séquences en mouvement, y compris les raccords et retours au contrôle. Les contrôles de menus par événements manette complètent le parcours IA ; ils ne constituent pas un essai tactile ou humain.

## Ordre de la passe artistique

1. **Prologue** : première minute et accès au contrôle ; liens avec Alma et Nalé ; ambivalence d'Essomba ; chute hors champ ; promesse et demi-clé ; manifestation involontaire du pouvoir d'Alma ; séparation ; changement d'héroïne et retour à Kamé.
2. **Chapitre 1** : arrivée nocturne et repérage ; accueil au Refuge ; don de la lance ; leçons et défaite d'entraînement ; initiative de Kamé et protection de Tidiane ; aveu ; réveil du Cercle et souvenir du père ; rumeur sur Alma et réaction de Sékou ; épreuve du feu et miséricorde ; ellipse.
3. **Chapitre 2** : adulte reconnaissable ; progression des armes sans sensation de liste de tutoriels ; personnalité de Ramata et de Ngando ; rallumage de la Forge ; responsabilité envers Éla et Boué ; lettre du père ; indices de Tidiane ; conséquences des apprentis engagés ou protégés ; Tchami ; départ choisi ; serment ; raccord avec Sika.

Questions encore ouvertes : lance déjà équipée au prologue avant le don paternel ; transition émotionnelle entre la rumeur et l’épreuve ; correspondance entre portraits et modèles de gardes. L’éclair d’Alma et le rappel de la main ont maintenant une réalisation décrite ci-dessous ; leur existence ne suffit pas à valider tout le récit visuellement. Les constats vidéo devront préciser la source et l'horodatage. L'absence de son reste volontaire : mixage, voix et émotion sonore sont réservés à l'écoute de Kevin.

## Corrections issues de la revue vidéo et des commandes réelles

La référence historique `0ad60204` a été téléchargée et examinée par vue d'ensemble échantillonnée et fenêtres ciblées. Cela ne vaut pas une lecture de chaque image des nouveaux films. Métadonnées vérifiées : **600,79 s, 1170 × 540, 24 images/s, aucune piste audio**.

| ID | Source / symptôme | Travail livré / contrôle |
|---|---|---|
| DA-04 | Référence historique, vers 8:10 : le bandeau annonce l'éclair d'Alma ; la scène ne matérialise pas une décharge venant de ses mains. Le code confirme que le chemin dédié ne dessine que la version 2D. | **93f6ae6c**, puis **ce11e2f6** : emprunter le vrai corps d'Alma, geste réflexe, mains réellement suivies dans le squelette, décharge vers les deux gardes, réaction puis restitution du corps et de la caméra. Aucun double ni changement de dégâts. Variante mouvements réduits et annulation contrôlées. Première prise native 51585532229 : origine et cibles visibles, mais Alma trop petite ; plan rapproché ajouté. |
| DA-05 | Référence historique, 5:11–5:49 : Nalé reste debout et gesticule dans ses derniers mots ; l'annonce de sa mort suit sans conséquence corporelle visible. | **db4f9c97** : gestes de parole retenus, dernier souffle placé avant la réplique de Fatou, clip existant tenu à sa fin. Première prise 51586125587 rejetée artistiquement : jambes trop levées et réaction d'Alma filmée de dos. **e93b15a7** revoit les axes et garde la réaction d'Alma pendant la partie trop théâtrale de la chute. Aucun clip original présenté comme une animation créée sur mesure. |
| QA-06 | Prise construite 51586841899 : le retour différé du dialogue du banc peut reprendre la caméra d'exploration pendant le plan rapproché. | **0432707c** : passage de relais explicite aux prises et au combat, sans ancien glissé susceptible de reprendre la main. Régression : **38 tests / 235 assertions**, réussis ; puis **38 tests / 247 assertions** après ajout du regard de Kamé et correction de la chronologie du fixture. Ne pas présenter cette reproduction du banc comme un blocage observé pendant une partie humaine. |
| UX-07 | Test par événements manette : le premier duel inabattable dure **133,30 s** avec défenses parfaites, jusqu'au tour global 18. Le récit ne reconnaît pas cette résistance. | **d6885090** : arrêt au tour 12, bilan neutre, répliques distinctes qui reconnaissent les appuis du joueur. Même banc : **86,71 s**, 12 tours, cinq parades parfaites, six attaques parfaites ; aucune erreur de script. L'issue non gagnée nécessaire au récit est conservée. Le sauvetage d'Alma survient au plus tard au tour global 6, avec ses autres déclencheurs de secours conservés. |
| REC-08 | Le choix de la main était conservé, mais aucune scène ultérieure ne le lisait. Tidiane demandait à Kamé s'il se souvenait de sa mère sans obtenir de réponse. | **e0654fa6** : réponse distincte dans `ch2_tidiane_1`, souvenir de la main de Nalé ou de la voix de Nalé pendant que Kamé serre celle d'Alma. Une ancienne partie sans ce drapeau reçoit une réponse générale. Aucun gain d'allégeance et aucun embranchement de fin inventé. Trois cas rejoués dans la vraie scène. |

Prises ciblées :

- **Alma validée sur son périmètre corrigé** : [51588703474](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51588703474), source `0e125dbf`, **5,25 s**, 1170 × 540, 24 images/s, sans piste audio. Plans et impact examinés entre 0,9 et 2,6 s, retour entre 3,0 et 4,2 s. Mains lisibles en plan rapproché, décharge au-dessus des alliés, gardes atteints, HUD masqué puis restitué, retour à la caméra de combat. Les poses et réactions réemploient les ressources existantes : ce n'est pas une validation de tout le combat ni une note de qualité globale.
- **Nalé** : [51587842214](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51587842214), source `e0654fa6`, **6,04 s**, 1170 × 540, 24 images/s, sans piste audio. Fenêtres 0,8–4,3 et 4,04–4,7 s examinées. La réaction d'Alma masque la partie inadaptée du clip ; le corps de Nalé est montré immobile avant la réplique de Fatou. Ce banc reconstruisait toutefois une chronologie incomplète (`recit.prologue_04` absent), ce qui gardait une autre Fatou en arrière-plan. **Ce doublon du banc n'est pas déclaré défaut de la partie réelle**, où le prologue a déjà passé cette scène. **4b306736** corrige le fixture, resserre le premier plan et donne à Kamé un regard triste dirigé vers sa mère sans créer un autre corps.
- Recontrôle de Nalé : [51589799292](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51589799292), source `4b306736`, relu par échantillons ciblés. Le doublon de Fatou propre au banc est supprimé ; le premier plan révèle encore une cambrure excessive du clip réemployé. **7497d626** sépare donc le dernier souffle et la chute : pose affaiblie dans le premier plan, chute pendant la réaction d’Alma, puis corps immobile. **20 tests / 143 assertions** réussis en profil isolé. Dernière prise native : [51590988159](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51590988159), source `7497d626`, terminée et relue sur les fenêtres 0,9–4,9 s à 1 image/s et 0,9–1,55 s à 4 images/s. Fichier de 6,04 s, 1170 × 540, 24 images/s, sans piste audio. La cambrure excessive a disparu du premier plan, la coupe précède la chute et le corps est montré au sol. Le découpage est corrigé ; les expressions restent rigides et cette prise ne suffit pas à valider l’émotion à 18/20. Preuve conservée dans `nale-derniere-prise/`.

États construits avec vrais personnages, lieu et HUD ; aucune prétention de parcours humain complet. Les prises rejetées restent conservées comme preuves d'itération.

Contrôles supplémentaires réussis, avec recoupements entre lots :

- Rythme et branches : **33 tests / 282 assertions**.
- Derniers instants et interprétation : **25 tests / 193 assertions**.
- Souvenirs, chapitre 2 et reprises : **19 tests / 956 assertions** ; avertissement Float/Int préexistant du test de reprise.
- Trois combats pilotés par événements manette, sans IA alliée : Tidiane 1, loups du chapitre 1 et Ramata. Actions, cibles, attaques et parades passent dans les vrais écrans ; bilans de fin obtenus sans erreur de script. Le premier duel a ensuite été rejoué après son changement de limite.
- Régression du prologue **2D** : parcours réussi, **34 sauvegardes relues** ; les événements propres à la 3D n'empêchent pas sa progression. **65 objets et 17 ressources retenus à la fermeture**, à distinguer d'une mesure de mémoire pendant une session 3D.
- Enchaînement après premiers ajouts de mise en scène et réglages de rythme : **3732,90 s simulées**, **205 repères**, réussi jusqu'à Sika. Dernière répétition avec le souvenir et le passage de caméra corrigé : **3740,12 s simulées**, **206 repères**, réussie jusqu’à Sika, aucun problème signalé ; source `e0654fa6`.
- Décharge finale, HUD et restitution : **5 tests / 60 assertions**, réussis. Dernier prologue réel après ces retouches : **465,15 s simulées après l’intro**, **59 repères**, réussi, langue française, sans erreur de script ; contrôle headless uniquement.
- **2107 fichiers de données valides**, **5006 textes anglais couverts**, **1176 scripts GDScript du jeu/banc/tests à 400 lignes ou moins**. Aucun de ces compteurs n'est une note artistique.

Le banc de film appliquait la langue après l'introduction : la référence historique affiche donc l'intro en anglais puis le parcours en français malgré `--langue=fr`. **1862363b** fixe la langue avant l'intro et l'enregistre dans le rapport. C'est un défaut de protocole de capture, pas une preuve de défaut de langue dans le lancement normal du jeu. Les trois films complets `52c904a0` sont antérieurs à ce correctif et aux nouveaux jeux d'acteurs ; leur comparaison doit rester datée.

## Travail restant avant un verdict sur les trois segments

1. Relire les trois films continus de main mis à jour : transitions, exploration, objectifs, rythme et ensemble des scènes du chapitre 2. La réussite du conducteur ne remplace pas cette revue.
2. Revoir la retouche finale de Nalé et sa réaction en contexte complet ; le réemploi d'un clip de combat conserve une limite de jeu corporel. Une animation de faiblesse et de perte d'appui conçue pour elle serait supérieure à ce compromis de découpage.
3. Vérifier les gestes encore surtout annoncés par le texte : choix de la main, remise de la demi-clé et lettre du père. Le souvenir est écrit et pris en compte ; cela ne prouve pas une prise de main animée.
4. Juger le passage de la rumeur sur Alma à l'épreuve de Sékou et l'accumulation des apprentissages du chapitre 2. Ne pas rallonger automatiquement les dialogues pour masquer un problème de rythme.
5. Harmoniser portraits et corps des soldats, puis vérifier les premières utilisations humaines des déblocages. Le parcours filmé par IA et les trois essais manette n'évaluent pas tous les menus de Maîtrise, les choix d'arme ou le tactile.

La variante complète jouée protège les apprentis et épargne Tchami. Les contrôles logiques des choix ne doivent pas être présentés comme des films ou des essais humains de toutes les autres branches.

## Verdict actuel

La continuité fonctionnelle est vérifiée après mise à jour. La revue des nouveaux films et la note artistique restent à faire. **18/20 non revendiqué.**
