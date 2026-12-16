# Plan de qualité : viser au moins 16/20 en 2D et en 3D

Proposition du 16 décembre 2026, à partir de la demande de Kevin. Point de départ de travail :
7–8/20, sans prétendre qu'une nouvelle partie complète a été notée. Les notes précédentes sur
la présentation ne sont pas une évaluation indépendante de la campagne entière. Aucun gain
chiffré n'est garanti par une liste de correctifs.

## Résultat recherché et grille commune

Un RPG narratif dont on comprend les enjeux, dont les combats sont agréables à rejouer et
dont les images restent cohérentes pendant toute une partie. La 2D est jugée comme jeu peint ;
la 3D comme jeu stylisé, avec le même univers, sans exiger le photoréalisme d'Expedition 33.

| Axe | Maximum | Ce que l'on juge en jouant |
|---|---:|---|
| Histoire et personnages | 4 | Envie de continuer, personnages actifs, choix et conséquences crédibles |
| Combat | 4 | Lisibilité, plaisir des timings, identité des gestes, décisions variées |
| Direction artistique et animation | 4 | Cohérence, appuis, contacts, lieux et personnages aboutis |
| Exploration et interface | 4 | Orientation, confort, rythme, accessibilité et commandes fiables |
| Finition technique et sonore | 4 | Stabilité, sauvegarde, fluidité, transitions et mixage |

Objectif de passage : au moins 16/20, aucun axe sous 3/4, et aucun défaut bloquant ouvert.
Cette grille est un outil interne ; elle ne prédit pas une note de presse. On conserve les
observations de chaque joueur, pas uniquement une moyenne. Un beau duel de quinze minutes
valide une référence, pas les trente à quarante heures visées par la constitution.

## Lot 0 — établir l'état réellement jouable

Livrer un inventaire court et à jour par version : scène, défaut, gravité, preuve, statut,
responsable, dépendances. Rejouer le prologue et le chapitre 1, puis échantillonner le gué,
le Fourneau et le palais. À terme, couvrir chaque chapitre et les trois fins.

Les rapports QA existants sont utiles, mais certains états se contredisent : le rapport 2D
mentionne encore les chapitres 12–14 absents alors que l'état du projet consigne leur ajout.
Ne pas relancer des correctifs déjà intégrés. Distinguer une source lue, un bot réussi,
une capture relue et une séquence effectivement jouée par un humain.

Priorité absolue : blocage de progression, perte de sauvegarde, commande inaccessible,
attaquant invisible, texte essentiel coupé, acteur important absent ou provisoire. Une
case de dialogue sans personnage n'est pas résolue artistiquement en masquant le personnage.

Sortie : liste ordonnée de défauts confirmés et deux séquences de référence comparables,
avec captures silencieuses et version du code. Pas de nouvelle grande fonctionnalité.

## Lot 1 — reprendre le récit avant la production artistique coûteuse

Le thème validé « Ce que tu sauves te suivra » reste la promesse centrale. La révision doit
vérifier que les scènes et les conséquences la réalisent. Les propositions qui changent la
constitution ou un choix majeur de Kevin sont signalées comme décisions, sans modification
silencieuse du canon.

### Premiers constats et questions de réécriture

Lecture effectuée pour ce plan : constitution, prologue 1 et 4–8, reconnaissance du gué,
conseil avant le siège, duel d'Essomba, aube et trois épilogues. Ce n'est pas encore une
relecture complète des dialogues des quatorze chapitres.

1. **Âge clarifié par Kevin le 16 décembre : 12 → 19 ans.** Les jumeaux ont douze ans
   au prologue, puis dix-neuf après l'ellipse de sept ans. Les deux souvenirs du gué qui
   évoquaient huit ans sont corrigés en français et en anglais, avec un test de continuité.
   Ce point est résolu ; conserver cette chronologie pour les prochaines réécritures.
