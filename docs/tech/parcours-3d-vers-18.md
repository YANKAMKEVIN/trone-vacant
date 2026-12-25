# Programme 3D : chapitre 5, prologue, chapitre 1

Commande de Kevin du 24 décembre 2026 : porter d'abord le chapitre 5 à un seuil critique défendable de 16/20, poursuivre tout ce qui peut être réalisé en autonomie vers 18/20, puis appliquer la même exigence au prologue et au chapitre 1. Même branche `codex/kelenga-arrivee-tribut`, commits distincts, sans fusion. Tests locaux headless et audio Dummy ; captures et films natifs sur rendu distant, MP4 sans piste audio. Pas de validation sur téléphone.

Les notes sont des appréciations éditoriales provisoires. Elles ne sont ni calculées à partir des tests ni garanties par le nombre de modifications. Chaque palier nécessite une comparaison visuelle et une lecture du parcours réel ; un bot ne mesure pas l'émotion ni le plaisir d'un joueur.

| Ordre | Périmètre | Travail autonome | Sortie attendue |
|---|---|---|---|
| 1 | Chapitre 5, seuil 16 | Finir la revue des gestes réciproques, du rêve, des lumières et des raccords ; corriger les défauts restants | Prises natives relues, deux ordres complets réussis, limites et estimation motivées |
| 2 | Chapitre 5, vers 18 | Traiter les faiblesses restantes de rythme, lisibilité, interprétation, exploration et conséquences qui peuvent être corrigées avec le matériau existant | Comparaison avant/après, aucune régression d'issue, reste artistique/humain identifié sans prétendre qu'il est validé |
| 3 | Prologue | Audit du parcours et des références existantes ; jeu des jumeaux, hiérarchie des lieux, fuite, discrétion, attaques et séparation ; raccord au chapitre 1 | Progression complète, variantes de main, cohérence des corps de douze ans, captures et séquences relues |
| 4 | Chapitre 1 | Audit montée → refuge → lance → désobéissance → aveu → cercle → épreuve → saut ; gestes, lumières, lecture des apprentissages et conséquences | Entraînement perdu sans blocage, vérité/mensonge préservés, épreuve compréhensible, saut de sept ans et passage aux corps adultes cohérents |

## Critères communs de relecture

- Un événement important est montré, avec son objet et ses partenaires présents ; sa didascalie ne remplace pas systématiquement une action visible.
- Caméras et interface gardent les visages, les cibles et les signaux utiles lisibles ; les détails du décor ne dominent pas l'action.
- Les mouvements ont une anticipation, une exécution, un contact et une récupération ; les contacts utilisent la pose réellement déformée, les appuis restent crédibles, et les temps de silence ont une fonction.
- Les choix et leurs coûts restent intelligibles. L'histoire respecte les liens de famille, les âges, les révélations et les conséquences déjà établies.
- Les états intermédiaires de capture ne sont pas confondus avec une victoire ou un parcours réellement joué. Les films à cadence fixe ne sont pas du profilage matériel.