2. **Alma/Sika : surprise ou reconnaissance ?** Le joueur connaît Alma dans le prologue.
   Vérifier ce qu'il reconnaît et quand. S'il devine tôt, faire porter la tension sur ce qui
   empêche les personnages de se reconnaître et sur leurs trajectoires, plutôt que vendre
   uniquement un nom révélé. Le gué doit payer les indices précédents et faire évoluer leur
   relation ; notification et déblocages ne doivent pas étouffer la scène émotionnelle.
3. **Kamé doit mériter autre chose que son héritage.** Nalé annonce qu'il a été choisi et
   le testament confirme son rôle. Montrer dans ses actes pourquoi des habitants accepteraient
   son autorité, et ce qu'il refuse de reproduire chez son père. Des bases existent déjà :
   Sékou refuse la haine au ch1, Kamé relève Tidiane au ch2 et Assiatou distingue aide au peuple
   et fidélité au père au ch5. Préserver ces actes et vérifier leur progression en jeu.
4. **Alma doit conserver une volonté indépendante.** Elle choisit sa place, mais vérifier
   qu'elle possède aussi un désir, des erreurs et des décisions qui changent l'intrigue.
   Sa destinée ne doit pas se réduire à soutenir le futur roi ou à retrouver son frère.
5. **Essomba : faire agir sa logique avant le dernier duel.** La lettre lui donne une faille
   personnelle intéressante. Vérifier que ses décisions antérieures préparent cette faille,
   et qu'une lettre ne produit pas seule un changement soudain. Lui donner une logique
   compréhensible ne signifie pas excuser les conséquences de ses actes.
6. **Le testament ne doit pas décider moralement à la place du joueur.** Dans le duel,
   Kamé invoque la demande du père pour épargner Essomba. Faire peser les alliances,
   les personnes blessées et les convictions acquises. La lecture complémentaire du ch13
   montre que Kamé dit déjà que son père lui laisse choisir : préserver cette agence et
   vérifier son paiement final plutôt qu'ajouter une explication redondante.
7. **Les fins doivent répondre au sort du royaume.** Couronnement, prix fort et exil ont
   des images différentes. Vérifier ce qui arrive aux habitants, aux promesses et aux alliés,
   notamment lorsque les héros partent et qu'Essomba garde le trône. Un carton poétique ne
   remplace pas toutes les conséquences promises par les choix de la campagne.
8. **Éviter la province répétée quatorze fois.** La constitution propose un rythme commun
   arrivée/problème/choix/lieu fort/serment. Varier sa réalisation : un serment peut être
   difficile à obtenir ou à tenir, une aide peut créer une dette, un choix peut coûter.
   Ce sont des pistes à confronter aux chapitres existants, pas des événements ajoutés d'office.
9. **Distinguer dialogue et didascalie.** Plusieurs scènes écrivent encore les gestes dans
   les paroles. Mettre les gestes et les silences en scène ; faire parler les personnages
   selon leur situation, sans leur faire réciter toute l'information au joueur.

Livrables : chronologie et âges, fiche désir/peur/erreur/évolution des personnages centraux,
carte des révélations, tableau choix → conséquence proche → retour final, puis liste des
scènes à conserver, déplacer, raccourcir ou réécrire. Commencer par trois révisions pilotes :
séparation, reconnaissance au gué, affrontement final. Examiner ensuite la campagne entière.

Critère de sortie : des lecteurs non informés peuvent expliquer les motivations des trois
personnages centraux et relier leurs décisions aux conséquences, sans explication de l'auteur.

## Lot 2 — produire un combat de référence par version

Séquence : garde → commande → attaque simple → technique → défense ratée/réussie → réaction
→ retour → victoire. Inclure plusieurs combattants, les vitesses du jeu, le mode de mouvements
réduits et les interfaces FR/EN. Garder les marqueurs actuels tant qu'aucune révision de gameplay
n'a été décidée ; une animation spectaculaire ne doit pas rendre le timing trompeur.

### 2D : qualité du dessin et diversité du geste

- Conserver une seule main artistique, les proportions, le trait, les matières et la lumière.
- Finaliser Kamé enfant/lancier, puis les héros adultes et les armes les plus utilisées.
- Créer des préparations, contacts, suivis et récupérations distincts pour estoc, Percée et
  Balayage ; les six poses actuelles ne peuvent pas tout exprimer.