Les interventions humaines indispensables (retour de jeu, arbitrage d'histoire nouveau, création artistique non réalisable correctement avec les ressources disponibles) seront consignées au lieu d'être supposées accomplies. Elles ne déclenchent pas une demande répétée de confirmation et ne seront pas comptées comme validées.

## État courant

Palier du chapitre 5 estimé à **16/20 provisoires** après la revue des prises et raccords, avec correction canonique du rêve décrite ci-dessous. Le travail continue vers 18 en autonomie. Cette estimation n'est pas une validation externe ni un résultat de test humain ; 18 n'est pas déclaré acquis.

## Base vérifiée

`origin/main` vérifié le 24 décembre : 95ad6fc1. La branche de travail contient cette base ; aucun commit de main ne manque à cet instant. Aucun rebase artificiel n'est nécessaire. Le détail des preuves du premier chantier reste dans [chapitre5-vers-18.md](chapitre5-vers-18.md).

Références fonctionnelles préparées pendant l'attente des rendus du chapitre 5 : prologue complet réussi (135,40 s simulées, sauvegarde relue) ; chapitre 1 complet réussi (215,34 s, sauvegarde relue), y compris premier entraînement perdu, aveu, secret, épreuve à tenir et saut de sept ans. Logs locaux `/private/tmp/kelenga-18-prologue-baseline.log` et `/private/tmp/kelenga-18-ch1-baseline.log`. Des UID de cartes de lumière locales retombent sur leurs chemins ; aucune validation artistique n'est déduite de ces deux succès. Le lot natif de référence est 51474690456, source bacbc8ba.

### Passe autonome suivante

- Chronologie du puits corrigée : panne depuis le passage du Tribut, application de l'état réparé avant l'annonce de l'eau. Le même insert est tenu entre les deux locuteurs ; récompense et reprise de sauvegarde sont contrôlées sans double gain.
- Cristal présent dans le relief et retiré après collecte, dans la région et le lieu historique. La remise en marche reste locale : elle ne résout pas le Tribut. Références natives **51479165992**, source fe579248, réussies et relues ; l'aspect encore uniforme du cristal et le manque de mouvement immédiatement lisible du puits ont motivé une passe supplémentaire (83b42019), en attente de sa propre revue.
- Nouveau parcours **chapitre5_region_puits** : demande réelle, collecte, retour au puits, conseil, Massamba, fin ; réussi en 917,23 s simulées, sauvegarde relue. Les deux petites routes de capture sont des états construits, pas cette preuve de progression continue.
- Massamba commence déjà blessé ; son insert suit le visage réellement déformé et conserve les mains dans le champ. Prise native **51479169282**, source fe579248, relue sur les raccords initial et rapproché.
- **Correction canonique** : l'ancien dernier regard frontal de bacbc8ba révélait le visage d'Alma, contrairement à `docs/design/vision.md`. Il est obsolète. Le film **51479909313**, source **738f43d1**, remplace le rêve : insert de clé conservé, dernier plan de dos, visage non reconnaissable. Fin relue à 9,5 / 10,5 / 11,5 s ; test de visibilité sur six instants. Copie locale `seuil16/reve-canonique-muet.mp4` et manifeste mis à jour. Aucun prétendu accord artistique sur l'ancien visage.

La sonde de cadence des clips estime environ 1,10 m/s pour Issa, 1,56 pour Assiatou et 1,26 pour Massamba. Elle observe la vitesse des pieds proches du sol ; aucun réglage de gameplay n'en est encore déduit.

La passe **a3ca78ff** utilise 1,10 m/s comme référence du seul clip d'Issa dans les retrouvailles ; la trajectoire et sa durée restent identiques. Les autres personnages conservent leur réglage. Film ciblé **51482219746** en cours. **d769f5b5** désature l'émission du cristal et ajoute un vernis discret, après refus de son bleu encore trop uniforme dans 51481128872. Ce dernier audit réussit pour les deux petites routes : eau visible après réparation, disparition du cristal vérifiée, mais le rendu de la matière reste une limite de cette version. Nouvelle comparaison **51482215695** en cours.

Contrôle élargi après ces corrections et le raccord du soldat ci-dessous : **67 tests / 341 assertions**, zéro échec (`/private/tmp/kelenga-18-final-gut.log`). 1942 fichiers de données valides, 1528 fichiers de code sous 400 lignes ; neuf tests Python du banc réussis. Aucun gain de note n'est calculé à partir de ces nombres.

### Références du début : échecs utiles, pas validation complète

Le lot natif **51474690456** n'a pas terminé : prologue limité à 53 captures avant la limite réelle de 1500 s ; chapitre 1 bloqué au premier point pendant le travelling, puis délai du processus dépassé. Les succès headless précédents désactivaient ces plans et ne détectaient pas ce défaut.

**84d4b3e6** laisse trois images physiques au bras et à sa recherche d'angle avant de relever la caméra de raccord, en gardant Kamé verrouillé. Le bot attend ce plan au lieu de déclarer un faux blocage après trois secondes. Contrôle du véritable lieu de départ : raccord à plus de deux mètres du héros, cinq secondes d'attente sans épuisement du parcours, reprise des commandes ; six tests / 41 assertions avec les plans unitaires, réussis. Nouvelle référence distante **51480887675** à 15 images/s fixes en cours ; ce n'est pas du profilage.

Les planches partielles du prologue révèlent aussi la réplique « Halte ! » cadrée sur Kamé : le locuteur n'était pas recherché parmi les vrais ennemis déjà présents. **56f880e9** utilise la première sentinelle visible portant l'identifiant exact du combattant, après recherche des acteurs de récit, sans créer un troisième soldat. Les corps cachés ou retirés après le combat sont exclus. Le premier essai continu a révélé des références devenues invalides dans la caméra de dialogue ; elles ont été corrigées avant livraison. Rejeu ciblé réussi en **70,32 s simulées**, sauvegarde relue (`/private/tmp/kelenga-18-prologue-fuite2.log`), sans erreur de script ; arrêt avec 20 objets / 5 ressources encore retenus, donc aucun bilan mémoire sans réserve. Quatorze tests de cadrage / 61 assertions réussis.

**eabefb57** fournit `prologue_fuite`, un état construit juste avant les jardins, puis joue réellement le combat, la forêt, la séparation aux Veilleuses et l'arrivée aux Monts. Il ne valide pas les scènes antérieures. Le banc refuse de le lancer en 2D faute de parcours 2D correspondant. Revue native ciblée **51481943795** en cours ; le reste du prologue et le chapitre 1 ne sont pas déclarés au niveau 18.

### Relecture du début et corrections supplémentaires

Le lot **51480887675** a finalement terminé les deux parcours natifs complets : prologue (75 captures) et chapitre 1 (99 captures). Ce sont des références à cadence imposée de 15 images/s, pas des mesures de performance. La relecture est encore partielle et révèle plusieurs défauts concrets : locuteurs absents remplacés par le héros, double Tidiane pendant son duel et herbes qui traversent les combattants.

Les corrections ajoutent une distribution exclusivement 3D pour les découvertes d'Alma, Nalé après la recherche, Fatou au départ et Awa témoin ; les déplacements de récit utilisent les corps et clips existants, reprennent leur position après sauvegarde et reviennent en garde au terme du trajet. Les didascalies ne font plus parler physiquement leur personnage. Les participants réels au combat cèdent leur corps narratif au corps de combat, alliés compris ; les témoins restent présents.

Le prototype de chute du roi réemploie le clip existant et coupe sur Kamé pendant l'agression hors champ. Le film **51484554703** a révélé une déformation de cape au plan large final. Le remplacement rapproché **51486394923** masque encore le visage derrière un bras : ce cadrage est **refusé**, un angle plus haut est préparé. Aucun de ces films ne constitue une validation artistique de la scène terminée.

Les hautes herbes utilisent désormais la même conversion de couleur que la prairie, pour réduire leur blanchiment. Un composant de combat abaisse seulement les touffes qui coupent les rayons caméra–corps et restaure leurs transformations à la sortie ; les cachettes, coordonnées et règles de guet restent intactes. Les transformations sources sont conservées côté CPU : le serveur de rendu factice des tests renvoie sinon des identités. Le test vérifie la sélection dans la vraie forêt, la réduction verticale et les invariants de gameplay ; la restauration visuelle et le rendu final restent à relire en natif.

La référence ciblée de fuite **51481943795** est en échec, diagnostic restant à mener ; elle ne remplace pas le succès du parcours complet précédent. Le niveau 18 du chapitre 5, du prologue et du chapitre 1 reste un objectif, pas une note acquise.

Dernière vérification locale : **25 tests / 233 assertions** sur herbes, distribution, prologue et performances, puis **28 tests / 123 assertions** sur inserts et cadrages, tous réussis. Rejeux complets headless de prologue (**135,40 s simulées**) et chapitre 1 (**215,34 s simulées**, `chapitre1.fini` et saut de sept ans présents) réussis après les correctifs de corps. Les journaux n'affichent pas d'erreur de script ; ils ne constituent pas une validation des images ni un bilan mémoire exhaustif.

La fuite ciblée a livré son diagnostic : `_hold_line` du banc convertissait un objet déjà libéré en `Node` avant le contrôle de validité. **4220105e** conserve la valeur brute jusqu'à ce contrôle. Nouvelle référence **51488829157** ; le parcours complet prologue + chapitre 1 **51488825206** remplace celui en attente à l'ancienne source. Film royal haut **51488577330**. Résultats natifs encore attendus.

Au Cercle, le récit de l'inscription bénéficie d'un insert sur la vraie stèle `inscription`, puis revient sur « Père… ». Sa matière et la lisibilité physique de la gravure restent à apprécier sur les nouvelles images : l'insert n'invente pas de lettres absentes de l'asset.

Le film royal haut **51488577330** (source 4bd8b13d) a réussi et a été relu à 2,42 et 2,73 s : visage dégagé, mais mains encore trop levées dans le clip source. Le nouveau repos des mains utilise des cibles proches de chaque épaule après la chute, par le correcteur de contact existant ; un premier placement trop éloigné du bras droit a été rejeté. Le contrôle final passe **5 tests / 50 assertions**, dont mains sous 0,50 m et erreur de contact inférieure à 8 cm. Ce repos reste à relire dans un nouveau film natif ; le seul changement de caméra ne suffit pas à valider l'ensemble.

Rejeu du chapitre 5 après les composants partagés : **917,23 s simulées**, `quete.puits`, cristal, réparation, Massamba et `chapitre5.fini` présents, aucun problème signalé par le bot (`/private/tmp/kelenga-18-ch5-current.log`).

### Revue complète des captures disponibles et nouvelle passe

La revue des 228 captures disponibles (84 prologue, 116 chapitre 1 partiel, 28 fuite) est terminée par planches, ainsi que les temps clés du film royal 51489724695. Elle a révélé le mauvais héros aux Veilleuses et des portraits coupés au Refuge : corrections, contrôles et limites sont détaillés dans [la revue des captures du début](revue-captures-3d-debut.md). Le nouveau contrôle du chapitre 1 attend réellement le voyage après le saut et confirme le modèle adulte au Sentier. Aucun seuil 18 n'est déclaré acquis par les tests.

### Dernière revue native du début et passage à l’écoute

Les parcours complets 51544460138 réussissent désormais : prologue 84 captures et chapitre 1 132, sans délai dépassé. La nouvelle fin du chapitre 1 et l’identité d’Alma ont été relues ; les petites routes 51549359356 confirment les portraits entiers du Refuge, les pins en volume et le vrai raccord adulte. Voir [la revue et ses limites](revue-captures-3d-debut.md). Cette source complète plus ancienne ne valide pas à elle seule chaque correction récente.

Au chapitre 5, Assiatou cesse de gesticuler sur ses répliques calmes et les interlocuteurs repassent à l’écoute. Les captures 51549950652 sont relues ; le parcours complet de progression réussit en 917,23 s simulées. Les contrôles concernés passent (36 tests / 196 assertions). La coiffe coupée dans certains portraits et la finesse des mains restent à améliorer. Aucun passage à 18/20 n’est déclaré.

La dernière itération dégage le premier portrait de Sékou au Refuge et réduit localement la densité de brouillard de l’École selon l’heure, sans changer le froid ni les conditions de jeu. Comparaison native 51551339080 relue au Refuge (11 captures) et à l’École / raccord adulte (14 captures) : premier plan dégagé, matières mieux lisibles. Les volumes des reliefs et les gestes non joués restent des chantiers ouverts.