- Prototyper la fabrication avant de produire en masse : poses intermédiaires dessinées,
  ou rig 2D soigneusement découpé lorsque le style le permet. Choisir sur rendu en mouvement,
  pas sur une planche fixe. Pas de déformation élastique du visage ni du manche.
- Caler pieds, ombres et portée ; aucun glissement masqué par un gros flash.
- Donner une silhouette et un rythme aux ennemis ; montrer aussi leur préparation et leur
  réaction. Les effets complètent le geste, ils ne le remplacent pas.

Sortie : trois attaques identifiables sans son ni particules, défense lisible, aucun pied
qui saute entre les poses, reprise convaincante. Validation séparée sur enfant et adulte.

### 3D : animation originale, arme et caméra

- Claude/Blender : trois actions sur le squelette existant de Kamé, selon le brief transmis
  (Frapper, Percée, Balayage), prises à deux mains et appuis contrôlés.
- Codex/Godot : import des clips, priorité aux animations originales, suppression des doubles
  corrections procédurales, raccords de garde et synchronisation des contacts.
- Donner ensuite au garde une attaque, une parade et une réaction convaincantes.
- Régler caméra et effets après le mouvement : anticipation visible, arme dans le champ,
  contact lisible, retour qui ne traverse ni décor ni autre personnage.
- Comparer sans effets, au ralenti et à vitesse normale. Éprouver le changement de cible,
  l'interruption, la chute et les différentes tailles de corps.

Sortie : trois gestes distincts en silhouette, mains sur le manche pendant tout le clip,
appuis crédibles, aucun retour instantané ni caméra qui cache le signal de défense.

## Lot 3 — aligner personnages et lieux sur cette référence

| 2D | 3D |
|---|---|
| Compléter portraits et figures réellement manquants | Remplacer les volumes neutres visibles dans les parcours retenus |
| Unifier bustes enfant/adulte, combat/exploration | Harmoniser proportions, peau, tissus, cheveux et matériaux |
| Vérifier découpe et contours sur fonds clairs et sombres | Corriger articulations et déformations avant les gros plans |
| Différencier ennemis par silhouette et tenue | Construire des ensembles de décor par région, réutilisables mais reconnaissables |
| Soigner couches, profondeur et ambiances peintes | Revoir éclairage, exposition, obstacles de caméra et plans d'arrivée |
| Accorder les portraits à la situation émotionnelle | Garder les visages expressifs dans les plans réellement utilisés |

Ordre : première demi-heure → personnages récurrents → scènes fortes → reste des chapitres.
Chaque lieu doit avoir une fonction, une identité visuelle et un cadrage d'arrivée lisible.
Ne pas fabriquer une place jolie mais sans rôle. Aucune silhouette provisoire dans une
séquence présentée comme terminée. Les contraintes de performance restent mesurées : ne pas
confondre rendu haut de gamme et promesse non mesurée sur un appareil mobile.

## Lot 4 — rendre la stratégie et l'exploration intéressantes à répétition

Construire une matrice des techniques : rôle tactique, cible, risque, coût, silhouette,
rythme, animation et effet. Prioriser les gestes fréquents et les techniques signatures ;
les 225 fiches ne demandent pas forcément 225 captures originales, mais chaque technique
doit avoir un rôle lisible et ses variantes ne doivent pas toutes sembler identiques.

Rejouer les rencontres pour repérer les décisions automatiques, les attaques redondantes,
les vagues trop longues et les ennemis sans rôle. Faire proposer puis tester les changements
d'équilibrage ; aucun ajout arbitraire de mécanique dans une passe artistique.

En exploration : arrivées cadrées, portes et interactions compréhensibles, distances utiles,
retours de quête courts, compagnons présents et aides qui disparaissent une fois comprises.
Valider une session de 10–20 minutes qui comporte une progression réelle, conformément à
la vision. Le menu actuellement repris est une étape ; contrôler aussi listes, cibles,
raisons des refus et retour arrière sur les deux versions.

Sortie : les joueurs peuvent expliquer pourquoi ils choisissent une technique plutôt qu'une
autre et où aller ensuite, sans intervention de l'équipe de développement.

## Lot 5 — émotions, musique et finition

Accorder scène, silence, regard, bruitage, musique et réplique. Construire une identité
sonore pour les armes et les régions ; variations d'impacts et transitions de musique.
Conserver les voix ou répliques essentielles intelligibles, sans saturation ni niveaux
incohérents. Les mesures de mixage ne remplacent pas une écoute artistique humaine.

Nos tests automatisés restent muets, sans fenêtres locales ; films de revue sans audio.
La revue sonore doit être organisée séparément, sans déclencher de lecture sur le poste
de Kevin. Aucun test sur son téléphone n'est lancé dans ce plan.

## Lot 6 — prouver la qualité, puis l'étendre

Première cible : prologue et début de chapitre 1 cohérents sur 20–30 minutes, en 2D et en 3D.
Inclure exploration, scène émotionnelle, choix, combat, sauvegarde et reprise. Ne pas limiter
la démonstration au meilleur coup de lance. Rejouer aussi un lieu de nuit et un combat chargé.

Faire essayer à 5–8 personnes extérieures, sans leur dire comment jouer ni la note visée.
C'est un premier échantillon qualitatif, pas une preuve statistique. Questions après la partie :
qui veux-tu protéger, pourquoi continuer, qu'as-tu compris des choix, qu'est-ce qui t'a frustré ?
Observer commandes, erreurs et abandons plutôt que recueillir uniquement des compliments.
Les objectifs suivants sont des seuils de travail [D], à ajuster après le premier essai :

- au moins quatre personnes sur cinq comprennent l'objectif et les commandes principales ;
- aucun blocage, perte de sauvegarde ou interaction essentielle inaccessible ;
- les trois attaques pilotes sont distinguées en aveugle, sans effets ni libellés ;
- les motivations des héros sont comprises et les conséquences citées spontanément ;
- la note de la grille atteint 16/20 avec au moins 3/4 sur chaque axe.

Corriger les trois défauts les plus fréquents, puis refaire une passe avec d'autres joueurs.
Une fois la référence validée, appliquer les mêmes critères à chaque chapitre, aux personnages
principaux et aux trois fins. Une scène non relue ne reçoit pas le statut « validée » parce
qu'un bot est passé. Les vérifications de progression, sauvegardes et accessibilité restent
indépendantes de la note artistique.

## Organisation et ordre de travail

1. Finir la revue du menu et mettre à jour l'inventaire des défauts déjà corrigés.
2. Conserver le canon 12 → 19 ans et fixer le but dramatique des scènes charnières ; produire les
   trois animations Blender en parallèle, sans modifier la géométrie des personnages.
3. Finaliser les deux combats de référence et trois scènes narratives pilotes.
4. Porter ce niveau sur la première demi-heure des deux jeux, puis faire les essais extérieurs.
5. Déployer par lots de chapitres et d'armes, avec revue des résultats à chaque lot.

Kevin : intention, canon, arbitrages narratifs et direction artistique. Claude/Blender :
création des animations et des assets retenus, exports compatibles et sources de travail.
Codex : intégration, interface, caméra, timings, outils de contrôle, continuité des données
et préparation des revues. La création artistique et l'intégration restent coordonnées ;
une importation réussie ne valide pas à elle seule une animation.

Ne pas lancer toute la campagne artistique avant de mesurer le coût réel des trois attaques
et de deux lieux de référence. Ensuite estimer par lot à partir du temps de production,
d'intégration et de correction observé ; annoncer toute dépense avant génération payante.
La 3D comporte un chantier de modèles et de lieux plus lourd ; aucun délai global sérieux
n'est donné avant cet inventaire. Ne pas ouvrir plus de deux chantiers qui se recouvrent.

Hors priorité : nouveaux systèmes périphériques, nouvelles régions et accumulation d'effets
avant que récit, combat et présentation existants atteignent la référence.
