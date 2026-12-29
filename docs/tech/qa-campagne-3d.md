# QA de toute la campagne 3D — progression vers 18/20 hors son

## Périmètre et preuves

Demande du 24 décembre : étendre la QA au jeu entier, dresser les améliorations, puis les réaliser chapitre par chapitre. Même branche `codex/kelenga-arrivee-tribut`, sans fusion. La base main intégrée est `535814e8` ; le premier banc de campagne est `f3db1401`.

Périmètre : prologue, chapitres 1 à 14, séquence du palais et variantes de décisions/fins. L’audio est exclu de l’appréciation. Lors de la reprise du 24 décembre, Kevin a autorisé fenêtre et son si nécessaires. Les contrôles restent par défaut headless avec pilote audio Dummy ; les rendus natifs locaux et distants conservés pour cette passe sont muets. Aucune sauvegarde du joueur n’est utilisée.

Les [preuves prologue–Monts](qa-3d-prologue-monts-18.md) constituent la première passe, pas une validation des autres chapitres. Le rapport du 16 décembre `docs/qa/qa-3d.md` est historique : ses constats sur les anciennes cartes ne sont pas automatiquement des défauts des régions actuelles.

Trois preuves distinctes sont nécessaires :

1. Contrôles de chaque chapitre depuis son départ direct, avec sauvegarde/relecture et choix : `python3 tools/qa/campaign_audit.py --branches`. Seize parcours principaux, huit variantes ; exécution séquentielle dans un profil QA isolé, journaux séparés, un échec ne masque pas les suivants. Cela ne prouve pas les raccords entre chapitres.
2. Parcours continus dans la même sauvegarde, sans drapeau injecté entre les phases, à partir de `tools/qa/session_complete.gd -- --controle --bot=prologue --depart=prologue --suite=...`. Cela contrôle la continuité ; ce n’est pas une revue artistique.
3. Films natifs relus : entrées, conversations, exploration, combats, retours au contrôle, transitions et fins. Les prises ciblées corrigées complètent les films de référence avec leur commit source. Un rendu en cours n’est pas un film validé.

Les combats du conducteur sont joués par l’IA ; ses soins automatiques ne permettent pas de conclure sur la difficulté, la gestion humaine des ressources ou le plaisir du combat.

Aucune note de 18/20 n’est attribuée par le banc. La grille hors son reste celle du dossier des Monts : progression 4, UI/UX 4, DA/caméra 4, animation/combat 4, récit/émotion 4. Les essais automatisés ne constituent ni un test tactile humain ni une mesure de fluidité sur téléphone.

## État vérifié après la reprise du 24 décembre

**La continuité fonctionnelle atteint la fin du jeu ; la revue artistique globale n’est pas terminée.** Les 16 segments ont réussi avec les choix de la même partie : V5 du prologue au chapitre 6, V7 des chapitres 7 à 12, V8 pour le chapitre 13, V10 pour le siège et le palais. Trois reprises QA ont été nécessaires après correction du conducteur. Chaque fichier de reprise est identique octet pour octet au point de sortie précédent ; les SHA-256 et l’ordre des segments sont consignés dans `build/qa-campagne/continuite-verifiee.json`. Ce n’est pas une exécution unique sans interruption. Aucun départ debug ni drapeau de victoire injecté dans ces reprises.

La fin obtenue est le **prix fort** : Koffi reste à l’écart, Yao rejoint Essomba, Abena tombe selon les loyautés et recrutements réellement accumulés. Les attentes du bot sont adaptées à ces entrées, sans modifier les états du jeu ; elles continuent d’exiger les décisions et la perte correspondantes. Le dernier processus sort avec le code **0**, après libération des scènes. Des avertissements de ressources et de RID du RendererDummy restent ouverts ; ce n’est pas une validation mémoire propre.

Dernier lot ciblé : **44 tests / 238 assertions**, huit scripts, sans erreur de script. Banc Python : **16 tests**. Données : **2111 JSON valides**, **1673 fichiers de code à 400 lignes ou moins**. La tentative GUT locale sur `493f6bd7` est incomplète après sa limite de 600 secondes ; la CI générale sur la version finale reste à confirmer. Les comptes des différents lots se recoupent.

Côté image, la comparaison native `51609184291` (`0cdb43c9`, 6,125 s, 1170×540, 24 images/s, sans piste audio) confirme que déplacer le fromager dégage la gauche du portrait au fleuve. Revue à 1 image/s de 0,5 à 5,5 s ; prise construite, pas parcours complet. Elle a aussi révélé la torche alignée avec le sommet de la tête. `c1e62d88` décale la torche et sa lumière, et stabilise le modèle avant la prise de contrôle au niveau haut. [Prise finale](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51610760598) rendue avec succès et revue : 6,583 s, niveau haut, sans piste audio. Cadrages stabilisés à 1,75/2,75 s avant déplacement du fromager et 3,75/4,75/5,75 s après : portrait dégagé et torche distincte de la tête. La prise construite présente encore une mise en place de caméra dans sa première seconde ; elle n’est pas assimilée à un défaut du parcours normal. Preuves dans `build/qa-campagne/preuves/fleuve-c1e62d88/`. Les films longs des Monts puis des chapitres 3–14 ne sont pas encore tous disponibles : aucune revue complète ou note de 18/20 revendiquée.

## Liste priorisée des améliorations

### Priorité 0 — Une campagne réellement raccordée

- **CAMP-01, défaut de données confirmé** : les nouvelles régions sont activées dans les départs de test, mais plusieurs raccords du récit ne posent pas leur drapeau. Monts et Savanes sont déjà corrigés ; contrôler Source, Lacs, Collines, Forêt, Fleuve, Hautes Terres, Gué et Capitale. Une campagne peut donc passer les tests par chapitre et continuer sur les anciennes cartes. Correction attendue : activer chaque région lors de son entrée narrative, garder les intérieurs dédiés, conserver le comportement des anciennes sauvegardes déjà engagées sans migration silencieuse.
- **CAMP-02, contrôle à effectuer** : mêmes heures dans une même région ne doivent pas transformer une ellipse, une bascule de héros ou une téléportation narrative en promenade. Le défaut des sept ans a été reproduit puis corrigé dans les Monts ; rechercher ses équivalents, sans les déclarer présents avant essai.
- **CAMP-03, contrôle à effectuer** : sauvegarde/reprise après décisions, changement de héros, victoire ou défaite imposée, puis reprises avant les trois fins. Aucun drapeau de victoire ne doit être injecté pour rendre un parcours vert.

### Priorité 1 — Lecture et contrôle

- Vérifier les objectifs au moment où le joueur reprend la main, la direction du prochain lieu et les retours des quêtes optionnelles.
- Vérifier le cadrage de toutes les prises significatives dans les régions récentes : objet réellement présent, bonne hauteur, visage visible, décor qui ne bouche pas le combat.
- Contrôler les menus de combat à chaque déblocage : coût, cible, portée et risque compris avant confirmation ; retour arrière sûr ; acteur en cours visible.
- Réexaminer en mouvement les anciens soupçons de pénombre excessive, brouillard et personnages masqués. Ne pas appliquer un éclairage global avant d’avoir vu les régions actuelles.

### Priorité 2 — Émotion et identité

- Transformer les gestes essentiels encore annoncés par le texte en actions lisibles : main, clé, lettre, serment, secours, retrouvailles. Les parenthèses dans une réplique sont un indice de relecture, pas à elles seules la preuve d’une animation absente.
- Renforcer les réactions et silences des interlocuteurs ; ne pas corriger une scène faible en ajoutant systématiquement du texte.
- Faire distinguer les affrontements majeurs par préparation, mécanique, impact et récupération ; vérifier les pouvoirs et attaques à distance dans le décor réel.
- Donner à chaque région une arrivée et un moment central reconnaissables, puis montrer les conséquences des choix dans le lieu et chez les personnages.

### Priorité 3 — Finitions et fins

- Cohérence des silhouettes, portraits, armes, mains et accessoires entre exploration, dialogue et combat.
- Lisibilité à la reprise et accessibilité visuelle : mouvement réduit, contraste, textes, commandes. Validation tactile et audio humaine restent distinctes.
- Trois fins cohérentes avec les décisions réellement prises ; épilogues qui montrent des conséquences et ne se contentent pas de nommer une fin.

## Ordre des lots par chapitre

Les tâches ci-dessous sont des critères de travail, **pas des défauts tous reproduits**. Chaque lot reçoit ensuite ses constats, corrections, commit, tests et limites. On traite d’abord les problèmes bloquants communs, puis on reprend cet ordre.

| Lot | Chapitre | Travail concret et condition de sortie |
|---|---|---|
| 0 | Prologue — La nuit du palais | Revoir la première minute et le passage au contrôle ; rendre la perte de Nalé, le pouvoir involontaire d’Alma et la séparation lisibles ; vérifier la main et la clé. Contrôler retour de caméra/HUD et départ vers les Monts. Les expressions encore rigides restent une limite ouverte. |
| 1 | Les Monts Voilés | Vérifier arrivée nocturne et repérage du Refuge ; entraînement compréhensible et sans longueur inutile ; aveu, stèle et saut de sept ans. Sortie : Kamé adulte, au bon endroit, sans ancien cadrage conservé. |
| 2 | Le guerrier des Monts | Vérifier que les enseignements ne deviennent pas une liste ; faire exister Ramata et Ngando ; lettre du père, apprentis et départ avec Tidiane. Sortie : conséquences respectées et arrivée réelle de Sika dans la Source. |
| 3 | L’enfant de la Source | Contrôler révélation du rêve et identité de Sika ; repérage des soins et quêtes d’habitants ; combats et choix du mensonge. Vérifier la seconde ellipse et le modèle adulte. |
| 4 | La soigneuse de la vallée | Rendre compréhensibles maladie, digue et attaque ; distinguer les urgences sans dispersion d’objectifs ; donner du poids au départ de Ndèye et au silence d’Aya. Arrivée du chapitre 5 vérifiée. |
| 5 | La première province | Revoir arrivée à Kélenga, tribut et Assiatou dans la région actuelle ; rendre les conséquences justice/pardon et le rétablissement des cristaux visibles ; vérifier grenier, puits et retour au village. |
| 6 | Les Lacs de Brume | Arrivée de Sika dans les nouveaux Lacs ; navigation et lisibilité du puits ; deux approches jour/nuit et évolution des habitants. Vérifier la sortie vers Kamé. |
| 7 | Les Collines de Fer | Opposer exploitation et machines sans répétition visuelle ; lisibilité du Fourneau nocturne ; gibet, résistance et serment. Comparer les deux routes de résolution. |
| 8 | La Forêt des Racines | Distinguer déplacements, secours et affrontements dans la forêt ; vérifier itinéraires paix/bois ; donner une conséquence sensible à la source libérée et au serment. |
| 9 | Le Grand Fleuve | Repérage entre îles, vannes et péage ; lisibilité des combats dans la brume ; trahison et sort de Modou compréhensibles. Comparer briser/racheter et arrivée des Hautes Terres. |
| 10 | Les Hautes Terres | Contraster refuge, tempête et fort sans obscurcir les acteurs ; rendre hospitalité/renvoi et responsabilités d’Ayissi/Mvondo lisibles ; examiner le feu-signal et le serment. |
| 11 | Le Gué des Deux Rives | Reconnaissance des deux héros et retrouvailles ; désaccord, objectif commun et passage entre points de vue ; continuité des deux équipes, puis nuit au camp. |
| 12 | Rallier | Éviter la sensation de catalogue de recrutements ; donner une urgence au siège ; vérifier retours au camp, itinéraires de recrutement et conséquences des alliances. Contrôler l’accès à la Capitale récente. |
| 13 | La chambre scellée | Rendre preuve, clé et infiltration concrètes ; tension dans couloir/chambre sans caméra obstruée ; révélation sur le père et réaction des jumeaux, puis retour de Sékou. |
| 14 | Le siège et le palais | Lire les fronts et bascules entre héros ; différencier le duel d’Essomba ; contrôler les coûts et conditions des trois fins, leurs épilogues et le retour final du contrôle. |

## Journal de cette extension

- Banc de campagne : `f3db1401`. Treize tests Python du banc réussis ; ils vérifient notamment l’isolation, le refus d’écraser un profil existant et l’impossibilité de déclarer une campagne partielle ou une revue artistique réussie sur de simples succès de bot.
- Premier essai sandbox : accès refusé au nouveau profil `user://`, échecs de sauvegarde/relecture. **Défaut d’environnement de QA**, pas défaut de progression attribué au jeu. Essai arrêté et conservé ; relance autorisée avec profil isolé accessible.
- Résultats des 24 parcours : collecte en cours. Journaux sous `build/qa-campagne/`, dossier daté et commit source conservés. Les rapports restent indépendants des preuves prologue–Monts précédentes.
- Films complets prologue/Monts du lot précédent : encore en rendu lors du lancement de cette extension. Aucune nouvelle validation visuelle globale revendiquée.

### Premier passage en mouvement — prologue

Film `51583973125`, commit **52c904a0**, 597,17 s, 1170 × 540, 24 images/s, sans piste audio. Survol de toute la durée à une image toutes les vingt secondes (0–580 s), repères du journal relus ; cela n’est pas un visionnage humain continu ni une inspection de chaque image.

- Intro encore anglaise dans ce tournage : défaut du protocole déjà corrigé par `1862363b`, à distinguer du jeu normal.
- À 120, 180 et 260 s notamment, l’explication de sauvegarde revient. Cause vérifiée : la lecture repartait de zéro après une scène ou un voyage. **e49e0f10** cumule seulement le temps visible, avec conservation dans les drapeaux et effacement du compteur à acquisition ; 44 tests / 187 assertions réussis.
- À 320–340 s, Nalé parle encore trop vigoureusement dans cette référence. Correctifs ultérieurs et dernière prise native de Nalé décrits dans le dossier des Monts ; ne pas présenter cette version antérieure comme le rendu actuel.
- De 380 à 480 s, combat de protection trop long dans cette référence. Déjà ramené à six tours globaux de secours ; essais après correction distincts du film ancien. Ce film joué par IA n’est pas une preuve de difficulté humaine.
- Vers 539–540 s, de grandes surfaces de feuillage débordent à gauche du plan de séparation. Défaut visuel à reprendre ; le visage reste visible, donc un simple rayon de visibilité visage–caméra ne suffit pas à juger la composition.
- Rigidité des expressions des enfants et gestes de clé encore surtout textuels : limites artistiques ouvertes. Aucun 18/20 revendiqué pour le prologue.

### Raccords transversaux corrigés

**8de85c89** active les huit régions au bon passage du récit, sans modifier la règle de chargement des anciennes sauvegardes ni absorber les intérieurs du palais. Avant correction : deux tests en échec, neuf assertions manquantes sur les vrais raccords. Après correction : 18 tests / 7897 assertions (lot incluant les règles régionales), puis 16 tests / 66 assertions avec le raccord final du bot de la Source.

Premier enchaînement étendu : prologue et chapitre 1 réussis ; fin du chapitre 2 atteint bien `source_region`, mais le parcours de test attend encore `cour_novices`. Preuve de progression normale réparée et de conducteur devenu obsolète, pas d’un héros bloqué dans le jeu. Les arrivées finales des bots 2, 8, 9 et 10 et de leurs variantes sont alignées sur les mêmes redirections que le récit ; aucun drapeau de victoire ajouté.

Le chapitre 12 dispose déjà d’un trajet plus récent : **`chapitre12_capitale`**, avec le Gué et la Capitale en régions. Il remplace `chapitre12_region` dans le manifeste global et les films. Le premier essai de l’ancien trajet passe au nouveau décor puis cherche les anciennes coordonnées : échec de protocole conservé, pas déclaré défaut du jeu.

### Résultats exploratoires et reprises

Premier lot : **24 parcours exécutés, 22 réussis**. Les deux échecs sont `chapitre4_region` (attente de l’ancien Col après arrivée effective dans les Savanes) et `chapitre12_region` (ancien itinéraire sans Capitale). Les huit variantes, dont les trois résolutions finales réparties entre parcours principal, couronnement et exil, terminent leurs contrôles de progression et de sauvegarde. Ce lot a accompagné l’adaptation des conducteurs ; ce n’est pas une version figée à laquelle attribuer une note artistique. La reprise complète est lancée sur **a16c0731**, avec `chapitre12_capitale` comme trajet principal du chapitre 12.

- **4949c98e** : arrivées des bots 2, 8, 9 et 10 alignées sur les mêmes redirections que le récit, coordonnées régionales comprises. Test de raccord : 17 tests / 70 assertions, sans erreur de script. Un premier essai du nouveau test a été écarté à cause d’un typage Variant refusé par GUT ; il n’est pas compté comme réussite.
- **90c15dfc** : les retours des chapitres 12–13 gardent les lieux qui contiennent réellement les scènes de recrutement et la preuve de la sage-femme. Les drapeaux régionaux accumulés ne doivent pas envoyer le joueur sur une carte sans quête. Plafond `chapitre_max` dans les données régionales, sans effacer les anciens drapeaux. **Compromis fonctionnel explicite** : plusieurs retours tardifs utilisent encore les anciens décors. Adapter ces quêtes et leurs acteurs aux régions récentes reste un chantier artistique et d’intégration du chapitre 12 ; relever le plafond seulement après adaptation et contrôle. Gué et Capitale restent disponibles aux chapitres 12–14.
- **a16c0731** : le conducteur temporisé du chapitre 3 utilisait une sortie de cachette à heure fixe. La lecture plus lente change la phase de la ronde ; l’enchaînement V2 a été vu 146 fois et a fini en délai dépassé. La revue emprunte désormais un chemin légal autour de la portée du garde, sans modifier garde, vision, collision ou progression. Vingt tests / 84 assertions vérifient notamment ce trajet sur quarante phases de ronde. Cela ne valide pas la difficulté ou la tension de l’infiltration pour un humain.
- Récit, recrutements et fins : **38 tests / 729 assertions** réussis ; contrôles du banc : **16 tests Python** réussis. Lots recoupés, ne pas les additionner en une couverture exhaustive.
- Film de chapitre 3 `51595485389` arrêté : il utilisait le conducteur de ronde obsolète. Reprise muette : [51598313411](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51598313411), source `a16c0731`, revue encore à faire.

Les rapports d’enchaînement sont marqués `terminee=false` tant que d’autres phases restent à parcourir ; un succès intermédiaire ne doit jamais valider le film complet. Les échecs exploratoires restent dans les preuves locales, à côté des reprises.

### Lecture narrative des résolutions provinciales et des fins

Lecture des scènes `ch5_12_serment` à `ch10_12_serment`, `ch11_04_sika`, `ch11_08_nuit`, `ch13_06_freres` et des trois épilogues. Ces observations portent sur les textes et intentions ; la présence du geste entre parenthèses ne prouve pas sa réalisation 3D.

- **Chapitres 5–10** : la structure « libération → serment → nouveau compagnon » revient six fois. Garder les conséquences politiques distinctes et varier le moment final, plutôt que lui ajouter une autre promesse. Kélenga doit rester centré sur le petit-fils et la parole tenue ; aux Lacs, privilégier les retrouvailles silencieuses de Nanga et Ébéné ; aux Collines, le registre brûlé et Abena coupant la corde ; dans la Forêt, l’aveu de peur de la soif ; sur le Fleuve, le poids de la trahison d’Étondé ; dans les Hautes Terres, la décision de Sika de passer l’hiver dans la vallée. Ce sont six scènes à construire différemment, pas six caméras identiques devant un chef.
- **Chapitre 4 — correction `8bad645e`** : Sika accepte désormais les blessés du capitaine et refuse l’enlèvement des soigneuses. La réplique précédente pouvait faire passer son opposition à la conscription pour un refus de soigner des ennemis. Intention morale clarifiée, choix ultérieur sur Ewané conservé, traduction anglaise complète.
- **Chapitre 11** : les mains lâchées puis retrouvées et les deux moitiés de clé forment le vrai centre émotionnel. Donner une respiration à cette reconnaissance et rendre le soin au foyer perceptible visuellement, sans noter ni produire de musique dans cette QA. Le désaccord des jumeaux ne doit pas être effacé par la seule joie des retrouvailles.
- **Chapitre 13** : « Il ne l’exige pas… Il me laisse choisir » protège l’autonomie de Kamé. Préserver cette nuance ; les lettres et la réaction de Sika doivent se comprendre en scène. Les arrivées ou absences de Koffi, Yao et Sékou doivent être incarnées, pas uniquement annoncées par un messager textuel.
- **Chapitre 14** : l’arme sur le siège vide, les sièges au conseil et la salle vide d’Essomba sont de bonnes images finales à réaliser effectivement. Contrôler que le nom de l’être cher et les présences correspondent aux décisions de la partie. Les trois fins doivent conserver trois émotions différentes : coût de la victoire, pouvoir partagé, solitude du roi.

### Dernière correction du conducteur de la Source

Le premier détour sûr face aux cônes rencontrait une lampe réelle. Les essais ont été conservés et écartés. **e2df2b29** contourne les lampes avec un chemin calculé sur les collisions, puis testé avec une capsule de personnage ; aucun obstacle ni garde n’a été retiré. Contrôles : neuf tests / 69 assertions, dont obstacle témoin toujours présent et segments libres. Rejeu du **chapitre 3 complet à lecture temporisée** : **1764,22 secondes simulées, 87 repères, réussi, aucun problème signalé, Sika adulte après l’ellipse**. Objets/ressources encore retenus à la fermeture du banc : aucune validation mémoire sans réserve.

Les deux films intermédiaires du chapitre 3 (`51595485389`, `51598313411`) ont été arrêtés avant de continuer à rendre des conducteurs rejetés. Nouveau lot natif : [51599658438](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51599658438), source **39196daa**, chapitres 3–14 et deux autres épilogues, deux rendus distants simultanés. Les Monts continuent dans leur lot antérieur. Ces films restent **à relire**, aucune revue artistique globale terminée.

### Continuité et véritables choix conservés

L’enchaînement V4 a réellement joué prologue → chapitres 1, 2, 3 et 4, puis atteint les Savanes. Rapport à **7859,10 s simulées** : seul écart, l’attente `allegeance.ndeye=20` du départ debug. Ce départ suppose 17 points après s’être montrée au chapitre 3 ; le parcours joué est resté caché et termine le chapitre 3 à 13. Le chapitre 4 gagne bien **3 points**, donc **16** dans la vraie sauvegarde. Aucun score du jeu n’est corrigé artificiellement.

**44600d8b** adapte les seules égalités d’allégeance ayant une valeur explicite dans le départ de référence : le conducteur vérifie le même gain exact à partir de la relation réellement accumulée. Compteurs de quête, seuils et drapeaux restent stricts ; les ajustements sont écrits dans le rapport. Tests supplémentaires : quatre tests / 15 assertions, comprenant l’absence de double comptage d’une relation initialisée dans la scène d’arrivée.

Le premier essai `reprise5/session.json` est **écarté des preuves de continuité** : le parseur normal déduit un départ debug de `--bot` même sans `--depart`. Cette tentative a donc rejoué le chapitre 5 depuis son état de test ; elle n’a pas préservé les choix des chapitres précédents. Aucun emplacement du joueur n’a été utilisé. **16765e3a** fournit désormais des options sans départ implicite au boot ; un test intégrant le vrai chargement vérifie un drapeau témoin et 16 points d’allégeance réellement sauvegardés. Les sauvegardes QA exactes sont copiées à chaque fin de phase, sans reconstruire ni inventer leur contenu. La nouvelle traversée normale est suivie dans `continuite-v5/`. La preuve précédente `continuite-v4/` reste conservée avec son échec de comparaison d’allégeance.

### Menus globaux à inclure dans les prochains lots visuels

- Titre : nouvelle partie, continuer, retour après crédits ; sauvegarde absente ou illisible expliquée.
- Royaume : objectif et carte, missions en cours/terminées/manquées, retour au bon lieu et au bon personnage.
- Équipe : recrutements, réserve, changement de chef et armes, cohérence des valeurs avant/après équipement.
- Maîtrise : déblocages successifs, coûts et conséquences lisibles, navigation et annulation.
- Réglages : taille et contraste, aides, mouvements réduits et retour au jeu ; la validation tactile physique reste distincte.

Les parcours en IA ne pilotent pas tous ces écrans comme un humain. Les trois combats par événements manette de la passe précédente constituent un complément limité, pas une validation universelle de l’interface.

### Réserves techniques

Les journaux locaux gardent des avertissements de fermeture et des ressources du RendererDummy retenues. Ils signalent aussi des imports audio absents dans le cache local : les fichiers OGG existent, mais leur métadonnée d’import n’était pas présente. Le rendu CI commence par un import Godot complet. Ces messages ne sont ni masqués, ni présentés comme une validation audio ; aucun son n’a été écouté et aucune note ne leur est attribuée. Le champ `erreurs` du banc filtre les erreurs de script/progression prévues ; il ne signifie pas que chaque journal moteur est vierge de tout avertissement.

### Raccords de repos, import et compatibilité

**f7195d6b** corrige un véritable défaut de progression normale : les régions de Kélenga, Mbanda et Sombé n’avaient pas repris les actions de repos des chapitres 6, 7 et 8. Trois parts de déclencheurs, au foyer existant, restaurent ces scènes ; les objectifs demandent explicitement de s’y reposer (français et anglais). Le conducteur marche jusqu’au feu et utilise le vrai bouton. Il n’avance pas le chapitre par des drapeaux injectés.

**d65962bf** aligne `chapitre12_region` sur la Capitale récente. L’adoption de la Capitale au raccord du chapitre 12 concerne une campagne déjà régionale (`region.gue`) ; les parcours des anciennes parties conservent leurs lieux. Les générateurs du Gué, de la Capitale et de la Source ont été exécutés dans un environnement temporaire : aucune double translation des coordonnées déjà régionales ; le parcours de la Source régénéré est identique en données à la version testée.

Après réimport complet local headless + Dummy : **code 0, aucune erreur de script ou d’import dans le journal**. Contrôles ciblés après régénération : **17 tests / 107 assertions** réussis, avec de vraies scènes, boutons et sauvegardes ; **2111 JSON valides**, **5008 textes anglais couverts**, **1668 fichiers de code à 400 lignes ou moins**. Aucun son écouté, aucune note de mixage. Ces lots recoupent les contrôles précédents.

Dernier lot indépendant : **23 réussites sur 24**. Son unique échec est le détour intermédiaire de la Source, ensuite corrigé et rejoué avec succès sur tout le chapitre à lecture temporisée (preuve séparée, 87 repères). Le rapport brut de 24 parcours conserve son échec : il n’est pas réécrit pour afficher un total vert.

### Contrôle de nettoyage des tests et sauvegardes anciennes

Après restauration des services globaux dans chaque test d’intégration : **18 tests / 122 assertions**, cinq scripts effectivement exécutés, aucune erreur de script. Les deux parcours du chapitre 12 (`chapitre12` ancien et `chapitre12_region` récent) ont été rejoués séparément avec succès ; leurs rapports restent dans `build/qa-campagne/compatibilite-chapitre12/`.

La traversée fraîche V5 a passé le prologue puis les chapitres 1, 2 et 3 avec une seule sauvegarde. Elle poursuit les chapitres suivants ; ce point intermédiaire ne constitue pas un succès de campagne complète. La revue artistique de tous les films et des menus globaux reste à effectuer avant toute note globale.

### Menus communs et compatibilité des sauvegardes

Lot headless + Dummy : **64 tests / 710 assertions**, dix scripts réellement exécutés, aucune erreur de script. Menu du royaume et du palais, pause, maîtrise, réglages, commandes de combat, équipement et migrations/fixtures de sauvegarde sont couverts par ce lot. Les tests de commande signalent des nœuds orphelins transitoires ; le lot ne constitue donc pas une preuve d’absence de fuite mémoire. La géométrie testée et les événements de boutons ne remplacent pas la revue visuelle ni l’essai tactile. Journaux copiés dans `build/qa-campagne/preuves/`.

La nouvelle traversée V5 a aussi passé le chapitre 4 dans la sauvegarde commencée au prologue, avec la progression d’allégeance attendue pour ses choix. La suite reste en cours. [CI générale](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51605189416) lancée sur `c3fa0716` ; résultat non acquis au lancement.

Point suivant V5 : le chapitre 5 est terminé avec succès, après **11 618 secondes simulées cumulées** depuis le prologue. La reprise au foyer vers le chapitre 6 est en cours de contrôle ; le reste de la campagne n’est pas encore validé en continu. Les premiers jobs de la CI générale sont verts (contrôles de données/taille et palais/fins notamment), sans présumer du résultat final de la CI.

### Corrections de la reprise

- **071eef61** : retour des Lacs par le ponton et approche du foyer libre pour la capsule ; test physique de chaque segment. La Source garde une marge de 30 cm par rapport aux cônes des rondes et contourne réellement le glyphe et la lampe. Parcours intégral de la Source réussi aux cadences fixes de 60 et 24. Les essais intermédiaires bloqués restent conservés.
- **Collines** : le conducteur arrivait dos à l’herbe ; l’objet manqué empêchait aussi la collecte suivante dans l’ordre prévu. Approche corrigée, vrais boutons testés, chapitre 7 relu à vitesse de lecture humaine avec les trois quêtes terminées. Le rejeu V7 a utilisé l’approche nord ; la dernière régression vérifie l’approche diagonale plus précise du générateur livré.
- **b2c76c5d / 6dcfd346** : le conseil de guerre avait un vrai bouton disponible dans la tente, mais le conducteur continu attendait l’arrivée automatique propre au départ debug. Il marche désormais jusqu’au bouton ; l’objectif du joueur indique la grande tente, en français et anglais.
- **a1a8b3c0 / 93877da4** : une même légende d’accessibilité renouvelle sa ligne au lieu de créer un doublon. Une ligne retirée arrête aussi son animation. Onze tests / 52 assertions du lot légendes réussis. L’horloge QA suit le temps simulé : le coût du rendu logiciel ne doit pas faire expirer prématurément le délai de répétition.
- **493f6bd7** : le prix fort exige la perte du compagnon déterminé par les vrais recrutements et loyautés, et pas toujours celle de Ndèye comme au départ debug. Les autres décès restent stricts. La libération des scènes avant fermeture a supprimé l’abort natif de mutex observé à la fin de V8 et V9 sur ce banc ; V10 finit avec le code 0, avec des avertissements de ressources encore présents.

Les preuves des reprises et journaux sont conservés dans `build/qa-campagne/`. Les films et leurs sources sont séparés des preuves headless. Prochain ordre artistique : finir la prise du fleuve, puis revoir le chapitre 1 et le chapitre 2 dès disponibilité des films complets, avant les lots suivants du tableau.

### Revue native du chapitre 1 et corrections complémentaires

Film `51583973125`, source `52c904a0`, **986,292 s**, 68 repères, sans piste audio. Vue d’ensemble à une image par minute de 0 à 960 s (17 images), puis contrôles ciblés : arrivée 0,5–35 s, duel 299–302 s à 2 images/s, ellipse 948–985 s. Il s’agit d’un échantillonnage sur toute la durée, complété par des fenêtres de mouvement, pas d’une lecture exhaustive de chaque image.

- L’arrivée distingue la nuit des Monts ; le Refuge est chaud et lisible. Le lointain et la végétation restent très stylisés, les huttes souvent uniformes. Le chapitre n’est pas noté 18/20.
- Les trois exercices occupent environ 119–357 s dans ce film. **08debb7f** borne désormais le premier duel imposé à huit tours, contre douze, en conservant la conclusion de Sékou et le joueur debout s’il a tout défendu. Le second duel reste un vrai exercice ; ne pas prétendre avoir supprimé toutes les longueurs du chapitre. Trois tests / 71 assertions du lot entraînement + plaques réussis.
- Les noms et jauges ennemis se mêlent visuellement dans la forêt, notamment vers 480, 540 et 600 s. **Pas encore résolu** : la reproduction avec de vrais contrôles UI en FR/EN, après changement de largeur et de contenu, ne reproduit pas de chevauchement de rectangles (60 assertions). Conserver le constat visuel ; vérifier ensuite la projection réelle et l’encre des textes dans l’arène native, pas uniquement les rectangles.
- Le marchand sourit encore pendant l’annonce de la mort supposée d’Alma (vers 780 s), alors que la réplique porte déjà `humeur=tristesse`. La limite est dans l’expression produite et/ou le visage du modèle, pas dans l’absence de tag. **Ouvert**, ne pas annoncer une correction par simple changement de texte.
- L’ellipse est confirmée : Kamé enfant avant le carton, adulte dans le plan vers 978 s. Le test continu aboutit aussi au bon modèle adulte. Les images d’attaque sont encore à examiner plus finement avant de conclure sur d’éventuels défauts d’appuis.

**cf74ef5a / 442f95cb** : les échecs de CI ont été reproduits puis corrigés sans relever les seuils. Les bâtiments vus au loin utilisent une silhouette légère ; les bâtiments proches conservent leurs formes détaillées. La plaine et les acacias des Savanes adaptent leur subdivision au niveau graphique, le niveau haut restant détaillé. Pic mesuré du niveau moyen aux cinq points de contrôle : **598 789 triangles**, sous le budget de 600 000. Le tas de sacs du Grand Grenier est écarté des places de combat. Les captures n’avancent plus les patrouilles pendant les 250 ms de préparation ; le faux récit du test n’est plus traité comme un vrai StoryDirector. Le test de plan attend la création effective de la caméra après ses trois images de physique de stabilisation.

Lot final correspondant : **35 tests / 28 334 assertions**, cinq scripts, sans erreur de script. Contrôle natif court des **anciens lieux des Monts**, utilisés aussi en compatibilité : [51613051152](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51613051152), source `442f95cb`, réussi et planche revue. Ce n’est pas une nouvelle traversée visuelle complète de la région continue.

La tentative GUT globale locale a atteint sa limite de **600 secondes** avant le bilan final : **incomplète, pas verte**. Son journal signale aussi une reprise de coroutine sur un rideau 2D libéré. L’attente des deux images de départ est désormais attachée au nœud du rideau ; les transitions sont rejouées séparément. La suite générale reste à confirmer par la CI sur la dernière version.

Un lot GUT ciblé a été relancé après détection d’un lancement dans le profil par défaut à la fermeture du profil QA précédent. Les dates des fichiers de partie et de secours n’avaient pas changé ; une vérification d’identité et une relance isolée sont consignées dans `build/qa-campagne/preuves/isolation-controle.json`. Aucune sauvegarde de campagne QA n’a été construite dans l’emplacement du joueur.


### Clôture de la traversée et poursuite des films

**08ae6639** : le rideau 2D attend ses propres images de traitement ; sa libération annule cette attente. Lot isolé transitions/annulation : **10 tests / 48 assertions**, sans erreur de script. La suite générale complète n’est pas encore déclarée verte.

**299034f4 / b087516f** : les films longs peuvent utiliser huit images rendues par seconde, avec le jeu à vitesse 1 et une physique à 60 Hz. Le paramètre existant `audit_fps=8` sélectionne cette cadence pour `campagne` / `session_complete` ; les autres valeurs conservent 24 images/s pour ces films. GitHub a refusé la première version à 26 paramètres de lancement ; la correction réutilise le sélecteur existant et respecte les 25 paramètres. La matrice `restant` comprend les chapitres 2 à 14, le palais et les deux fins alternatives, soit seize films. Les échecs de progression conservent leur vidéo convertie, tout en restant rouges.

Vérifications avant lancement : **9 tests / 39 assertions** du conducteur ; contrôles complets des chapitres 2 et 3 à cadence 8, respectivement **2 439,45 s** et **1 819,35 s** simulées, chacun terminé avec le code 0, `bot.ok=true`, métadonnée de cadence 8. Rapports : `build/qa-campagne/controle-film-8-v2/`. Le premier essai `controle-film-8/` conserve ses métadonnées erronées (24) et n’est pas une preuve de repères corrigés. Un lancement ciblé GUT avait également chargé la configuration générale par défaut et expiré ; le lot 9/39 vient de la relance explicitement ciblée avec `-gconfig=`. Un autre appel avait nommé un fichier de test inexistant et n’avait rien exécuté ; seule la relance sur `test_enemy_plate_dock.gd` compte.

**16693060** : plaques ennemies 3D moins transparentes (fond de 20 % à 42 %) et texte conservé à pleine opacité même hors sélection ; le filet continue de distinguer la cible. La disposition FR/EN reste valide : **1 test / 60 assertions**. C’est une correction de contraste motivée par le film, **pas encore une preuve de résolution du mélange visuel en forêt**. La comparaison native reste à faire.

Nouveau [lot natif de seize films](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51617143132), source **b087516f**, accepté : chapitres 2, 3, 4 et 5 démarrés, suite en file. Les anciens rendus encore en cours `51583973125` et `51599658438` ont été arrêtés en remplacement, après conservation des films terminés du prologue et du chapitre 1. **Aucun succès attribué aux rendus arrêtés.** Les captures à huit images/s servent à diagnostiquer progression, cadrage, rythme et UI ; elles ne suffisent pas à juger la fluidité d’une attaque. Les fenêtres d’animation restent à 24 images/s.

[CI générale finale](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51617251373) lancée sur **b087516f** ; résultat à collecter. La CI précédente avait validé les parcours des bots et l’APK, mais la suite GUT n’avait pas encore rendu son bilan avant remplacement. Les avertissements de ressources à la fermeture restent ouverts.

**Prochaine revue** : chapitre 2 dès disponibilité du film natif, puis chapitre 3 et les lots suivants dans l’ordre du tableau. Pour chacun : examiner la durée complète par échantillonnage, resserrer sur les anomalies, corriger, vérifier fonctionnellement et comparer le rendu. La campagne est fonctionnellement traversée ; sa revue artistique globale reste inachevée. Aucune note de 18/20 n’est validée.


### Reprise suivante — trois tests rouges, Fleuve et défilé des Monts

Kevin autorise désormais une fenêtre et du son si nécessaire. Les contrôles restent headless + Dummy ; les comparaisons locales natives ci-dessous ont ouvert brièvement Godot avec **audio Dummy**, sans modifier le volume système. Aucun son n’a été jugé.

**c4782cf7** : les tests d’itinéraire attendaient encore l’École avant l’ellipse de Kamé et l’ancien Sentier après le prologue. Ils vérifient désormais l’arrivée réelle après le carton, et les Monts continus. Le cache de matériaux du reflet du rêve est classé `I18n.NO_TEXT` : il ne contient aucun texte. Lot initial : **26 tests / 284 assertions**, puis **27 tests / 290 assertions** avec la régression du Fleuve. La CI complète précédente avait **2 962 tests réussis / 2 965** ; ne pas la déclarer verte rétroactivement.

**72b28e2e** : échec du premier trajet du chapitre 9 reproduit en headless à cadence 8. Le voyage vers Itôndo et le festin s’étaient bien joués, mais le dernier point de la piste était doublé. Le conducteur ne reconnaissait pas l’arrivée dans la même région et revenait vers (0,49). Doublon retiré des deux parcours et du générateur. Régression : le dernier objectif du trajet peut être interrompu dès l’entrée dans le rayon réel du déclencheur (0,50), sans modifier son rayon ni la logique du jeu.

Les deux voies sont entièrement rejouées à cadence 8 avec lecture temporisée : **Briser la chaîne 5 861,08 s**, **Racheter le passage 3 526,70 s**, chacune `bot.ok=true`, aucun problème, code 0. Preuves `build/qa-campagne/ch9-sans-doublon-8/`. Le film échoué dure 426,875 s ; son survol à 1 image / 40 s a été examiné sur toute sa durée (11 images), avec début de combat et festin effectivement visibles. Il ne valide pas le reste du chapitre.

**4137a2ef** : la concurrence des rendus est isolée par chapitre pour relancer un seul film sans annuler les autres. [Nouveau film du chapitre 9](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51654972457) en cours sur cette version. [Nouvelle CI générale](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51654847794) lancée sur `4137a2ef`, résultat GUT encore attendu à ce point.

**Chapitre 2, revue native** : film de **2 439,875 s**, source `b087516f`, audio absent. Proxy de lecture 962×444 à vitesse inchangée, original 1170×540 conservé. Survol 0–2400 s par pas de 200 s (13 images), fenêtre 1380–1420 s par pas de 10 s (5 images), dialogues Ramata/Ngando/départ à 260/540/2330 s et raccord 2390–2430 s. Ce n’est pas une inspection de toutes les images. Les ambiances matin/soir et l’arrivée de Sika enfant à la Source se lisent ; les combats de chasseurs occupent une longue séquence. Leur durée sous la stratégie du bot ne suffit pas à rééquilibrer les ennemis du joueur.

**64bff8fc / 9a1fe683** : le premier combat du défilé était masqué par `stele_passe_2`, puis par deux pins placés très près de la caméra. La stèle et ces deux arbres sont déplacés ; les troncs solides suivent les mêmes déplacements que leurs modèles. Les générateurs conservent les corrections. Le chapitre 2 corrigé est rejoué intégralement : bot réussi, code 0, arrivée à la Source ; ce contrôle fonctionnel passe le carton et ne compte pas comme un nouveau film continu.

Comparatif **natif local Metal**, 1170×540 : quatre alliés, vrai tour de Kamé atteint en utilisant Défendre pour les alliés précédents, vrai menu de lance, même matrice de caméra avant/après, monde figé entre les deux prises. Il s’agit d’un état construit pour comparer le cadrage, pas d’une traversée. [Avant](../qa/captures/campagne-2026-12-24/monts-passe-avant.png), [après](../qa/captures/campagne-2026-12-24/monts-passe-apres.png), [métadonnées](../qa/captures/campagne-2026-12-24/monts-passe-comparaison.json). Les deux images sont relues : Kamé et les deux adversaires dégagés après correction. La première tentative d’AVI local avait produit un fichier vide malgré le code 0 : **échec d’encodage conservé**, remplacé pour cette preuve par des PNG lus directement depuis le rendu.

**84805f33** : contrôle du premier menu sans passe manuelle de mise en page. **4 tests / 251 assertions** du lot interface aérée réussis. L’impression initiale de débordement à droite était un faux positif de l’aperçu réduit : l’agrandissement du PNG confirme les libellés complets. Aucun déplacement de menu n’est livré pour ce faux positif.

**Chapitre 3, première revue native** : film de **1 819,75 s**, source `b087516f`, audio absent. Proxy de même durée ; 11 images de survol sur toute la durée, puis fenêtre 1720–1800 s (5 images) autour du mensonge et de l’ellipse. La Source, l’intérieur des soins et la gorge se distinguent ; les plaques du groupe de chiens sont séparées dans les images examinées. La quête de la jarre annonce encore un geste par une parenthèse : le port visible de l’objet n’est pas validé. Un plan de l’ellipse doit encore être inspecté plus finement avant de conclure à un éventuel doublon de personnage. La fin du chapitre 4, les autres routes et la fluidité ne sont pas validées par ce survol.

Ordre de poursuite : terminer les fenêtres ciblées du chapitre 3, revoir le chapitre 4 (film en téléchargement), puis 5–14 et fins. La note 18/20 reste un objectif ; les captures dégagées ne suffisent pas à l’attribuer au jeu entier.


### Source — échange protégé et combats sans silhouettes en double

**0df6ce9e** : le détail natif de l’ellipse (extrait 1752–1764 s du film du chapitre 3, six images à 0,5 image/s) montre un enfant figurant passant au premier plan pendant l’échange d’Aya et Sika. Ce n’est pas une preuve d’un héros créé en double par le moteur. Les deux enfants de décor cèdent désormais la place pendant `ch3.etape=mensonge`, puis conservent leurs règles normales ailleurs. Répliques et conséquences inchangées. État construit joué jusqu’à la vraie réplique d’Aya : Sika et Aya visibles, les deux enfants figurants masqués ; [capture native locale relue](../qa/captures/campagne-2026-12-24/source-mensonge-apres.png), [contrôle](../qa/captures/campagne-2026-12-24/source-mensonge-controle.json). Le geste de la clé et le port de la jarre restent des limites artistiques ouvertes.

**Chapitre 4, première revue du film complet** : source `b087516f`, **2 524,5 s**, audio absent. Survol 0–2400 s par pas de 200 s (13 images), puis images 8/1344/2440 s : Sika adulte dans la gorge, contenu du coffre encore décrit par une parenthèse, dialogue du départ. Le soir de Kossa et la pluie se distinguent ; les autres combats de la région sont lisibles dans les plans examinés. Au combat de Kossa, des habitants se promenaient dans l’arène ; deux corps de soldats du dialogue restaient également visibles près des combattants.

**9c671d51** : les figurants de `VillageLife` à moins de 12 m du centre du combat sont écartés dès son entrée, sans supprimer les personnages de récit ni la vie plus lointaine. Leur position de ronde ne les fait pas réapparaître au tri suivant ; le choix normal de population reprend à la sortie. Application à toutes les régions 3D qui utilisent `VillageLife`. Régression sur la vraie rencontre `soldats_kossa` : échec reproduit avant correction ; une première version révélait encore la porteuse au tri suivant, corrigé en stabilisant sa position écartée. **10 tests / 1 665 assertions** du lot population réussis, avec avertissements de ressources encore ouverts.

**55963ace** : liaison explicite `combat=soldats_kossa` pour les deux soldats de dialogue, dans Kossa historique et la région continue, conservée par le générateur. Ils s’effacent pendant leur combat et reviennent après une fuite ; la cheffe reste présente. Défaut reproduit par une assertion en échec avant correction. Lot final : **10 tests / 1 668 assertions**, sans erreur de script ; les comptes recoupent le lot précédent. [État natif corrigé relu](../qa/captures/campagne-2026-12-24/kossa-combat-apres.png), [contrôle](../qa/captures/campagne-2026-12-24/kossa-combat-controle.json) : trois ennemis de combat, pas de figurant de population dans l’arène, les soldats de dialogue sont masqués. Les captures n’établissent ni une traversée humaine ni l’absence de fuite mémoire.

Les chapitres **3 et 4 corrigés sont rejoués entièrement**, chacun code 0, bot réussi, aucun problème de progression ou erreur de script dans le rapport. Preuves `build/qa-campagne/source-foule-finale/`. Ces contrôles fonctionnels utilisent le bot ordinaire qui peut passer les cartons : ils ne remplacent pas les films de revue à lecture temporisée.

**Chapitre 5, survol initial** : film source `b087516f`, **3 930,75 s**, audio absent ; vue d’ensemble à 0/333/667/1000/1333/1667/2000/2333/2667/3000/3333/3667 s. La silhouette de Kélenga, les palettes jour/nuit et les groupes ennemis se distinguent. La lisibilité nocturne du Grand Grenier et ses premiers plans doivent être examinés plus finement avant toute correction ; le survol ne valide pas toute la mise en scène du serment ni les menus humains.

État des contrôles généraux à ce point : 2 111 JSON valides, 5 009 textes anglais complets, 1 674 fichiers de code à 400 lignes ou moins, 16 tests Python QA réussis. CI `51654847794` encore en cours (source `4137a2ef`, antérieure aux corrections de population) ; rendu distant court `51655570014` réussi (source `64bff8fc`, antérieur aux deux pins). Les preuves natives locales versionnées incluent les corrections plus récentes. Nouveau film du chapitre 9 toujours en cours, donc pas encore déclaré réussi ni relu.


### Grenier — personnages lisibles dans une salle nocturne

**5e8c41dc** : le remplissage de combat accepte un réglage local, limité ici aux deux rencontres du Grand Grenier (`caves`, `tour`). Énergie 1,8 au lieu de 0,55 ; même lumière, même portée, calque des personnages uniquement, aucune ombre ajoutée. Ni l’ambiance de la salle ni les autres arènes ne sont éclaircies. Les essais à 0,9 et 1,2 apportaient peu ; la comparaison à 5 servait seulement au diagnostic et n’est pas livrée. Les prises finales attendent huit rendus par réglage.

États construits natifs, vraie équipe, tour de Kamé, vrai menu, caméra identique dans chaque paire, pause photo et audio Dummy : [caves avant](../qa/captures/campagne-2026-12-24/grenier-caves-avant.png), [après](../qa/captures/campagne-2026-12-24/grenier-caves-apres.png), [contrôle](../qa/captures/campagne-2026-12-24/grenier-caves-controle.json) ; [tour avant](../qa/captures/campagne-2026-12-24/grenier-tour-avant.png), [après](../qa/captures/campagne-2026-12-24/grenier-tour-apres.png), [contrôle](../qa/captures/campagne-2026-12-24/grenier-tour-controle.json). Les quatre images sont relues. Ce n’est pas un nouveau film complet. Lot peaux/métriques/arrivée : **21 tests / 420 assertions réussis**, aucun échec ni erreur de script dans ce lot.

La fenêtre finale du film du chapitre 5 est également examinée à 3840/3860/3880/3900/3920 s : Massamba, rassemblement du serment, Assiatou, échange de Kamé et Koffi, puis vision des Lacs. Le relief des visages au Grenier était à reprendre ; les gestes encore décrits entre parenthèses et les cadrages des autres tours restent à inspecter. Aucun 18/20 n’est attribué.

**CI générale `51654847794` terminée** : 2 965 tests réussis sur 2 966, les trois rouges initiaux sont corrigés. Le seul échec concerne l’attente trop courte du plan d’arrivée. **3a280d09 / 1b0030ad** attendent la vraie caméra plutôt que huit images de physique ; contrôle exact isolé : **1 test / 10 assertions**, réussi, avec avertissements de ressources à la fermeture. Un premier lancement ciblé n’avait exécuté que les deux anciens scripts (27 tests) ; il ne valide pas ce correctif. Un lancement intermédiaire a révélé le type manquant du retour GUT, corrigé avant le contrôle exact. [Nouvelle CI générale](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51660603527) sur `1b0030ad`, résultat encore attendu. Suite GUT complète locale relancée après le réglage du Grenier ; ne pas confondre ces versions.

**Chapitre 6, premier survol** : film natif source `b087516f`, **3 613 s**, 8 images/s, audio absent. Proxy à durée inchangée, treize images de 0 à 3600 s par pas de 300 s : Mbanda, rizières, îlot, vieux puits, camp et montée se distinguent ; les dialogues et les tours d’attaque nécessitent une inspection ciblée. Le bot termine le chapitre, sans problème de progression rapporté. La pirogue et les soins sont encore en partie décrits par le texte ; l’image à 1800 s ne suffit pas à prouver que Coumba est bien cadrée. Revue ciblée à poursuivre, puis chapitres 7 à 14 et fins dès réception de leurs films.


### Lacs — recrues présentes et un seul Owona dans l’arène

**cf1dabc8** : dans une région qui reste chargée, les entrées/sorties de l’équipe n’actualisaient pas les compagnons 3D. Coumba était bien dans l’équipe de combat mais absente de l’exploration jusqu’à une reconstruction du lieu ; sa réplique sur la pirogue était filmée sur Sika. Le routage des événements d’équipe prévient maintenant l’hôte 3D dès le recrutement ou le départ. Les corps déjà présents sont conservés ; la limite de compagnons et leur effacement face aux acteurs de récit restent respectés. Le premier recrutement fonctionne aussi quand le héros était seul.

Reproduction avec les anciens scripts dans une copie QA à profil/cache séparés : **2 tests en échec, quatre assertions**, puis **11 tests / 38 assertions réussis** après correction (lot compagnons et garde des événements). Ce lot garde des avertissements d’objets/ressources à la fermeture. Aucune sauvegarde du joueur n’est utilisée.

**fe39ad5a** : plan rapproché de Coumba sur la vraie réplique de la pirogue, pour que l’épaule de Sika ne prenne plus le premier plan. [Avant](../qa/captures/campagne-2026-12-24/lacs-coumba-avant.png), [après](../qa/captures/campagne-2026-12-24/lacs-coumba-apres.png), [contrôle avant](../qa/captures/campagne-2026-12-24/lacs-coumba-avant.json), [contrôle après](../qa/captures/campagne-2026-12-24/lacs-coumba-apres.json). État construit natif, dialogue réel, un événement de recrutement ajouté au banc pour reproduire le raccord dans le même lieu ; ce n’est pas le film complet d’une nouvelle traversée. Images relues. Le toucher de la coque reste décrit par le texte et n’est pas prétendu animé.

**b3da9829** : les profils `owona_brume` et `owona_lacs` déclarent leur identité narrative `owona`. Son corps posé cède ainsi sa place au corps de combat dans les deux choix, puis revient pour le dialogue. Reproduction : les deux assertions d’absence échouaient ; **1 test / 6 assertions** réussi après correction. Le film original à 3500 s montrait le corps immobile à côté du combattant. Sa fin a été inspectée à 3500/3525/3550/3575/3600 s : duel, confrontation, retour à Mbanda, Bintou et carton. Le modèle d’Owona en combat et celui du dialogue ont encore des tenues distinctes ; ce correctif retire le doublon, sans prétendre harmoniser leurs tenues.

Rejeux complets après ces correctifs, audio Dummy, sans fenêtre : chapitre 5 **67,02 s réelles**, Lacs Brume **67,58 s**, Lacs Jour **71,62 s** ; trois codes 0, bots réussis, aucune erreur de script ni problème de progression relevé. Rapports `build/qa-campagne/lacs-compagnons-final/`, source de production `b3da9829` avec le plan rapproché encore local au départ (ensuite `fe39ad5a`). Le bot ordinaire peut passer les cartons : ces réussites ne remplacent pas une revue artistique en continu.


Contrôle natif final d’Owona : [Brume](../qa/captures/campagne-2026-12-24/lacs-owona-brume.png), [Jour](../qa/captures/campagne-2026-12-24/lacs-owona-jour.png), [contrôle Brume](../qa/captures/campagne-2026-12-24/lacs-owona-brume.json), [contrôle Jour](../qa/captures/campagne-2026-12-24/lacs-owona-jour.json). Deux états construits, vraie rencontre jouée jusqu’au choix de Sika, menu réel, son Dummy ; images relues, le corps narratif d’Owona est absent dans les deux prises. Les avertissements de ressources à la fermeture persistent. Ces images ne remplacent ni les trois rejeux fonctionnels ni la revue de tous les tours du duel.


### Raccords communs — corps livrés et identités des duels

**54b2534f** : six profils sans `figure` utilisaient encore une capsule alors que leurs corps étaient déjà livrés : Néné, Ekwalla, Pa Eboa, Tamo, Yandé et son profil d’éclaireuse. Les profils sont reliés à leurs modèles existants, sans nouveau fichier artistique ni changement des règles ou statistiques de combat. Reproduction : **12 assertions en échec** sur la vraie fabrique `BattleFigure`. [Banc neutre avant](../qa/captures/campagne-2026-12-24/profils-modeles-avant.png), [après](../qa/captures/campagne-2026-12-24/profils-modeles-apres.png), [contrôle avant](../qa/captures/campagne-2026-12-24/profils-modeles-avant.json), [contrôle après](../qa/captures/campagne-2026-12-24/profils-modeles-apres.json). Images natives relues ; six capsules deviennent six corps squelettiques existants. Ce banc n’examine pas leurs attaques.

Onze identités narratives sont également explicitées pour les profils d’entraînement de Ndèye/Tano/Ahou/Tidiane, les quatre adversaires des deux points de vue du duel des jumeaux, Yandé éclaireuse, Modou et Kouassi au siège. Tests sur les vrais lieux, avant/pendant/après suspension : défauts reproduits pour les sept premiers participants hors jumeaux et les quatre adversaires du duel. Deux premières tentatives du nouveau test des jumeaux avaient une erreur de typage du tableau conditionnel ; seule la troisième reproduction, sans erreur de script, prouve les quatre absences manquantes. Lot final modèles et distribution : **22 tests / 1 870 assertions réussis**.

**3ab1b48f** : un ancien test supposait encore le modèle de Yandé inexistant. La suite longue le signale après le raccord des données ; il exige désormais le vrai modèle disponible et conserve la peinture 2D `figure_2d=yande`. Contrôle isolé : **5 tests / 23 assertions**, réussi. Le journal de la suite longue conserve son échec initial ; il ne valide pas la branche entière dans son état courant.

Prises natives dans les vrais décors, menus réels et acteurs de récit effacés pendant le combat : [Yandé](../qa/captures/campagne-2026-12-24/identite-yande.png), [point de vue Kamé](../qa/captures/campagne-2026-12-24/identite-jumeaux_kame.png), [point de vue Sika](../qa/captures/campagne-2026-12-24/identite-jumeaux_sika.png). Contrôles JSON à côté des PNG. Les premières prises laissaient un dialogue d’arrivée du banc visible ; elles sont écartées dans `build/qa-campagne/identites-regions/prises-dialogue-a-ecarter/`. Les prises retenues marquent explicitement les arrivées du banc comme déjà lues, puis vérifient qu’aucun récit n’est actif avant de lancer le combat. Ce sont des états construits, pas des traversées humaines. Le combat dans l’eau du Gué est à examiner en mouvement : la cote du gué est volontairement sous l’eau, donc la seule image ne prouve pas une erreur de sol.

Estimation statique à distance de la caméra, niveau haut uniquement : environ 0,99–1,03 million de triangles pour Yandé, 0,58 million pour chaque point de vue du duel. Le total de toute la carte sans distance, conservé dans les prises écartées, n’est pas le coût affiché. Aucune mesure de fluidité sur téléphone. Les avertissements d’objets et de ressources persistent à la fermeture de certaines prises.

Les courts AVI natifs locaux fonctionnent à nouveau dans un fichier temporaire : contrôle `ffprobe`, 56 images / 7 s à cadence fixe de 8, vidéo MJPEG 1170×540. Les anciens AVI vides restent des preuves invalides ; leur cause n’est pas établie. Un combat complet de Yandé à vitesse normale et 24 images/s fixes est lancé pour examiner gestes, attaques et impacts du modèle raccordé, sans audio écouté ; résultat encore attendu à cette entrée du journal.


### Duel complet de Yandé et films locaux — suite du 24 décembre

`fd9b83e4` raccorde le profil éclaireuse à ses deux dagues visuelles en garde. `39325383` pose le cadrage de défense avant l’approche des attaques ennemies au sol à une cible ; les bonds, groupes, 2D et le duel spécial de Kamé conservent leurs chemins existants. Reproduction initiale : deux tests en échec, dagues absentes et corps sortant en bas du cadre. Régression élargie : 27 tests / 1 105 assertions réussis ; après choix final de l’angle à 65°, 4 tests / 83 assertions réussis, avec séparation des têtes au contact. Ces comptes se recouvrent.

Film natif du duel entier à vitesse 1 : 103,5 s, 24 images/s, sans audio. Approche et contact examinés à 76/78/80/82/84 s : les corps restent visibles, le contact se lit mieux. Un essai à 30° gardait les corps dans l’image mais superposait leurs silhouettes ; il n’est pas retenu. Les résultats complets avant/après sont identiques (13 tours, victoire et reddition), sans modification des règles. Les journaux gardent des avertissements de ressources à la fermeture ; ce n’est pas un bilan moteur sans avertissement. Fichiers locaux : `build/qa-campagne/yande-duel/`.

La CI générale **51660603527**, source `1b0030ad`, est réussie. Elle précède les derniers raccords et ne les valide pas. Nouvelle CI générale **51667500973** lancée sur `39325383`, résultat à attendre. La suite locale longue a atteint sa limite de 1 800 s : elle n’est pas déclarée réussie ; son ancienne assertion sur Yandé est corrigée et repassée isolément par `3ab1b48f`.

Films natifs locaux sur code et données figés `2b91211e` : chapitre 7 terminé, 4 688,625 s à 8 images/s (437,43 s réelles) ; chapitre 8 terminé, 3 169,75 s (354,61 s réelles). Les deux sessions et bots sont réussis. Les MP4 de revue n’ont pas de piste audio. Les modèles et identités raccordés sont inclus ; le nouveau cadrage et les dagues de Yandé ne le sont pas. Douze vues générales du chapitre 7 et sa fin à 4640/4650/4660/4670/4680 s sont examinées. La mine profonde reste constituée d’abris et de parois provisoires ; les gestes du serment sont encore décrits et non joués. Ces défauts restent à traiter. Revue du chapitre 8 en cours ; aucun 18/20 n’est attribué.

Comparaison du contact à 80 s : [avant](../qa/captures/campagne-2026-12-24/yande-contact-avant.png), [après](../qa/captures/campagne-2026-12-24/yande-contact-apres.png), [contrôle](../qa/captures/campagne-2026-12-24/yande-contact-controle.json).


### Mine du chapitre 7 et présence de Yandé — deuxième passe

`e3d1de55` évite l’appel à l’autoload graphique non exécutable pendant la cuisson dans l’éditeur ; le jeu conserve son choix de finesse. `b506ac13` retire les trois abris de chaume de la mine profonde et utilise les pièces déjà livrées des Collines : roches, scories, rails, wagon abandonné et front de taille. Sol de terre grise, parois ardoisées, supports de lampes et ambiance minérale ; ni déclencheur ni route ni rencontre déplacés. La lumière est recalculée puis allégée à 137 749 octets, deux tranches. La cuisson a émis des avertissements Metal « timeout waiting for fence » ; elle ne constitue pas un calcul sans erreur. Le rendu natif final est relu et les chemins de tous les utilisateurs cuits sont vérifiés par les tests. Les avertissements de ressources à la fermeture persistent sur les prises natives.

[Mine avant](../qa/captures/campagne-2026-12-24/mine-galerie-avant-entree.png), [après](../qa/captures/campagne-2026-12-24/mine-galerie-apres-entree.png) ; [veine avant](../qa/captures/campagne-2026-12-24/mine-galerie-avant-veine.png), [après](../qa/captures/campagne-2026-12-24/mine-galerie-apres-veine.png). Caméra d’exploration du jeu et positions construites identiques ; contrôles JSON à côté des PNG. La salle reste vaste et une galerie artistique dédiée demeure souhaitable. Cette passe de réemploi n’est pas déclarée au niveau 18/20. Rejeu fonctionnel complet du chapitre 7, sauvegarde et relecture : **réussi en 59,4 s réelles**, aucun problème de progression ou erreur de script. Un premier lancement restreint avait fini le parcours mais ne pouvait écrire le profil QA : écarté ; aucune modification du système de sauvegarde du jeu.

`8ce01d7d` pose Yandé pendant sa rencontre et ses dernières répliques après Bakary, pour les anciens lieux et la région continue. Avant, son nom s’affichait sur une image de Sika faute de corps narratif ; la revue du film à 3090 s l’a confirmé. Les poses sont bornées à leur scène, absentes en exploration et soumises à l’effacement normal pendant le combat. Plans rapprochés pour la présentation et la conclusion. Reproduction : **8 assertions sur 16 en échec** ; après correction, **16/16 réussies**. Régression élargie finale, lumière + modèles + approches + distribution : **30 tests / 24 941 assertions réussis** (elle englobe les contrôles isolés, ne pas additionner). [Réplique après Bakary avant](../qa/captures/campagne-2026-12-24/yande-recit-avant-brulee.png), [après](../qa/captures/campagne-2026-12-24/yande-recit-apres-brulee.png) ; [présentation après](../qa/captures/campagne-2026-12-24/yande-recit-apres-rencontre.png). États construits reproduisant les vraies répliques et les vrais décors, pas une traversée humaine.

Chapitre 8, source filmée `2b91211e` : onze vues générales, la séquence du fromager à 1080/1095/1110/1125 s et la conclusion à 3090/3105/3120/3135/3150/3165 s sont examinées. La vision reste en partie textuelle ; plusieurs gestes de soins, de défaite et de serment restent à jouer. La finesse des matières de Yandé et le cadrage de Ndèye pendant sa réponse restent à reprendre. Le raccord des corps ne suffit pas à valider ses animations.

CI générale **51667500973** : nouveaux échecs des anciens bots **chapitre9** (limite 1500 s, serment final) et **chapitre11** (800 s, nuit finale), sans erreur de script repérée dans leurs journaux. Les variantes régionales du chapitre 9 sont réussies dans cette CI. Diagnostic local en cours avec une limite temporairement étendue uniquement dans un banc ; aucune limite de production augmentée à cette entrée du journal. Les films locaux des chapitres 9 à 14 sont lancés sur la source figée `39325383`, avec assets liés : ils ne contiennent pas la nouvelle mine ni les nouvelles poses narratives de Yandé.


### Diagnostic résolu des délais QA

Les anciens parcours terminent normalement, sans erreur de script ni objectif absent : chapitre 9 **1 528,37 s simulées**, chapitre 11 **808,87 s**. Le banc de diagnostic a vu les scènes continuer à 1500/800 s et atteindre leur vraie fin ; aucun blocage contourné. Marges des seuls bots portées respectivement à **1800/1000 s**, attentes de drapeaux, sac, trajets et sauvegarde conservées. Rejeux avec les données normales, sans prolongation injectée : réussis. [Contrôle](../qa/captures/campagne-2026-12-24/bots-anciens-ch9-ch11-controle.json).

Le film natif régional du chapitre 9 source `39325383` s’est également arrêté à sa limite générale de **6000 s**, juste après la réplique d’Ekwalla au serment ; il n’est pas validé. Proxy conservé sous `revue-incomplete-proxy.mp4`. Un défaut de rapport écrivait `terminee=true` dans cette branche d’échec, malgré le code 1 et `bot={}` ; le contrôle aval rejetait déjà ce film. Corrigé pour écrire explicitement `false`. Option QA `--limite-film=6600` ajoutée, bornée à quatre heures, défaut inchangé à 6000 s. Contrôle réel interrompu à 1 s : code 1, `terminee=false`, bot vide. Régression : **10 tests / 44 assertions GUT**, plus **3 tests Python** du contrôle aval, réussis.

Rejeu régional temporisé à 8 images/s avec marge 6600 : **réussi en 6066,083 s simulées**, bot et sauvegarde réussis, aucune cinématique passée. C’est un contrôle headless, pas un film validé ; le nouveau rendu natif complet reste à produire et examiner. Ces changements concernent la QA, pas les temps ou règles du jeu. La CI antérieure conserve ses deux échecs historiques ; une nouvelle exécution est nécessaire pour confirmer le lot complet.


### Colosse : lecture des cibles et retrait visible

`11550ed1` sépare Bilé du Colosse en 3D seulement (`positions_3d`, Bilé à `[4.1, 0, -2.5]`) et porte le remplissage des personnages à 1,8 dans la chambre. La disposition 2D et la lumière du décor restent conservées. [Menu avant](../qa/captures/campagne-2026-12-24/colosse-avant.png), [candidat retenu](../qa/captures/campagne-2026-12-24/colosse-apres.png) ; candidat natif aux mêmes valeurs que les données livrées. Régression placement / matières / cadrage : **30 tests / 541 assertions réussis**. Rejeux fonctionnels entiers après ce placement, avant le dernier correctif de retour : chapitres 7 et 8 **réussis en 66,49 / 64,14 s réelles**, sauvegardes relues, aucune erreur de script ni objectif absent.

Film du combat complet construit : **378,875 s, 24 images/s, 62 tours, victoire**. Équipe issue du départ direct chapitre 7 ; ce n’est pas le parcours réel jusqu’au boss. Onze vues générales de 0 à 350 s sont examinées ; la prise confirme la séparation de Bilé et la lisibilité du métal. Elle montre également une sortie du Colosse par la gauche pendant son retrait, après le contact sur Abena. Les toutes premières images sont celles de la construction du banc et ne prouvent pas un défaut d’arrivée du jeu.

`999ec308` garde le plan de défense jusqu’au retour de l’attaquant, avant de reprendre le plan de base. Le nouveau test mesurait **339 projections hors cadre** avant la correction ; il est désormais réussi. Les tests de Yandé projettent maintenant la position réellement animée de la figure, au lieu de sa position de formation. Régression élargie : **28 tests / 1 110 assertions**, tous réussis (recouvre les suites ciblées précédentes). Relecture native de l’attaque sur Abena, 16,625 s à 24 images/s, images 0/2/4/6/8/10/12/14/16 : approche, contact et retour restent dans le cadre. Action rejouée avec le vrai directeur, sans appliquer de dégâts ; ce n’est pas un deuxième combat complet. [Retour avant](../qa/captures/campagne-2026-12-24/colosse-retour-avant.png), [après](../qa/captures/campagne-2026-12-24/colosse-retour-apres.png), [contrôle et limites](../qa/captures/campagne-2026-12-24/colosse-controle.json). Les deux images ne sont pas des instants parfaitement synchronisés.

La suite GUT de la CI **51667500973**, source `39325383`, est finalement **réussie**. Les deux anciens bots de ce run restent en échec historique à leurs anciens délais ; les nouveaux délais sont validés localement. Nouvelle CI complète **51672658547**, source `999ec308`, lancée après les commits du Colosse. Nouveau film natif intégral chapitre 9 en production sur code figé `999ec308`, limite 6600 s. Film chapitre 10 source `39325383` terminé : **5131,875 s**, bot et sauvegarde réussis ; douze vues générales examinées. Défauts à traiter : Tamo parfois absent du cadre quand il parle, végétation haute qui masque une parade vers 4500 s ; les dialogues et la fin restent à examiner finement. Aucun 18/20 n’est attribué.


### Compagnons parlants et cour du fort — suite du 24 décembre

**e8785e00** : un allié actif au-delà des deux suiveurs habituels passe dans le groupe visible quand il parle ; les corps déjà présents restent à leur place, le cache des visages est renouvelé et l’ordre normal revient à la fin. Une coupe sur le nouveau locuteur évite de montrer le remplacement pendant une glissée. Le suivi s’arrête pendant les répliques. La relecture animée a révélé que cela ne suffisait pas : la caméra pénétrait la tête de Ndèye, voisine de Tamo. Le dégagement considère maintenant les volumes de tête animés des autres acteurs, en complément des triangles statiques du décor. La tentative de filtrer les seuls figurants d’ambiance a été écartée, car elle ne corrigeait pas cette cause.

Régression finale : **38 tests / 189 assertions**, tous réussis. Échange Ayissi → Tamo extrait du vrai texte et filmé sur état construit : **10,292 s, 24 images/s**, son Dummy. Plans à 4/6/8 s relus ; Tamo reste lisible et les compagnons habituels sont rétablis. [Avant](../qa/captures/campagne-2026-12-24/tamo-dialogue-avant.png), [après](../qa/captures/campagne-2026-12-24/tamo-dialogue-apres.png). Ses matières brillantes, les gestes encore décrits et le large d’Ayissi restent à améliorer. Ce n’est pas un essai humain ni une validation artistique complète du chapitre.

**1b50820c** : l’obstacle du fort, d’abord supposé végétal dans le survol, est identifié comme le **toit de `case_fort_1`**. La maison rejoint le bord nord-ouest de la cour ; le générateur et les données livrées concordent. Les angles de combat habituels restent conservés. Régression spatiale : **1 test / 2 assertions**, 12 cadrages, **14 intrusions dans les volumes de la maison avant, zéro après**. Vérification native des trois attaquants contre les quatre alliés avec les données de production, sans déplacement injecté : 12 prises, zéro obstacle proche selon le contrôle conservateur. Les deux LOD statiques sont inclus dans ce contrôle ; il ne mesure pas un coût GPU. Images voisines du contact relues : [toit avant](../qa/captures/campagne-2026-12-24/fort-toit-avant.png), [après](../qa/captures/campagne-2026-12-24/fort-toit-apres.png), [tir avant](../qa/captures/campagne-2026-12-24/fort-archer-avant.png), [après](../qa/captures/campagne-2026-12-24/fort-archer-apres.png). [Contrôles et limites](../qa/captures/campagne-2026-12-24/tamo-fort-controle.json). Quelques bancs natifs avertissent encore de ressources retenues à leur fermeture.

Les deux parcours régionaux du chapitre 10 ont de nouveau réussi après le déplacement de la maison et l’arrêt des compagnons : **75,39 / 58,55 s réelles**, sauvegardes relues et aucune erreur de script. Ces moteurs étaient déjà lancés avant le dernier raffinement des volumes de tête ; ce dernier est couvert par la régression et la prise native ci-dessus, pas par ces deux parcours figés en mémoire.

**Films disponibles** : chapitre 9 source `999ec308` achevé et contrôlé, **6066,5 s**, bot et sauvegarde réussis ; douze vues générales de 0 à 6050 s examinées, dont l’arrivée aux Hautes Terres. Les chapitres 10 à 14 régionaux source `39325383` sont également achevés avec bots réussis. Chapitre 11 : **3341,875 s**, douze vues générales de 0 à 3300 s examinées. Défauts à traiter : plans de contact traversés par un volume de hutte vers 600 s, locuteurs encore hors champ (pêcheur du chapitre 9, Nafi dans la fin du 11), expressions et gestes surtout textuels. Ces vues ne remplacent pas une revue serrée des séquences. Palais et variantes de fins restent à filmer/revoir.

CI **51672658547** sur `999ec308` : tous les bots exécutés réussis, notamment les anciens chapitres 9 et 11 ; GUT et le film lance sont encore en cours à ce relevé. Cette CI précède les deux commits ci-dessus. L’objectif 18/20 reste ouvert ; aucun son jugé, aucun test téléphone.


### Chapitre 9 : l’aveu a ses interlocuteurs

**a33516d1** pose Étondè, Ndjock et le pêcheur pendant l’aveu, puis le pêcheur au départ de l’assaut, dans la région et les anciens lieux. La pose lointaine de Ndjock reste réservée à sa quête hors de cette discussion. Le générateur reprend les acteurs des lieux sources ; les participants sont séparés des emplacements des compagnons. Les arguments et réponses sont cadrés de près. Modou reste une parole rapportée : son texte filme la réaction d’Étondè, sans le faire apparaître sur place. Aucun choix, dialogue ou effet de fin réécrit.

Le nouveau test reproduisait **14 échecs sur 16 assertions** avant correction. Suite finale : **56 tests / 865 assertions réussis**. Le premier essai élargi dans la copie QA ne trouvait pas `.github/workflows/ci.yml` ; le dossier a été raccordé et la suite relancée, sans modifier le test. Comparaison native de répliques extraites : **27,125 s à 24 images/s**, état construit, les sept vues 0/4/8/12/16/20/24 s relues dans la version finale. Les deux réponses alternatives sont montrées successivement uniquement dans ce banc, qui ne prétend pas constituer une décision jouée. [Étondè avant](../qa/captures/campagne-2026-12-24/fleuve-aveu-etonde-avant.png), [après](../qa/captures/campagne-2026-12-24/fleuve-aveu-etonde-apres.png), [Ndjock](../qa/captures/campagne-2026-12-24/fleuve-aveu-ndjock-apres.png), [pêcheur avant](../qa/captures/campagne-2026-12-24/fleuve-aveu-pecheur-avant.png), [après](../qa/captures/campagne-2026-12-24/fleuve-aveu-pecheur-apres.png), [contrôle](../qa/captures/campagne-2026-12-24/fleuve-aveu-controle.json). Les gestes de pirogue et de couteau, les expressions et les matières restent à travailler.

Les deux parcours régionaux ont réussi pendant la mise au point (**107,60 / 51,05 s réelles**, sauvegardes relues, aucune erreur de script), avant les dernières positions et plans rapprochés. Leur rejeu sur le placement final est en cours. Les parcours 10 Hospitalité / Renvoi et Lacs Brume, déjà lancés avant le dernier raffinement des têtes, sont terminés et réussis en **75,39 / 58,55 / 68,43 s**.

Chapitre 12 source `39325383` : survol complet **1345,75 s**, douze vues de 0 à 1320 s. Points ouverts : chambre d’Aya très noire, Awa et le messager filmés sur Kamé dans certaines répliques, prison sombre et peu spécifique. La présence des alliés en réserve est en cours de correction ; le messager demande sa propre pose de scène. Trois fins en production sur code figé `64ddcec8` : première fin Prix fort achevée et contrôlée, revue artistique encore à faire.


### Réserve de l’équipe, Nafi et Awa

**ae1d802a** étend les corps de dialogue aux compagnons déjà recrutés dans la réserve de l’équipe actuelle. Les actifs, la réserve et les réglages de combat ne changent pas ; seuls les deux corps affichés pendant la réplique donnent priorité au locuteur. Le héros seul avec un compagnon en réserve conserve zéro suiveur en exploration et peut l’écouter quand il parle. Inconnus, personnages partis et doublons déjà posés par le récit restent exclus. Régression : **14 tests / 67 assertions réussis**.

Prises avant/après sur états construits : échange du feu du chapitre 11, **11,917 s à 24 images/s**, quatre répliques (Ndèye, Tidiane, Nafi, Coumba), images 0/2/4/6/8/10 s relues. Avant, Ndèye, Nafi et Coumba filmaient Kamé ; après, chaque locuteur a son propre cadre. [Nafi avant](../qa/captures/campagne-2026-12-24/nafi-reserve-avant.png), [après](../qa/captures/campagne-2026-12-24/nafi-reserve-apres.png). Échange des toits du chapitre 12, **12,375 s à 24 images/s** : Awa était remplacée par Kamé. Sa présence est corrigée ; **9174250d** impose aussi un plan rapproché pour sa réponse finale, afin de la garder au premier plan. Prise finale à 8/10/12 s relue. [Avant](../qa/captures/campagne-2026-12-24/awa-reserve-avant.png), [après](../qa/captures/campagne-2026-12-24/awa-reserve-apres.png), [contrôles et limites](../qa/captures/campagne-2026-12-24/compagnons-reserve-controle.json). Composition de combat vérifiée inchangée dans les deux prises. Gestes de galette et Voile encore textuels ; la cohérence de la nuit sur les toits reste à examiner.

Les deux variantes du chapitre 9 sont maintenant rejouées sur le placement final : **100,06 / 49,48 s**, progression et sauvegardes réussies, aucune erreur de script. Ce rejeu a commencé sur `a33516d1` avec le travail de réserve en cours. Les trois fins source `64ddcec8` ont achevé leurs rendus ; contrôle artistique en attente. Survol du chapitre 13 en cours : le combat du couloir passe dans les murs et devient illisible ; correction prioritaire de sa formation 3D, sans élargir le couloir historique.


### Messager, couloir du chapitre 13 et notification de jonction

**a4057234** donne au messager du chapitre 12 une pose limitée à son rapport, dans le camp régional et le lieu d’origine ; le générateur reprend la même définition. Deux plans rapprochés remplacent les plans de Kamé. Régression : **4 assertions échouaient sur 8 avant, 8/8 réussies après**. Prise native de deux répliques extraites, **7,792 s à 24 images/s** : vues 0/2/4/6 s relues. [Avant](../qa/captures/campagne-2026-12-24/messager-ch12-avant.png), [après](../qa/captures/campagne-2026-12-24/messager-ch12-apres.png). Le geste d’essoufflement reste une indication de texte, pas une animation spécifique.

**f2dc0f7c** place la formation 3D de la garde surprise dans la longueur du couloir, garde les alliés hors du passage de la caméra et réduit le biais du plan de base à 18°. Les dimensions du couloir historique et la formation 2D restent conservées. Avant, **24 assertions spatiales échouaient sur 48** : personnages et caméras au-delà des murs. Le test final contrôle 7 combattants, 17 plans et la distance des caméras aux corps. Un premier candidat tenait dans la pièce mais filmait la tête de Tidiane au premier plan des actions d’Awa ; il est écarté au profit d’un couloir de caméra plus libre. [Mur avant](../qa/captures/campagne-2026-12-24/couloir-mur-avant.png), [premier candidat](../qa/captures/campagne-2026-12-24/couloir-compagnon-premier-candidat.png), [après](../qa/captures/campagne-2026-12-24/couloir-combat-apres.png), [contact](../qa/captures/campagne-2026-12-24/couloir-contact-apres.png). Les vues du mur et de l’après ne sont pas prises au même instant du chapitre.

Second combat natif construit : **438,583 s, 24 images/s, 38 tours, victoire, aucun allié tombé**, vraie exécution des décisions automatiques ; ce n’est pas un essai humain. Vues générales 0/40/80/160/240/320/400 s et séquence de contact 68/72/76/80/84 s examinées. La géométrie ne masque plus la scène et la tête du compagnon ne remplit plus le plan d’Awa. L’éclairage reste trop orange, les motifs des murs et du plafond trop denses, la chorégraphie et les silhouettes serrées restent à affiner. Il ne s’agit pas d’un duel validé à 18/20.

**fd344e96** résout les noms dynamiques dans les notifications comme dans les répliques. Le survol du chapitre 14 montrait `{nom:fin.etre_cher}` à l’écran ; la bannière affiche désormais le compagnon choisi, sans réécrire les choix ni les conséquences. Régression sur code figé : **4 échecs sur 12 assertions**, puis **12/12 réussies en FR et EN**. Le banc bilingue utilise deux scènes distinctes pour ne pas restaurer l’attente mémorisée de sa première scène ; un typage de variable du banc a aussi été corrigé avant les résultats retenus. Captures natives relues : [FR](../qa/captures/campagne-2026-12-24/jonction-notification-fr.png), [EN](../qa/captures/campagne-2026-12-24/jonction-notification-en.png). La correction est partagée avec les hôtes 2D. [Contrôles communs](../qa/captures/campagne-2026-12-24/messager-couloir-notification-controle.json).

Régression élargie finale du lot : **49 tests / 483 assertions, tous réussis**, sans erreur de script. Les bancs de combat avertissent encore de quelques ressources retenues à leur fermeture. Rejeux précédents : chapitres 11/12 **45,75 / 20,17 s**, puis 12/13 **21,72 / 20,02 s**, réussis. Nouveau rejeu des chapitres 12–14 sur `fd344e96` en cours au relevé.

**CI générale 51672658547 sur `999ec308` : succès complet**, y compris GUT et les anciens bots 9/11. Ce résultat précède les derniers lots ci-dessus ; leur CI doit être relancée. Trois fins sur `64ddcec8` : Prix fort **1489,25 s**, Couronnement **1324,375 s**, Exil **1185,25 s**, toutes contrôlées avec progression et sauvegardes réussies ; la revue des films commence. Les durées de fichier et du rapport de simulation diffèrent de quelques images. Survol régional chapitre 14 terminé (1542,875 s, 12 vues) : bâti et canon de siège au premier plan de certaines attaques, notification brute corrigée ; ces défauts et la revue fine des fins restent au programme.


### Pardon d’Aya, orientations et nef — suite du 25 décembre

**788faf6c / bbf50d41** : Aya et Alma ont des poses réservées au pardon du chapitre 12, face à face ; le corps suiveur d’Alma disparaît immédiatement, même si son identité narrative est Sika. La chambre n’avait pas besoin d’être éclaircie : l’ancien suiveur plaçait le sujet hors de la pièce et le plan montrait le vide noir. L’absence d’Aya au chapitre 4 reste intentionnelle et conservée. Avant correction : 3/5 assertions de présence et 2/5 d’alias échouaient. Un premier candidat faisait se tourner les femmes le dos ; rejeté après revue. Prise finale de **24 s à 24 images/s**, les neuf répliques du coffre fermé, trajet final omis ; vues 0/4/8/12/16/20 s examinées. [Alma avant](../qa/captures/campagne-2026-12-24/aya-alma-avant.png), [après](../qa/captures/campagne-2026-12-24/aya-alma-apres.png), [Aya](../qa/captures/campagne-2026-12-24/aya-pardon-apres.png). Les gestes du ciseau restent textuels.

**c3e8cf8f / 3a58e51a** : les interlocuteurs regardent leur partenaire selon la vraie convention des modèles (avant = −z). Le test géométrique échouait sur 12 des 24 assertions ; il passe après correction des orientations. Le fleuve est contrôlé depuis l’arrivée réelle `[63, 28.4]`, pas le centre du déclencheur utilisé par l’ancien banc. La nouvelle prise a révélé le pêcheur à seulement **0,361 m de Nafi** ; sa pose est déplacée en `[61, 26.8]`. Régression finale du placement : **2 tests / 33 assertions réussis**. Plan natif final du pêcheur à 20 s relu : corps séparés, sujet visible ; le film construit présente successivement les réponses alternatives uniquement pour la comparaison. [Pêcheur à l’arrivée](../qa/captures/campagne-2026-12-24/fleuve-arrivee-pecheur-apres.png). Les orientations du messager sont également revues à 0/2/4/6 s sur sa prise de 7,792 s.

**be7ba1e6** : la 2D respectait les conditions `si`, mais ignorait `pendant`. Les poses limitées à une scène pouvaient donc apparaître trop tôt, notamment Aya au chapitre 4. Le lieu 2D actualise maintenant leur visibilité au début du récit, aux répliques et à la fin. Régression avant : 4/6 assertions échouaient ; suite après : **9 tests / 29 assertions réussis**. Parcours 2D complets des chapitres **4, 9 et 12 réussis en 12,18 / 22,61 / 9,28 s réelles**, sans fenêtre ni son ; ce sont des bots, pas des essais humains.

**7bdc38d4** : les six affrontements adultes de la nef suivent désormais la longueur vers le trône (90°). Le grand brasero ne remplit plus le menu d’Akissi, et la colonne ne masque plus le tour de Nafi. Contrôle géométrique : six rencontres, douze assertions ; trois rayons masqués chez Akissi avant, zéro après. Banc natif de comparaison : **48 prises**, menus, tours et contacts avec le vrai directeur sans dégâts. Menus Akissi, tours Nafi et contacts sur Awa/Nafi examinés. [Akissi avant](../qa/captures/campagne-2026-12-24/nef-akissi-avant.png), [après](../qa/captures/campagne-2026-12-24/nef-akissi-apres.png), [Nafi avant](../qa/captures/campagne-2026-12-24/nef-nafi-avant.png), [après](../qa/captures/campagne-2026-12-24/nef-nafi-apres.png). L’éclairage orange, la densité des motifs et les silhouettes proches demandent encore une passe artistique.

Régression élargie avant le dernier espacement du pêcheur et la correction 2D : **45 tests / 268 assertions réussis**. Rejeux sur `fd344e96` des chapitres 12, 13 et 14 régionaux désormais réussis en **20,24 / 17,15 / 27,17 s**. Nouveaux rejeux des chapitres 9, 12, 13 et des trois fins sur `3a58e51a` en cours ; nouveaux films des chapitres 12, 13 et des trois fins sur copie figée en production. La CI **51680745198**, source `a6bcd310`, a tous ses bots exécutés réussis à ce relevé ; GUT et les films techniques sont encore en cours. Elle ne couvre pas les derniers commits ci-dessus. [Preuves et limites](../qa/captures/campagne-2026-12-24/aya-nef-arrivees-controle.json). Aucun 18/20, son ou test téléphone n’est validé par ces résultats.


### Retour des Monts et voix de Sékou dans les fins

**de3d925b** : le film complet du chapitre 13 montrait Kamé à la place du maître. Sékou n’apparaissait qu’après le drapeau `ch13.sekou=revenu`, posé à la fin de ses répliques ; Éla et Boué n’avaient aucune pose. Les trois visiteurs sont désormais présents à l’étape `sekou`, après le carton, tournés vers le héros et hors de son arrivée. Les deux élèves disparaissent avec la pose de dialogue ; Sékou reste au camp comme auparavant. Les choix de loyauté des frères et le contenu de la lettre sont conservés. Régression avant : six présences échouaient sur 18 assertions ; test final, avec validation du schéma des plans : **31 assertions réussies**. Prise native construite de **28 s à 24 images/s**, les huit répliques extraites, vues 0/4/8/12/16/20/24 s relues. [Éla](../qa/captures/campagne-2026-12-24/retour-ela-apres.png), [Boué](../qa/captures/campagne-2026-12-24/retour-boue-apres.png), [lettre de Sékou](../qa/captures/campagne-2026-12-24/retour-lettre-sekou-apres.png). La foule peut encore passer au bord de certains cadres ; le bâton, le pli et l’étreinte restent des gestes à matérialiser.

**ee3d337e** : même défaut confirmé à 1400 s dans le film Prix fort `64ddcec8`. Le maître parle dans les deux couronnements, mais aucun corps n’était posé dans leurs lieux. Ajout de poses limitées aux épilogues concernés, plans rapprochés dans la nef, l’ancienne cour et la capitale régionale ; aucune apparition ajoutée à l’exil. Avant : six échecs sur neuf assertions ; après : **15/15 réussies**. Prise native des trois répliques sur états construits, **17,375 s à 24 images/s**, images 4/10/16 s et trois captures finales relues : la caméra filme Sékou. [Prix fort](../qa/captures/campagne-2026-12-24/fin-prix-fort-sekou-apres.png), [Couronnement régional](../qa/captures/campagne-2026-12-24/fin-couronnement-sekou-apres.png). Le brasero dans son arrière-plan de deuil reste une composition perfectible.

Régression commune : **63 tests / 518 assertions, dix scripts, tous réussis**, un avertissement existant de types numériques et quelques ressources retenues à la fermeture. Rejeux complets après ces poses : chapitre 13, Prix fort, Couronnement et Exil **réussis en 30,67 / 21,38 / 14,42 / 13,37 s réelles**, progression et sauvegardes relues. [Contrôles détaillés](../qa/captures/campagne-2026-12-24/retour-epilogues-controle.json).

Les sept rejeux précédents sur `3a58e51a` sont tous réussis (9 normal/racheter, 12, 13 et trois fins). Nouveaux films natifs complets source `3a58e51a` : chapitre 12 **1345,75 s**, chapitre 13 **1530,625 s**, progression et sauvegardes contrôlées ; ils précèdent les poses de Sékou. Chapitre 12 : douze vues générales 0 à 1320 s examinées, Aya, Awa et le messager correctement cadrés ; geôles encore sombres, sol d’herbe et murs de falaise inadaptés. Chapitre 13 : revue en cours, les premières vues confirment le couloir dégagé et la nef sans brasero géant au premier plan. La comparaison des geôles et la suite des fins sont les prochains travaux ; aucun 18/20 attribué.


### Geôles, témoin d’Akissi et régression 2D de la CI

**7784cb2f** : la prison utilisait une texture d’herbe au sol et une falaise sur ses murs. Réemploi de peintures existantes de sol minéral et de maçonnerie, ambiance plus froide, deux cages latérales hors du passage de Mariam, supports réels des quatre flammes. Le remplissage de combat rend les visages plus lisibles sans changer les dégâts ni la formation. Lumière indirecte entièrement recuite après la dernière pose d’objet ; six volumes cuits retrouvés, carte allégée de 1 177 Ko à environ **70 Ko**, deux tranches. Un premier essai de cuisson a été arrêté : une ancienne copie de scripts QA faisait apparaître des classes en double dans l’éditeur ; une copie propre a produit la cuisson retenue. Les imports de texture automatiques ont été vérifiés et sauvegardés avant restauration ciblée ; la carte de lumière livrée garde son nouvel import.

Régression des geôles et de la quête : **21 tests / 68 assertions réussis**. Le contrôle vérifie le passage de secours et 24 rayons vers les sujets des plans de tour/contact, pas une qualité esthétique automatique. Banc natif construit : **41,333 s à 24 images/s**, tours des quatre alliés puis quatre attaques réelles du geôlier sans dégâts ; vues 0/8/16/24/32/40 s relues. Ce n’est pas un combat entier. [Avant](../qa/captures/campagne-2026-12-24/geoles-matieres-avant.png), [après](../qa/captures/campagne-2026-12-24/geoles-matieres-apres.png), [gardes](../qa/captures/campagne-2026-12-24/geoles-garde-apres.png). La pièce reste simple et les gestes de libération méritent encore une mise en scène ; aucune mesure téléphone incluse.

**64ef29f7** : le nouveau film complet du chapitre 13 a révélé Akissi à **0,447 m d’Alma**, au milieu de l’équipe, pendant le combat de sa garde. Elle attend maintenant au fond sur le côté, visible en témoin ; elle est absente durant le souvenir précédent, où Kamé décrit une nef vide. Plans rapprochés sur ses répliques. Régression : deux échecs sur dix assertions avant, **10/10 réussies après**. Comparatif natif sur état construit : ancienne pose injectée uniquement dans le banc, puis pose livrée ; 16 prises par version. Film après de **84,583 s à 24 images/s**, vues 0/12/24/36/48/60/72/84 s relues. [Alma masquée avant](../qa/captures/campagne-2026-12-24/akissi-alma-avant.png), [formation dégagée après](../qa/captures/campagne-2026-12-24/akissi-alma-apres.png). Le combat reste lisible ; l’orange et le décor chargé restent des limites artistiques.

Rejeux après ces deux commits : chapitres 12/13 en **3D réussis en 20,05 / 18,28 s**, en **2D réussis en 7,70 / 6,56 s**, progression et sauvegardes contrôlées. [Rapports et limites](../qa/captures/campagne-2026-12-24/geoles-akissi-controle.json).

**CI 51680745198, source `a6bcd310` : un test GUT échoue**, 2 994/2 995 tests réussis, quatre assertions rouges dans `test_story_spots_are_reachable`. Les nouveaux acteurs des salines et le messager du camp tombaient dans les obstacles des peintures 2D. Le contrôle local sur la version plus récente détecte également Éla, soit cinq positions à corriger. **d12d59cd** ajoute des placements et regards 2D adaptés aux chemins visibles et conserve ces choix dans les recettes de génération. Aucun mur ni assertion du test modifié. Suite existante après correction : **6 tests / 2 142 assertions réussis**. Prise native des trois scènes en revue et parcours 2D 9/12/13 en rejeu ; une nouvelle CI est nécessaire. Le premier banc d’image s’est arrêté faute de champ de rencontres au camp (qui n’en possède pas) ; banc corrigé et prise relancée, pas un défaut attribué au jeu.

Les cinq films natifs source `3a58e51a` sont achevés et leurs progressions contrôlées : chapitre 12 **1345,75 s**, chapitre 13 **1530,625 s**, Prix fort **1489,25 s**, Couronnement **1324,375 s**, Exil **1185,25 s**. Les survols des 12 et 13 sont terminés ; trois fins encore à revoir finement. Ils précèdent les derniers correctifs des geôles, d’Akissi et de Sékou, couverts ici par prises rapprochées et rejeux distincts. Objectif 18/20 toujours ouvert.


### Camp 2D, charrettes du siège et évasion de Mariam — 25 décembre

**21b75e48** reprend la composition des retrouvailles 2D : arrivée du héros et groupe de Sékou décalés vers le passage à droite des bannières, regards adaptés et recette de génération conservée. Le contrôle existant des cartes reste inchangé : **6 tests / 2 142 assertions réussis**. Rejeux 2D des chapitres 13/14 réussis en **8,72 / 12,14 s**, source `21b75e48`. Film construit de 25,417 s : vues 14/18/22 s examinées sur la dernière disposition ; les corps se distinguent davantage du décor, les portraits restent de qualité inégale. [Avant](../qa/captures/campagne-2026-12-24/camp-2d-avant.png), [après](../qa/captures/campagne-2026-12-24/camp-2d-apres.png).

**407cd2b4**, puis **d893357f** : les volumes qui coupaient les plans du grenier et de la porte du fleuve sont des **charrettes**, identifiées après le premier survol qui évoquait une hutte. Trois objets déplacés, données et générateurs concordants. Contrôle géométrique de six rencontres, tours et contacts : **20 assertions réussies** ; les anciennes poses provoquaient 16 intrusions au grenier, deux en plaine et douze à la montée. Une position candidate à l'ouest a été rejetée car elle gênait le duel de Kouassi. Comparaisons natives construites avec le vrai directeur, sans appliquer de dégâts ; tours Nafi/Sika et contact Ndèye relus. [Grenier avant](../qa/captures/campagne-2026-12-24/gue-charrette-avant.png), [après](../qa/captures/campagne-2026-12-24/gue-charrette-apres.png), [porte avant](../qa/captures/campagne-2026-12-24/port-charrette-avant.png), [après](../qa/captures/campagne-2026-12-24/port-charrette-apres.png). Parcours complets 11/14 réussis en **43,70 / 28,30 s** sur `407cd2b4` ; chapitre 14 de nouveau réussi en **28,44 s** après la dernière pose du port (`d893357f`). Pas de lumière cuite dans ces régions.

**4a587e90** rend Mariam présente jusqu'à sa dernière réplique au fleuve, dans les jardins anciens et régionaux, même après le drapeau de libération. Dans la cellule, elle regarde Kamé. Ses répliques disposent de leurs propres plans. La prise native a révélé le bras de Kamé devant son visage : le dégagement de caméra considère désormais aussi le buste et le bassin des autres acteurs. Le test avec Kamé adulte échoue avant ce raffinement (13/14 assertions), puis passe ; le premier diagnostic utilisant par erreur le modèle enfant de Kamé a été écarté et son montage corrigé. Régression finale : **46 tests / 2 334 assertions réussis** dans huit scripts, incluant dialogues, compagnons, quête et cartes 2D. Chapitre 12 3D rejoué après commit : **19,59 s**, bot et sauvegarde réussis ; chapitre 12 2D également réussi en **8,30 s**. Film construit de **36 s à 24 images/s**, vues 2/8/14/20/26/32 s relues. [Visage avant](../qa/captures/campagne-2026-12-24/mariam-visage-avant.png), [après](../qa/captures/campagne-2026-12-24/mariam-visage-apres.png), [Mariam libérée au fleuve](../qa/captures/campagne-2026-12-24/mariam-fleuve-apres.png). Son âge au prologue reste à confirmer : son modèle est encore celui d'une petite enfant sept ans après, aucun vieillissement n'est revendiqué. [Contrôles et limites du lot](../qa/captures/campagne-2026-12-24/camp-charrettes-mariam-controle.json).

CI **51687059293**, source `5ac3a57d` : tous les bots, l'APK, les contrôles de données et les films techniques exécutés réussissent au dernier relevé ; GUT encore en cours. Elle précède ces quatre commits. Les nouveaux films complets 12/13 (`5ac3a57d`) sont terminés et leurs progressions contrôlées ; ils précèdent également ce lot. Survol complet Couronnement (`3a58e51a`) terminé, examen fin des épilogues en cours. Les gestes essentiels encore seulement écrits restent un défaut artistique prioritaire. Aucun 18/20, jugement sonore ni validation téléphone annoncé.


### Palais : corps, interprétation et derniers mots au sol

**5b4b657f** : les films révèlent des répliques d'Essomba entre les phases filmées sur Kamé et Akissi absente de l'Exil. Des poses limitées aux scènes rendent les deux interlocuteurs visibles. Les variantes de combattant d'Essomba portent son identité narrative explicite : le corps du récit s'efface dans les cinq combats, puis revient, sans double. Il disparaît une fois son sort fixé. Régression avant : **8/18 assertions réussies** ; lot final corps/duels/cartes : **31 tests / 2 477 assertions réussis**. Comparaison native construite de **47,083 s à 24 images/s**, vues 0/6/12/18/24/30/36/42 s relues. L'emplacement d'Akissi a été ajusté après qu'une première prise la plaçait contre un grand brasero. [Essomba avant](../qa/captures/campagne-2026-12-24/essomba-lettre-avant.png), [après](../qa/captures/campagne-2026-12-24/essomba-lettre-apres.png), [Akissi avant](../qa/captures/campagne-2026-12-24/akissi-exil-avant.png), [après](../qa/captures/campagne-2026-12-24/akissi-exil-apres.png). Trois fins fonctionnelles réussies : **17,11 / 13,35 / 14,36 s**, source `5b4b657f`.

**123e3acb** : le deuil et l'Exil utilisent des attitudes retenues plutôt que l'animation ordinaire de conversation ; le couronnement distingue la solennité de Kamé et la tendresse de Sika/Sékou. La lecture de la lettre et la capitulation ont des émotions explicites. Ni réplique ni choix réécrit. Comparaison native avant/après, puis neuf répliques de Sika/Sékou dans trois lieux (**31,333 s**) relues, vues 0/5/10/15/20/25/30 s. [Essomba avant](../qa/captures/campagne-2026-12-24/essomba-attitude-avant.png), [après](../qa/captures/campagne-2026-12-24/essomba-attitude-apres.png), [Sékou dans le deuil](../qa/captures/campagne-2026-12-24/sekou-deuil-attitude.png). Régression : **31 tests / 2 477 assertions**, réussis. Rejeux des trois fins sur ce commit : **24,87 / 21,47 / 15,32 s**, réussis. Le cadrage du deuil garde encore une flamme proche de la tête de Sékou.

**e051bdee** : la présence retrouvée du roi révélait un raccord supplémentaire : Essomba se redressait pour parler après sa chute de combat. Le Prix fort garde désormais un tableau de chute et ses derniers mots au sol, réemployant le clip existant. Une sauvegarde retrouve cette pose sans rejouer la prise. La caméra des locuteurs allongés se relève en plongée et la reprise après une prise ou un combat coupe directement au dialogue. Le prototype au ras des dalles et le raccord glissant par l'exploration ont été écartés. [Raccord debout avant](../qa/captures/campagne-2026-12-24/essomba-derniers-mots-avant.png), [dernier plan au sol](../qa/captures/campagne-2026-12-24/essomba-derniers-mots-apres.png). Régression finale élargie : **51 tests / 2 593 assertions réussis**, onze scripts incluant Mariam, plans animés, interprétation, palais et cartes 2D. Nouveau film ciblé construit : **9,958 s à 24 images/s**. Les trois fins rejouées sur ce commit réussissent en **16,78 / 13,34 / 12,12 s**. Premier banc interrompu : il avait omis d'activer les prises et attendait un signal déjà passé ; un essai du helper a également échoué à la compilation avant correction. Aucun de ces essais n'est compté comme réussite. Le clip reste générique ; Kamé agenouillé, Akissi fermant les yeux du roi et les contacts entre personnages restent à réaliser.

**CI 51687059293 entièrement réussie**, source `5ac3a57d` : **479 scripts, 3 005 tests, 248 012 assertions**, 1 960,784 s ; 48 orphelins et six avertissements signalés par GUT, donc aucune propreté mémoire revendiquée. Tous les bots exécutés, APK et films techniques passent. Elle corrige le précédent échec de positions 2D et précède les lots du palais ci-dessus. Trois nouveaux films complets source `5b4b657f` terminés, bots et sauvegardes valides : Prix fort **1489,25 s**, Couronnement **1324,375 s**, Exil **1185,25 s**. Ils précèdent les émotions et le tableau de chute ; une fenêtre 1340–1361 s du Prix fort a confirmé le raccord debout, depuis corrigé. Les autres épilogues restent à relire sur ces nouvelles versions. [Preuves, contrôles et limites](../qa/captures/campagne-2026-12-24/palais-corps-emotions-controle.json). Objectif 18/20 toujours ouvert, hors son.


### Vérifier le recrutement avant de conclure à un acteur absent

L'hypothèse d'une Awa absente des geôles est **écartée** : le banc rapproché initial de Mariam utilisait le départ du chapitre 12 avant son recrutement. Dans le parcours complet, la scène des teinturiers exécute bien `rejoint`, et la sauvegarde contient Awa en réserve. Le film `5ac3a57d` à **1246/1248 s** montre son propre corps pour la sortie par les citernes. Aucun acteur supplémentaire ajouté au jeu. Relecture ciblée de Mariam terminée avec la composition d'équipe de cette sauvegarde, dans un profil QA distinct : **36 s à 24 images/s**, trois lieux, onze répliques extraites. Les plans rapprochés d’Awa et de Mariam dans la cellule sont relus. [Awa](../qa/captures/campagne-2026-12-24/awa-geoles-equipe-rejouee.png), [Mariam](../qa/captures/campagne-2026-12-24/mariam-equipe-rejouee.png), [composition et limites](../qa/captures/campagne-2026-12-24/mariam-equipe-rejouee-controle.json). Les constats de présence doivent être recoupés avec les prérequis et le film réel ; un banc construit incomplet ne suffit pas à déclarer un défaut de campagne.

Nouvelle CI complète **51693077248** lancée sur `5d9dfccb`, après les correctifs du palais et l'assertion de fin exacte du clip. Résultat encore attendu.


### Kamé rejoint le mourant : appuis, regard et contrôle

**144a56f6** ajoute une trajectoire et un agenouillement au vrai héros, sans double de modèle. Kamé rejoint le roi, ralentit puis prend son appui ; sa pose reste pendant les dernières paroles. La position et le tableau sont retrouvés à la reprise de sauvegarde. La lecture complète, « Passer » et les mouvements réduits atteignent le même état, puis la fin du récit rend la physique et retire le verrou de pose. Les postures de dialogue cèdent désormais au tableau déjà joué : cela évite de cumuler deux regards sur la tête, défaut vu dans le premier prototype.

La comparaison a aussi révélé les pieds d'Essomba dans le socle de la colonne : le tableau entier est décalé de 0,9 m vers la nef. Cinq points des jambes et du bassin sont contrôlés face aux huit socles. Le cadre final montre le visage, le pied d'appui et le genou sans les cacher dans les bandes. [Kamé debout avant](../qa/captures/campagne-2026-12-24/kame-adieu-avant.png), [appuis après](../qa/captures/campagne-2026-12-24/kame-agenouille-appuis.png), [dernière parole](../qa/captures/campagne-2026-12-24/kame-agenouille-parole.png), [points réels](../qa/captures/campagne-2026-12-24/adieu-appuis-mesures.json).

Régression : **52 tests / 2 671 assertions réussis** dans onze scripts, incluant la sauvegarde, le contrôle rendu, les trois modes de lecture et les autres tableaux. Film construit : **11,625 s à 24 images/s**, les vues 3,5/4/4,5/5 s de la dernière prise sont relues pour les appuis ; la prise précédente est également examinée à 0/2/4/6/8 s. [Contrôles et limites](../qa/captures/campagne-2026-12-24/adieu-kame-controle.json). Rejeux complets sur `144a56f6` réussis : prologue **8,19 s**, chapitre 1 **16,92 s**, chapitre 5 **72,25 s**, chapitre 12 **22,29 s**, trois fins **17,68 / 14,57 / 13,58 s** ; bots et sauvegardes contrôlés. Nouveau film complet Prix fort sur copie figée `144a56f6` en production. La fermeture des yeux par Akissi reste textuelle, et l'éclairage du palais demande encore une passe : aucun 18/20 revendiqué.


### Akissi ferme les yeux : un geste lisible et un tableau retrouvé

**5b601108** remplace le seul texte par un geste d'Akissi. Elle rejoint latéralement Essomba, s'accroupit, pose sa main gauche sur les paupières puis retire la main ; les yeux restent fermés. La première approche plaçait sa robe sur le visage, le simple recul mettait le contact hors de portée. Ces variantes sont rejetées. La cible suit désormais le repère local de la tête couchée, plutôt qu'un décalage vertical qui atteignait le cou. [Contact retenu](../qa/captures/campagne-2026-12-24/akissi-ferme-yeux-contact.png), [après le geste](../qa/captures/campagne-2026-12-24/essomba-yeux-fermes.png).

Le contrôle indépendant de la paume face aux yeux reste sous le seuil de 4 cm ; le pied d'appui est contrôlé à 1 cm. La reprise de sauvegarde restaure d'abord le tableau de Kamé et Essomba puis celui d'Akissi ; la sortie rend la physique et libère les paupières. **66 tests / 3 009 assertions réussis** dans treize scripts. Cinq rejeux complets réussis sur cette source : chapitre 5 **69,39 s**, chapitre 12 **20,23 s**, Prix fort **16,19 s**, Couronnement **13,25 s**, Exil **12,08 s**. [Mesures](../qa/captures/campagne-2026-12-24/akissi-contact-mesures.json), [contrôles et limites](../qa/captures/campagne-2026-12-24/akissi-adieu-controle.json).

Film construit de **17,458 s à 24 images/s**, trois répliques extraites et les deux prises réelles, sans combat. Images relues à 0/2/4/6/8/10 s puis chaque seconde de 12 à 17 s. Le film complet Prix fort sur `144a56f6` est terminé (**1 494,5 s**, bot et sauvegarde valides) ; il précède ce geste. Sa fenêtre 1342–1357 s révèle une célébration générique « VICTOIRE » juste avant le deuil : prochain raccord à corriger, ainsi que le second effondrement rejoué au retour du combat. La lumière très chaude du palais reste à rééquilibrer. Aucun 18/20, son ou téléphone validé.


### Sortir du duel sans rompre le deuil

**b3b52f25** marque explicitement les cinq rencontres du palais `sortie_recit`. Leurs victoires et la défaite écrite de l'Exil reprennent le récit sans plan de triomphe, pose « victoire », bannière ni bilan à fermer. Les vraies défaites des quatre autres rencontres conservent leur présentation et leur bilan. La progression, la santé et le sac restent réglés avant le retour au récit ; les combats ordinaires ne changent pas. Le tableau d'Essomba reprend directement la dernière image du clip de chute déjà montré au combat, sans second effondrement.

**70 tests / 3 041 assertions réussis** dans quatorze scripts. Le test d'intégration utilise un combat non automatique et exige son signal de fin sans fermer de bilan, la progression et le sac réglés, aucune pose triomphante. Les trois parcours 3D complets passent : Prix fort **19,47 s**, Couronnement **14,26 s**, Exil **14,13 s**. Quatre TextureRect orphelins et des avertissements de ressources à la fermeture restent signalés, à investiguer ; aucune validation mémoire propre. Film intégral du Prix fort en production sur copie figée `b3b52f25`, audio Dummy. Ces tests ne remplacent pas sa revue artistique.

Rejeux 2D complets de cette même source : Prix fort **6,90 s**, Couronnement **7,09 s**, Exil **6,41 s**, trois succès sans erreur de script. Rapports locaux `build/qa-campagne/conclusions-2d-b3b52f25/rejeux.json`.


### Portrait absent : quatre orphelins supprimés

Le scénario non automatique de fin de combat reproduit quatre `TextureRect` orphelins. `TeamCard` créait une image de portrait, mais ne la rattachait pas si la texture était absente. La carte libère désormais cette image inutilisée. Le même script de contrôle repasse **4 tests / 30 assertions**, sans orphelin ni avertissement de ressources dans ce relevé ciblé. Cela ne prouve pas l'absence de fuite dans toute la campagne ; les avertissements historiques des suites générales restent à examiner séparément.


Film complet **b3b52f25** terminé : **1 493,625 s à 8 images/s**, bot et sauvegarde valides. Fenêtre 1335–1365 s relue toutes les cinq secondes : chute au combat, corps déjà à terre au raccord, Kamé baissé pendant sa réplique et geste d'Akissi dans le vrai parcours. [Célébration avant](../qa/captures/campagne-2026-12-24/palais-celebration-avant.png), [raccord après](../qa/captures/campagne-2026-12-24/palais-raccord-apres.png), [Akissi dans le parcours](../qa/captures/campagne-2026-12-24/palais-geste-akissi-complet.png), [rejeux et limites](../qa/captures/campagne-2026-12-24/palais-raccord-controle.json). Film diagnostique, sans validation de fluidité à 24 images/s ; la lumière chaude et les postures des témoins restent perfectibles. Retour au prologue pour rendre le choix de la main visible.


### Prologue : prendre une main devient un geste distinct

**0887aff9** conserve les deux options, leurs textes et `prologue.main`, mais joue deux approches : Kamé vers la main droite de Nalé, ou vers la main gauche d'Alma. La paume se repère par le poignet, l'index et le pouce ; les paumes se rencontrent et s'orientent face à face, sans allonger les bras. Les premiers appuis faisaient reculer Kamé à la restitution de sa physique : positions corrigées pour respecter les collisions. Le geste bref retire sa pose sans enregistrer un tableau qui concurrencerait ensuite la mort de Nalé. « Passer » et mouvements réduits atteignent les mêmes appuis puis rendent le contrôle.

**79 tests / 3 152 assertions réussis** dans seize scripts. Deux contrôles indépendants des points rendus et des normales de paume, appuis à 1 cm, contact à 4 cm ; dans la capture native finale, écart d'environ **1,58 cm pour Nalé** et sous 1 cm pour Alma. [Nalé](../qa/captures/campagne-2026-12-24/prologue-main-nale.png), [Alma](../qa/captures/campagne-2026-12-24/prologue-main-alma.png), [mesures et limites](../qa/captures/campagne-2026-12-24/prologue-mains-controle.json). Film construit de deux cas, **7,208 s à 24 images/s** ; gestes relus à 1,5 et 5,5 s, image grise à 3,5 s entre les lieux recréés. Ce banc ne valide pas le raccord complet. Les doigts ne bénéficient pas encore d'une prise spécifique ; les visages des enfants restent rigides.

Rejeux 3D complets réussis : prologue **11,06 s**, chapitre 1 **21,11 s**. Nouveau film complet prologue sur copie figée `0887aff9` en production. La transmission de la demi-clé est le prochain geste à rendre concret. Aucun 18/20 revendiqué.

CI complète **51693077248**, source `5d9dfccb`, terminée avec succès : **483 scripts, 3 010 tests, 248 128 assertions**, 2 641,668 s. GUT signale **54 orphelins et six avertissements** ; les bots exécutés, l'APK et les films techniques passent. Cette source précède les gestes de Kamé/Akissi, le raccord de duel et le choix de main. Une nouvelle suite devra contrôler ces lots ; ne pas attribuer ce succès général au dernier commit.

Le prologue **2D** complet repasse également sur `0887aff9` (**10,65 s**). Le film 3D complet est terminé et vérifié par `check_session` : **4 404 images à 8 images/s, soit 550,5 s** ; il reste à relire autour du choix à 335,13 s, de la demi-clé à 341,5 s et de l'annonce de Fatou à 355 s. Les secondes du conducteur ne sont pas la durée MP4 : utiliser les repères `seconde_film`.


### Prologue : la clé devient un objet transmis et conservé

Sources **71648f8a**, puis **83780189** pour l’approche : les deux demi-disques reprennent la gravure et la jonction turquoise de l’image d’introduction existante. Nalé les porte d’abord dans ses paumes ; ils passent aux bonnes mains des enfants, puis à leurs torses. Kamé se tourne vers sa trajectoire avant de rejoindre sa mère. La pose possède le corps pendant le geste, sans animation de repos concurrente. Alma reste à sa nouvelle place pour l’adieu ; Nalé garde les yeux fermés après sa chute.

La possession est enregistrée avant la notification et restaure les pendentifs lors d’un changement de lieu. Celui de Sika reste caché sous sa tunique avant les retrouvailles. Au gué, les fragments disparaissent pendant leur présence dans l’eau ; après la révélation, une seule clé réunie, blanche, est portée par Alma. Les cordons suivent le torse, les volumes gardent leur taille physique sur les modèles enfants et adultes et restent à l’extérieur du vêtement. Les bijoux déjà peints ou intégrés aux modèles ne sont pas supprimés. La fusion dans l’eau n’a pas encore son animation propre.

**91 tests / 3 236 assertions dans 18 scripts réussis**, sans erreur de script dans le relevé final. Prologue 2D complet : **9,23 s**, progression réussie, sans fenêtre ni son. Le nouveau contrôle continu prologue → chapitre 1 → chapitre 2 et le film intégral du prologue sont lancés sur la source figée **83780189** ; résultats encore à recueillir.

Banc natif construit : **257 images, 10,708 s à 24 images/s**, marqueur de fin présent et rapport frais. Fenêtres relues à 0,75 / 1,25 / 1,75 / 2,25 / 3,5 / 5,5 / 7,5 / 9,5 s. [Transmission](../qa/captures/campagne-2026-12-24/prologue-cles-transmission.png), [clé portée par Alma](../qa/captures/campagne-2026-12-24/prologue-cle-alma.png), [demi-clé dans la vision](../qa/captures/campagne-2026-12-24/vision-demi-cle-aube.png), [mesures et limites](../qa/captures/campagne-2026-12-24/prologue-cles-controle.json). Contacts actifs sous quatre centimètres ; contacts inactifs notés `null`. Cette séquence construite ne remplace pas le parcours complet. Les doigts et l’expression des enfants demandent encore une passe artistique. La présence des reliques dans les modèles de combat et la plaque de Kamé après la réunion restent à raccorder.

La CI **51700671206**, source **82f9fd96**, est verte : bots exécutés, GUT, APK et films techniques réussis ; les jobs optionnels sautés ne comptent pas comme exécutés. Elle couvre les gestes précédents et les raccords du palais, **pas** cette nouvelle transmission. Le 18/20 n’est toujours pas validé ; le son et le téléphone restent hors de cette évaluation.


### Clés : raccord au combat et continuité jusqu’au chapitre 2

**21630cbd** conserve les reliques sur les vrais corps de combat, selon le même état du récit qu’en exploration. Changer d’arme ne supprime ni ne duplique le pendentif. La plaque du menu n’annonce plus une clé avant son acquisition et, après les retrouvailles, indique qu’Alma porte la clé réunie plutôt qu’une demi-clé restée au cou de Kamé. État temporaire dans l’eau du gué et traduction anglaise inclus ; la ligne vide est masquée et les intitulés longs reviennent à la ligne.

Régression finale : **22 scripts, 123 tests, 3 462 assertions réussis, aucune erreur de script**. Le premier relevé de 110 tests est insuffisant pour le menu : ce script avait été ignoré à cause d’une indentation, corrigée avant le rejeu complet. Ne pas additionner ces deux relevés.

La session **83780189** prologue → chapitre 1 → chapitre 2 est terminée : **3 714,45 secondes simulées**, trois phases réussies, même partie sans réinitialisation. La sauvegarde finale porte bien la clé et les deux fins de chapitre ; son enveloppe est relue et validée par `SaveEnvelope.unwrap`, comme celle du film complet. Les modèles passent bien de l’enfant à l’adulte.

Film complet du prologue **83780189** : **4 448 images, 556 s à 8 images/s**, sans audio ; session validée par `check_session`. Trois images de démarrage avant le compteur de session, comme dans les films précédents. Revue ciblée 345–362 s, dont détail 350,5–352 s toutes les demi-secondes : approche, contact, transmission, clés au cou puis adieu et reprise par Fatou. [Transmission dans le parcours réel](../qa/captures/campagne-2026-12-24/prologue-cles-parcours-complet.jpg), [résultats et limites](../qa/captures/campagne-2026-12-24/prologue-cles-continuite.json). Ce film diagnostique à huit images/s ne valide pas la fluidité à 24/60 images/s ni l’équilibrage humain des combats. Les bras sont encore mécaniques pendant la préparation ; les expressions restent à affiner.

CI générale **51700671206**, source **82f9fd96** : **485 scripts, 3 019 tests, 248 270 assertions**, 2 134,987 s, succès. Deux orphelins GUT et six avertissements ; la fermeture signale encore 1 220 instances et 30 ressources retenues. Ce succès ne constitue pas un bilan mémoire propre et précède les nouvelles reliques.


Complément **7ec2f32d** : la vérification anglaise avait reproduit un intitulé resté en français. Les nouveaux états passent désormais par la table des textes du code, et non celle des objectifs sauvegardés ; les caches géométriques sont déclarés sans texte. Les noms techniques de paumes ne sont pas traduits. Régression finale élargie **23 scripts / 136 tests / 3 698 assertions**, sans script ignoré ni erreur de parseur ; **5 011 textes anglais complets**. Changement de langue vérifié sans mutation des drapeaux de la partie. Les relevés précédents restent historiques et ne s’additionnent pas.


### Reprise de main 143ef044 — couronnement et escalade

La PR de revue **#431** reste en brouillon, sans fusion vers main. Les cinq nouveaux commits de main (couronnement, Chroniques du palais et appuis d’escalade) sont repris dans cette branche. Le conflit sur Sékou conserve les cadrages travaillés ici tout en respectant désormais son retour au chapitre 13. Koffi et Yao ont leurs corps dans les deux espaces du couronnement, selon leurs ralliements ; les positions de la capitale régionale et leur générateur sont raccordés. Aucun frère absent n’est ajouté pour faciliter une scène.

Régression commune : **25 scripts, 163 tests, 4 260 assertions réussis**, sans erreur de script ni fichier ignoré ; **5 034 traductions anglaises complètes**, **1 691 fichiers de code à 400 lignes ou moins**. Rejeux complets des trois fins après intégration et nouvelle revue native encore à effectuer. Les preuves précédentes gardent leurs commits sources : intégrer main ne les transforme pas en captures de la nouvelle tête.


### Chapitre 1 — la découverte de la veine se joue dans le corps

**01bef3da** : Kamé rejoint le centre, s’accroupit, dégage la dernière poussière à la main puis pose la paume sur la veine ; le réveil est conservé dans le récit et survient après le contact. Un insert devant lui montre la main et le visage ; la même visée reste pendant « Il est chaud ». Un second geste de 1,4 s le redresse avant la reprise. Le passage entre deux prises remplace immédiatement la pose du même héros, sans deux modificateurs concurrents ; sauvegarde, restauration et mouvements réduits restent contrôlés.

La première image a fait rejeter une pose trop basse et un cadrage de dos. Les mesures isolent un dallage environ 10 cm au-dessus du terrain et un bassin trop proche de cette surface. La dalle rejoint maintenant le terrain à environ 1,3 cm ; le bassin est relevé et le contact recalibré sur la portée réelle du bras. Le halo du Cercle est abaissé sous les chaussures ; son éclat ne multiplie plus aussi son opacité. Générateurs des Monts mis à jour avec les données.

**26 scripts, 169 tests, 4 380 assertions réussis**, aucun script ignoré ni erreur de parseur. Chapitres 1 et 2 complets réussis en 3D (**17,59 / 40,74 s**) et 2D (**10,68 / 12,47 s**). Textes existants et choix conservés ; **5 034 traductions anglaises complètes**, taille de code contrôlée.

Banc construit dans la vraie scène : **331 images, 13,792 s à 24 images/s**, sans audio ; marqueur de fin, réveil et scène terminée présents. Revue à 3 / 5 / 7 / 9 s, puis retour debout de 12,5 à 13,75 s toutes les 0,25 s. [Prototype rejeté](../qa/captures/campagne-2026-12-24/monts-veine-prototype-rejete.jpg), [contact retenu](../qa/captures/campagne-2026-12-24/monts-veine-contact.jpg), [redressement](../qa/captures/campagne-2026-12-24/monts-veine-reprise.jpg), [mesures et limites](../qa/captures/campagne-2026-12-24/monts-veine-controle.json). Le prototype rejeté est une étape de ce lot, pas une capture de l’ancien jeu. Le premier banc mélangeait ciel de jour et halos de nuit : relevé écarté pour apprécier la lumière, puis état de journée cohérent rétabli. Huit instances et deux ressources retenues à la fermeture du banc final : aucune validation mémoire propre.

Le balai dédié, les doigts, la poussière fine et la finesse des volumes du Cercle restent ouverts. Nouveau film complet du chapitre 1 lancé sur copie figée **01bef3da**, depuis l’exacte sauvegarde de sortie du prologue **83780189**, sans départ debug ni modification des drapeaux. Film et enveloppe à recueillir avant de les déclarer validés.

Le couronnement complet **661ec0ff** est terminé : **10 680 images / 1 335 s**, progression et sauvegarde valides. Vues de Yao à 1 225,5 s et Sékou à 1 246,5 s relues dans la grande cour : [Yao](../qa/captures/campagne-2026-12-24/couronnement-yao-main.jpg), [Sékou](../qa/captures/campagne-2026-12-24/couronnement-sekou-main.jpg). Koffi absent de ce parcours selon son choix ; sa présence et la version régionale sont contrôlées par les tests, pas par ce film. Le chapitre 1 de référence **661ec0ff**, avant ce nouveau geste, est également rendu (**8 135 images / 1 016,875 s**) ; nouvelle revue ciblée à poursuivre. Les grosses vidéos restent locales, les captures et rapports utiles sont versionnés.


Film complet **01bef3da** terminé : **8 072 images, 1 009 s à 8 images/s**, depuis la sauvegarde exacte du prologue ; copie identique vérifiée avant le boot, aucune injection de drapeaux. `check_session` valide la progression ; la sauvegarde finale est relue par `SaveEnvelope.unwrap`, avec la clé, la veine et la fin du chapitre conservées, puis Kamé adulte. Images 5965 / 5981 / 6089 relues : [contact dans le parcours](../qa/captures/campagne-2026-12-24/monts-veine-parcours-contact.jpg), [reprise du déplacement](../qa/captures/campagne-2026-12-24/monts-veine-parcours-reprise.jpg). Film diagnostique à 8 images/s, pas preuve de fluidité sur téléphone. Trois fins rejouées sur **01bef3da**, en 3D (**20,72 / 21,25 / 12,62 s**) et 2D (**6,18 / 6,09 / 5,78 s**), toutes réussies. Les valeurs sont des durées réelles de contrôles headless, pas des durées du jeu.

La reprise du contact est aussi vérifiée après une vraie enveloppe de sauvegarde : tableau retrouvé sans rejouer la prise, paume au bon point, un seul modificateur du corps. **170 tests / 4 386 assertions** dans le relevé correspondant, sans erreur de script. Ce test ne constitue pas un essai tactile humain.


### Menu : portrait cohérent après les sept ans

**2b122ac6** : la plaque de Kamé utilise maintenant le portrait adulte déjà livré (`data/ui/portraits/kame_adulte.tres`) dès `chapitre1.fini`. Le prologue et le chapitre 1 gardent son portrait enfant ; aucun nouvel asset ni âge inventé. Captures natives relues : [avant la clé](../qa/captures/campagne-2026-12-24/menu-reliques-avant_cle_fr.png), [après la réunion FR](../qa/captures/campagne-2026-12-24/menu-reliques-reunie_fr.png), [EN](../qa/captures/campagne-2026-12-24/menu-reliques-reunie_en.png), [contrôle](../qa/captures/campagne-2026-12-24/menu-reliques-controle.json). Banc construit pour ces champs : les autres déblocages ne reproduisent pas une partie complète. L’objectif provient du récit ; le lieu du banc reste passé sous son libellé français. Le portrait adulte reste sombre, limite artistique à reprendre sans changer arbitrairement son visage.

Dernière régression : **26 scripts, 171 tests, 4 390 assertions**, aucune erreur de script ni fichier ignoré. Les comptes des lots précédents se recoupent : ne pas les additionner. La CI générale sur la nouvelle tête doit encore terminer ; dernière CI complète verte connue sur **82f9fd96**. Pause demandée à **04 h 00, Europe/Paris** ; [point de reprise](pause-qa-campagne-2026-12-25.md).


### Reprise après la pause — contrat des inserts

La CI **51712982695**, source **0f10f69b**, échoue sur **un test et deux assertions** : le contrôle `test_dialogue_insert` cherchait la veine uniquement dans les objets permanents de `cercle_rois`. **3 044 tests sur 3 045 réussis**, aucun succès général revendiqué. La cible existe pourtant dans le rendu et dans les contrôles d’intégration : elle appartient à la prise persistante de Kamé.

Le contrôle suit maintenant les repères déclarés par les prises précédentes et leurs variantes de lieu ; il continue de refuser les cibles inconnues. Des cas négatifs couvrent un insert avant sa création, après remplacement du corps, après une prise éphémère et une déclaration réservée à un autre lieu ou mal formée. Aucun objet factice n’est ajouté au décor, les scènes rendues ne changent pas. **24 tests / 704 assertions dans deux scripts** réussis, sans erreur de script ni fichier ignoré. Nouvelle CI générale attendue après livraison de ce correctif.


### Chapitre 2 — la lettre de Sékou devient un geste

Film de référence figé sur **d898f548**, depuis l'exacte sauvegarde de sortie du chapitre 1 **01bef3da** : **19 078 images, 2 384,75 s à 8 images/s**, piste vidéo seule, `SESSION_COMPLETE`, contrôle de session réussi. Enveloppe relue par `SaveEnvelope.unwrap` : clé, chapitres 1 et 2 et lettre conservés, arrivée dans `source_region`. Aucun départ debug ni drapeau injecté dans ce parcours. Les 83 repères de répliques couvrent le retour, les maîtres, les apprentis, l'alerte, Tchami, le départ et le raccord avec Alma. Survol par seize vues réparties ; cela ne signifie pas une expertise continue de chaque seconde. Le film précède le nouveau courrier : [métadonnées et vues examinées](../qa/captures/campagne-2026-12-24/chapitre2-parcours-controle.json).

Le courrier était annoncé par une didascalie, mais Sékou restait les mains vides. Désormais, son vrai corps se tourne vers Kamé, présente un papier de **18 × 24 cm**, le déplie, lit puis relève les yeux lors de la question et de sa réponse. Les deux prises sont calculées sur le squelette animé ; les phalanges se replient, sans nouveau personnage ni étirement des bras. Un insert déclaré dans la prise montre le papier au-dessus du panneau, puis le dialogue reprend ses contrechamps. Le papier et son correcteur disparaissent à la fin de l'échange. Textes, secret du reste de la lettre, récompenses et choix conservés ; la 2D continue de dérouler la même scène sans attendre une animation 3D.

Les deux espaces des Monts sont contrôlés, ainsi que l'ouverture progressive, le saut de prise, les mouvements réduits et la recréation depuis une vraie enveloppe de sauvegarde. **28 scripts, 193 tests, 5 013 assertions réussis**, aucun script ignoré ni erreur de parseur. Import headless sans erreur ; **1 695 fichiers de code à 400 lignes ou moins**, **5 034 textes anglais complets**. UID manquants des scripts déjà livrés conservés après cet import. Rejeux complets séquentiels, profils QA isolés et audio Dummy : chapitre 2 **3D 39,13 s / 2D 11,29 s**, succès. Un premier rejeu lancé dans deux racines mais avec le même nom de profil a été écarté de ce relevé et remplacé par ces contrôles séquentiels.

Séquence construite depuis le point de reprise au courrier : **430 images, 17,917 s à 24 images/s**, muette, trois répliques et conséquence terminées. Revue du film à 0 / 2 / 4 / 6 / 8 / 10 / 12 / 14 / 16 s, plus images natives autour du cadrage et du retour de regard. Les premières images de création du banc ne représentent pas une entrée normale en jeu. [Avant](../qa/captures/campagne-2026-12-24/sekou-lettre-avant.jpg), [dépliage](../qa/captures/campagne-2026-12-24/sekou-lettre-depliage.jpg), [lecture](../qa/captures/campagne-2026-12-24/sekou-lettre-lecture.jpg), [réponse](../qa/captures/campagne-2026-12-24/sekou-lettre-reponse.jpg), [mesures](../qa/captures/campagne-2026-12-24/sekou-lettre-controle.json).

Limites : prise procédurale, sans animation dédiée des pouces ; papier encore simple et rigide. La 3D régionale est relue ; l'ancien espace est vérifié fonctionnellement, sans nouvelle revue native. Huit ObjectDB et deux ressources retenues à la fermeture de ce banc final : aucune propreté mémoire générale revendiquée. Le film complet du nouveau lot reste à recueillir. Prochaines priorités visibles : gestes propres à Ramata et Ngando, vraies réactions des apprentis, alerte de Tidiane plus proche et mise en scène du feu. La végétation en plateaux, certaines matières et la répétition des animations restent en retrait ; **18/20 non validé**.


Complément de continuité sur **9fa96598** : le chapitre 2 est de nouveau terminé depuis les mêmes octets de sauvegarde du chapitre 1, sans drapeau injecté. **19 122 images / 2 390,25 s à 8 images/s**, piste vidéo seule, `SESSION_COMPLETE`, contrôle de session et enveloppe valides. La lettre, la clé et la fin du chapitre sont conservées au passage vers Alma. Images natives **7850 / 7900 / 7970** relues : [dépliage dans le parcours](../qa/captures/campagne-2026-12-24/sekou-lettre-parcours-depliage.jpg), [lecture](../qa/captures/campagne-2026-12-24/sekou-lettre-parcours-lecture.jpg), [réponse](../qa/captures/campagne-2026-12-24/sekou-lettre-parcours-reponse.jpg), [contrôle](../qa/captures/campagne-2026-12-24/chapitre2-lettre-parcours-controle.json). Cadrages et objet confirmés dans la vraie progression ; la cadence diagnostique ne prouve pas une fluidité de 24 ou 60 images/s sur téléphone. Ce film précède la nouvelle démonstration de Ramata.


### Chapitre 2 — démonstration de Ramata aux Crêtes

Après « Le vent te pousse… », Ramata vient vers Kamé, décale ses appuis et montre une coupe de sabre avant de reprendre son souffle. Le combat d'entraînement, ses dégâts, ses issues et ses répliques restent les mêmes. Sa vraie figure reçoit l'arme déjà livrée et le clip de sabre existant ; aucune doublure ni nouveau pouvoir. Le tableau final conserve position et équipement lors d'une reprise de sauvegarde, puis libère le corps à la fin de la scène.

La première revue montrait les pieds trop bas dans le sol et un cadrage qui coupait les appuis. Le mode optionnel `pieds_au_sol` ne concerne ici que Ramata : des points de semelle sous talons et orteils suivent l'orientation des pieds, et le bassin est corrigé pour conserver l'appui le plus bas. Les autres prises conservent leur comportement. Les trois plans gardent maintenant les pieds lisibles pendant approche, coupe et récupération.

**29 scripts, 197 tests, 5 058 assertions réussis**, aucun script ignoré ni erreur de parseur ; empreintes des sources identiques avant/après le dernier relevé. Ouverture du vrai clip et du sabre, deux lieux, appuis pendant sept phases de la coupe, restitution après sauvegarde et libération en fin de scène contrôlés. Rejeux complets séquentiels du chapitre 2 : **3D 39,85 s / 2D 11,58 s**, succès, audio Dummy. Import sans erreur ; **1 696 fichiers de code à 400 lignes ou moins**, **5 034 textes anglais complets**.

Banc construit dans la région : **270 images / 11,25 s à 24 images/s**, muet et fenêtre minimisée dès sa création. Le didacticiel est marqué déjà lu pour examiner le raccord au duel ; le duel s'ouvre mais n'est pas terminé dans ce film. Revue des phases à 5,5 / 6,5 / 7,5 / 8,5 / 9,5 s et images natives des appuis. [Approche](../qa/captures/campagne-2026-12-24/ramata-vent-approche.jpg), [coupe](../qa/captures/campagne-2026-12-24/ramata-vent-coupe.jpg), [récupération](../qa/captures/campagne-2026-12-24/ramata-vent-reprise.jpg), [duel réel ouvert](../qa/captures/campagne-2026-12-24/ramata-vent-duel.jpg), [mesures](../qa/captures/campagne-2026-12-24/ramata-vent-controle.json).

Limites : clip Mixamo réemployé, sans nouvelle animation spécifique des doigts ; appuis par repères du rig, pas par collision détaillée de la chaussure. Ancien lieu vérifié fonctionnellement, pas relu en natif sur ce lot. **74 ObjectDB, 25 ressources et un avertissement PagedAllocator à l'arrêt pendant le combat** : ce banc n'est pas une validation mémoire propre. Le parcours continu filmé de cette démonstration reste à produire ; le dernier film complet **9fa96598** concerne la lettre. **18/20 non validé.**

La revue de la Forge révèle deux points concrets pour le lot suivant : la région ne déclare pas les `feux_recit` de l'ancien lieu, et le déclencheur de remise de la masse se trouve à environ 27 m du corps de Ngando. Ses deux corps conditionnels (travail / échange après le charbon) sont exclusifs volontairement : ne pas les rendre simultanément visibles pour corriger le cadrage.


### Chapitre 2 — Forge régionale froide, puis rallumée

La région continue avait perdu les `feux_recit` de l'ancien lieu. La gueule et le cristal du modèle restaient pourtant lumineux avant Ngando. Un feu de récit est maintenant placé à la vraie ouverture du fourneau ; la fumée sort du sommet de la cheminée. Des paramètres **par instance**, sans mutation de la matière partagée, assombrissent les seules braises à froid et réchauffent progressivement le foyer. Le cristal mobile disparaît avant le rallumage. Une intensité locale réduite et un dégradé de braises remplacent l'aplat jaune ; aucune texture ni ressource externe ajoutée. Les bâtiments voisins et les anciens feux gardent leur fonctionnement.

La remise de la masse se déclenchait à environ **27 m** de Ngando. Le déclencheur est rapproché du propriétaire réel de l'arme, qui fait maintenant face au point d'échange. Le bot y fait un arrêt explicite avant les ravines. La forge, le déclencheur, l'orientation et le parcours sont reportés dans leurs générateurs ; comparaison des données produites sans réécrire les assets. Les deux corps conditionnels de Ngando restent exclusifs, conformément au récit.

**31 scripts, 208 tests, 5 103 assertions réussis**, aucun script ignoré ni erreur de parseur ; sources identiques avant/après le relevé. Froid / chaud progressif, ancienne sauvegarde `deblocage.feu`, position de la fumée, bâtiments voisins et inversions rapides d'état contrôlés, ainsi que l'ancienne Forge. Rejeux complets séquentiels : chapitre 2 **3D 43,05 s / 2D 12,14 s**, succès, sources stables et audio Dummy. Import sans erreur ; **1 698 fichiers de code à 400 lignes ou moins**, **5 034 textes anglais complets**, budgets d'assets contrôlés.

Banc construit : **665 images / 27,708 s à 24 images/s**, muet et minimisé dès la création de fenêtre. Panorama initial de comparaison (3 s), vraie scène du rallumage jusqu'à « Montre-moi… », puis panorama final de comparaison (2 s). Le banc s'arrête avant le combat ; **sa scène n'est pas déclarée terminée**. [Ancien rendu](../qa/captures/campagne-2026-12-24/forge-avant.jpg), [froide](../qa/captures/campagne-2026-12-24/forge-froide.jpg), [braises](../qa/captures/campagne-2026-12-24/forge-braises.jpg), [rallumée](../qa/captures/campagne-2026-12-24/forge-rallumee.jpg), [mesures](../qa/captures/campagne-2026-12-24/forge-controle.json). Première tentative écartée pour la progression : le conducteur du banc avait désactivé le traitement de l'attente de 1 s ; le jeu normal n'était pas en cause. La version à taches répétées a également été écartée du rendu retenu.

Limites : gueule du fourneau encore plane, fumée discrète dans le ciel de jour. Le banc final termine sans avertissement de ressources, ce qui ne résout pas les avertissements généraux de fermeture observés ailleurs. **La main de Kamé reste immobile dans la scène actuelle** : prochain lot, approche du foyer, paume au-dessus des flammes, reconnaissance puis retrait crédible. Nouveau film continu incluant Ramata et cette Forge à produire. **18/20 non validé.**

## CI générale du courrier — 25 décembre, reprise

Run [51779989261](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51779989261), source **9fa96598** : tous les jobs terminés avec succès ; GUT **488 scripts, 3 052 tests réussis, 249 237 assertions**. Deux orphelins GUT ; à la fermeture, 1 223 instances ObjectDB et 30 ressources encore retenues. Ce résultat valide les corrections d’inserts et le courrier, avant les nouveaux lots Ramata, foyer et main de Kamé. Journal local : `/private/tmp/qa-ci-51779989261.log`. Les commits jusqu’à **392f353d** sont poussés sans fusion ; la CI de cette nouvelle tête doit être distinguée de celle-ci.

## Kamé éprouve le feu — 25 décembre, reprise

Après la demande de Ngando, Kamé contourne le mentor puis l’enclume, s’approche du fourneau, tend sa paume vers la chaleur, garde la main pendant « Il ne me brûle pas. », retire le bras, se redresse et se retourne. Ngando suit sa progression du regard. Le récit conserve seul le déblocage du Feu, après « Non. Il te reconnaît. » ; aucun pouvoir ni point de vie n’est accordé par l’animation.

La trajectoire part du vrai emplacement du héros et conserve le côté choisi pour dépasser le mentor. Le premier tracé diagonal frôlait l’enclume : rejeté après revue native et remplacé par deux segments dégagés. La première caméra cachait la paume derrière le montant : rejetée ; l’insert final montre le foyer, la main et le panneau. Le retrait précède désormais le demi-tour, au lieu de traîner le bras pendant la rotation. Contacts calculés sur le rig réel sans étirer les os ; doigts détendus en option, sans changer les autres contacts. La prise régionale est désactivée dans les anciens lieux ; leur objet `fourneau` fournit le cadrage de repli, les paroles et la 2D restent conservées.

Chapitre 2 rejoué avec succès en **3D / 2D (36,98 / 10,57 s)**, sources stables avant/après la régression et les parcours (`build/qa-campagne/reprise-ch2/main-forge-finale-v5/`). Les erreurs de matériau nul du RendererDummy restent présentes au contrôle 2D ; aucun échec de progression ni erreur de script. Contrôle du lot final : **32 scripts / 214 tests / 7 003 assertions**, aucun script ignoré ni erreur de parse. Import final sans erreur (le premier import parcourait les captures de build ; interrompu, exclu puis relancé correctement). `tools/check_data.py` : **2 111 données valides** ; **5 034 textes anglais complets** ; **1 700 fichiers de code ≤ 400 lignes**. Enveloppe et restauration du tableau, mouvements réduits, anciens espaces et séparation geste / déblocage vérifiés. Les 72 départs géométriques contrôlent le mentor et le fourneau ; la dernière approche contrôle aussi l’enclume. Les appuis sont des repères du rig, pas une validation des semelles du maillage sur chaque image.

Prise native finale construite : **928 images à 24 images/s, 38,67 s**, pilote Dummy, fenêtre minimisée dès sa création, piste vidéo seule. Approche et contact relus dans v4 (identiques au lot final) ; récupération finale v5 relue à deux images par seconde entre 27 et 30 s, captures natives complémentaires. Arrêt volontaire avant le combat des mannequins : **ne prouve pas une scène complète**. Distance paume/cible à l’ouverture de la réplique : environ **2,8 cm** sur cette prise. Pas d’avertissement de fermeture dans ce dernier journal ; les rétentions déjà observées dans les autres bancs restent ouvertes. [Approche](../qa/captures/campagne-2026-12-24/forge-kame-approche.jpg), [main et réplique](../qa/captures/campagne-2026-12-24/forge-kame-main.jpg), [retrait](../qa/captures/campagne-2026-12-24/forge-kame-retrait.jpg), [mesures et empreintes des sources](../qa/captures/campagne-2026-12-24/forge-kame-controle.json).

Limites artistiques : doigts et buste encore procéduraux, foyer frontal trop plat, végétation et lointain des Monts insuffisants. **18/20 non validé**. Le nouveau parcours continu depuis la sauvegarde exacte du chapitre 1 doit encore vérifier Ramata, Ngando et le courrier ensemble ; suite : présence et réactions des apprentis, puis alerte de Tidiane.

## Parcours continu des trois maîtres — `b3f55892`

Depuis l’exacte sauvegarde du chapitre 1 (`0acc3164b96e6174c868c937810411473dc75a3caf8d223885fea016be92aeaf`), code / données / outils figés : **19 237 images / 2 404,625 s à 8 images/s**, **83 repères**, sortie **0**, `SESSION_COMPLETE`, contrôle de session réussi et enveloppe relue (`SAVE_CH2_VALID source_region`). Vidéo encodée avec une seule piste, nombre d’images confirmé par ffprobe. Aucune sauvegarde de joueur ni drapeau ajouté après la reprise.

Vingt vues natives réparties et ciblées relues : arrivée, navigation, démonstration de Ramata / entrée en duel, remise de la masse près de Ngando, approche contournant l’enclume, main au feu / retrait, lecture et réponse sur la lettre, alerte, combats de la Passe / Tchami, raccord vers la Source. Ce survol ne signifie pas une revue de chaque seconde. Le film **précède la nouvelle approche des apprentis**. [Mesures, SHA et vues relues](../qa/captures/campagne-2026-12-24/chapitre2-b3f55892-parcours-controle.json), [Ramata](../qa/captures/campagne-2026-12-24/chapitre2-b3f55892-ramata.jpg), [remise](../qa/captures/campagne-2026-12-24/chapitre2-b3f55892-masse.jpg), [main](../qa/captures/campagne-2026-12-24/chapitre2-b3f55892-main.jpg), [lettre](../qa/captures/campagne-2026-12-24/chapitre2-b3f55892-lettre.jpg).

Constats conservés : le foyer reste trop plat ; l’alerte laisse les interlocuteurs mal regroupés, Kamé derrière Sékou dans un des plans. Les apprentis ne répondaient pas physiquement à la convocation ; nouvelle prise en cours, hors de ce film. L’environnement et certaines attaques restent en retrait. **18/20 non validé.**

## Les apprentis répondent à la convocation — 25 décembre

« Éla. Boué. Approchez. » est suivi d’une approche des deux vrais corps : Éla part d’abord, Boué un peu après ; ils s’arrêtent près de Kamé, à distance l’un de l’autre, avant « Maître ? ». Le premier cadrage de Sékou ne cache plus sa tête derrière le panneau ; le maître est tourné vers Kamé et la zone des apprentis. Orientation conservée dans la recette des Monts. Aucun dialogue, recrutement, récompense ou conséquence de Commandement modifié.

La première caméra était sous le talus, la suivante derrière une stèle : rejetées après revue native. Le plan final suit la hauteur réelle du personnage et passe à côté de la stèle ; celle-ci peut rester au bord droit sans cacher les apprentis. Le tableau des apprentis peut coexister avec celui du courrier : la recherche d’un insert parcourt désormais les vraies prises, de la plus récente à la plus ancienne, au lieu de supposer que la lettre est le premier nœud nommé `Interpretation`.

**33 scripts / 221 tests / 7 057 assertions** sur le lot final. Chapitre 2 réussi en **3D / 2D (38,18 / 10,70 s)** ; empreintes des sources identiques avant/après les contrôles (`build/qa-campagne/reprise-ch2/apprentis/final-v4/`). Le RendererDummy conserve ses avertissements de matériau nul en 2D ; aucun échec de progression ni erreur de script. Sept tests propres au lot : ordre des événements, vrais corps et espacement, orientation du maître, sauvegarde / reprise des deux tableaux et du cadrage du courrier, mouvements réduits, ancien lieu, visibilité face → caméra à huit instants, puis reprise après le recrutement canonique des deux apprentis (équipe inchangée, un seul corps visible chacun). Le premier banc de visibilité lançait son rayon depuis l’objectif et touchait la tête visée ; corrigé pour utiliser le sens visage → objectif du moteur, sans ignorer le décor. Recette de l’orientation comparée aux données ; **5 034 traductions**, **1 701 fichiers de code ≤ 400 lignes** et **2 111 données valides**.

Prise native finale **645 images / 26,875 s à 24 images/s**, état construit au soir, pilote Dummy, fenêtre minimisée dès sa création. Six points vidéo entre 2 et 26 s et vues natives ciblées relus ; aucun avertissement dans ce journal final, sans conclusion générale sur les rétentions mémoire. Arrêt volontaire avant le duel : ce n’est pas une preuve de chapitre complet. [Avant](../qa/captures/campagne-2026-12-24/apprentis-sekou-avant.png), [maître cadré](../qa/captures/campagne-2026-12-24/apprentis-cercle-sekou.jpg), [approche](../qa/captures/campagne-2026-12-24/apprentis-cercle-approche.jpg), [arrivée](../qa/captures/campagne-2026-12-24/apprentis-cercle-arrivee.jpg), [transmission](../qa/captures/campagne-2026-12-24/apprentis-cercle-transmission.jpg), [mesures](../qa/captures/campagne-2026-12-24/apprentis-cercle-controle.json).

L’ancien lieu conserve ses placements ; nouvelle approche seulement régionale. Marche existante réemployée, pas de nouveau clip artistique dédié. Prochaine priorité visible : regrouper les interlocuteurs de l’alerte et rendre l’arrivée de Tidiane lisible. **18/20 non validé.**

## Tidiane conserve le bon corps après l’ellipse

La revue de l’alerte montre encore le modèle d’enfant de Tidiane en exploration, alors que `tidiane_guerrier` utilise déjà `tidiane_adulte` (1,75 m) et que le portrait 2D le remplace dès `chapitre1.fini`. La règle d’âge commune déclare désormais cette même correspondance pour le compagnon non jouable. L’enfant reste au chapitre 1 ; aucun âge numérique de Tidiane n’est inventé. Un compagnon sans champ `heros` ne peut pas devenir par erreur le héros d’identifiant vide.

Contrôle isolé : **2 scripts / 31 tests / 536 assertions**, sans script ignoré ni erreur de parse (`build/qa-campagne/reprise-ch2/alerte/ages-final.log`). Le premier lancement avait ignoré le script d’âge à cause d’une indentation mélangée : résultat écarté et corrigé. Les départs de tous les chapitres conservent les âges attendus des jumeaux ; modèle d’enfant avant l’ellipse et adulte après, hauteur, identité non jouable et accord avec le portrait 2D vérifiés pour Tidiane. [Corps adulte dans le banc de l’alerte](../qa/captures/campagne-2026-12-24/tidiane-adulte-alerte.jpg) : état construit, avec le regroupement et les caméras encore en cours de travail. Cette vue n’est pas une preuve de parcours complet ; les films `b3f55892` et `eebbdce3` précèdent la correction d’âge.

## Les apprentis dans le parcours continu — `eebbdce3`

Depuis la même sortie exacte du chapitre 1 : **19 278 images / 2 409,75 s à 8 images/s**, **83 repères**, sortie **0**, `SESSION_COMPLETE`, contrôle de session réussi et enveloppe valide à la Source. Vidéo à piste unique, compte confirmé par ffprobe. Code et données figés ; audio Dummy, fenêtre minimisée dès sa création.

Six vues natives ciblées relues : appel de Sékou, début / fin d’approche, réponse d’Éla, lettre dans le second tableau et question de Kamé. Elles confirment l’approche et l’insert dans une partie où les apprentis sont réellement recrutés ; le survol général du film précédent reste une preuve séparée. [Approche dans la partie](../qa/captures/campagne-2026-12-24/chapitre2-eebbdce3-approche.jpg), [réponse](../qa/captures/campagne-2026-12-24/chapitre2-eebbdce3-replique.jpg), [courrier](../qa/captures/campagne-2026-12-24/chapitre2-eebbdce3-lettre.jpg), [mesures](../qa/captures/campagne-2026-12-24/chapitre2-eebbdce3-parcours-controle.json).

Ce film précède la nouvelle alerte et la correction du corps de Tidiane. À la fermeture : **24 instances ObjectDB et 10 ressources retenues**, aucune propreté mémoire générale revendiquée. Le jeu du maître en second plan, les matières et la végétation restent plus rudimentaires que les portraits. **18/20 non validé.** Les JPEG temporaires de `b3f55892` sont nettoyés après vérification du nombre d’images, de l’empreinte MP4 et des vingt vues natives conservées ; le film et les métadonnées restent disponibles.

## L’alerte arrive dans la cour — reprise du 25 décembre

Tidiane arrive en course, Éla et Boué se rapprochent ; Kamé fait quelques pas pour sortir du chevauchement avec Sékou. Les cinq corps finissent en groupe espacé avant l’annonce. Tidiane reprend son souffle ; les plans rapprochés montrent l’alarme, la réponse du maître et « C’est moi qu’ils cherchent. ». Au choix, Kamé est libre de ses gestes et regards de dialogue ; les deux options et leurs conséquences restent inchangées.

La prise réemploie le clip de course livré, avec vitesse de foulée réglée par personnage ; défaut inchangé en marche pour les autres prises et repli si un modèle n’a pas le clip demandé. Le corps du héros est relâché après le regroupement, tandis que le tableau des interlocuteurs reste jusqu’à la fin de la scène. Reprise et mouvements réduits atteignent le même placement sans rejouer la course ni recruter quelqu’un.

Contrôle du lot : **36 scripts / 258 tests / 7 775 assertions**, sans script ignoré ni erreur de parse. Six tests propres à l’alerte : ordre et choix conservés ; vrai corps adulte / clip de course ; espacement à cinq moments avec et sans quêtes facultatives ; reprise de l’enveloppe ; mouvements réduits et libération du héros ; ancien lieu sans déplacement régional. Les recrutements et le déblocage de CHANGER restent au récit. Import final sans erreur ; **5 034 traductions**, **1 702 fichiers de code ≤ 400 lignes**, **2 111 données valides**. **14 contrôles headless réussis** : prologue, chapitres 1, 2 et 11, trois fins du palais, chacun en 3D / 2D ; sources identiques avant/après la régression et les parcours (`build/qa-campagne/reprise-ch2/alerte/final/`). Départs directs indépendants, pas une partie continue ni une revue visuelle. Les avertissements de ressources et de matériaux du RendererDummy restent ouverts.

Prise native finale construite : **656 images / 27,333 s à 24 images/s**, pilote Dummy, fenêtre minimisée dès sa création, piste vidéo seule. Survol 0–27 s à 0,25 image/s et captures natives ciblées relus ; les huit premières images installent le banc avant le récit. Arrêt volontaire au choix, avant une réponse : pas de scène complète revendiquée. Le journal de cette prise finale ne signale pas de rétention, mais celles des autres parcours restent ouvertes. [Regroupement](../qa/captures/campagne-2026-12-24/alerte-monts-regroupement.jpg), [Tidiane](../qa/captures/campagne-2026-12-24/alerte-monts-tidiane.jpg), [maître](../qa/captures/campagne-2026-12-24/alerte-monts-sekou.jpg), [Kamé](../qa/captures/campagne-2026-12-24/alerte-monts-kame.jpg), [choix](../qa/captures/campagne-2026-12-24/alerte-monts-choix.jpg), [mesures](../qa/captures/campagne-2026-12-24/alerte-monts-controle.json). L’[ancien chevauchement](../qa/captures/campagne-2026-12-24/alerte-monts-avant.jpg) vient du parcours continu `b3f55892`, pas des mêmes conditions de prise.

L’ancien espace garde ses placements ; le modèle adulte de Tidiane est une correction commune. Paysage et lumière restent stylisés, les fenêtres trop uniformément lumineuses ; le jeu du groupe n’a pas la finesse de clips dédiés. **18/20 non validé.** Suite : nouveau parcours continu incluant l’alerte, puis la jarre de Sika au chapitre 3, dont le port n’est encore que décrit.


## Alerte revue dans le chapitre 2 continu — `bbb807ee`

Depuis la sortie exacte du chapitre 1 : **19 319 images / 2 414,875 s à 8 images/s**, **83 repères**, sortie **0**, `SESSION_COMPLETE`, contrôle de session réussi et enveloppe `SAVE_CH2_VALID source_region`. Le MP4 possède une seule piste vidéo ; audio Dummy, fenêtre minimisée dès la création. Code / données figés à `bbb807ee`, assets partagés.

Six vues natives relues dans ce parcours : arrivée des apprentis, annonce de Tidiane adulte, réponse de Sékou, aveu de Kamé, choix puis réaction de Tidiane. Les corps restent distincts et les visages dégagés. Cette revue ciblée complète la prise construite ; elle ne constitue pas un examen de chaque seconde du film. [Arrivée](../qa/captures/campagne-2026-12-24/chapitre2-bbb807ee-arrivee.jpg), [Tidiane](../qa/captures/campagne-2026-12-24/chapitre2-bbb807ee-tidiane.jpg), [choix](../qa/captures/campagne-2026-12-24/chapitre2-bbb807ee-choix.jpg), [mesures](../qa/captures/campagne-2026-12-24/chapitre2-bbb807ee-parcours-controle.json).

Les matières et l’interprétation procédurale restent perfectibles ; **18/20 non validé**. Le prototype de jarre du chapitre 3 est postérieur à ce film et reste en cours de calibration.


## La jarre de Sika devient un objet porté — chapitre 3

La jarre existante de la Maison des soins, haute de **0,80 m**, est prise à deux mains après une flexion des jambes, portée devant le corps dans la vraie locomotion puis déposée devant le porteur d’eau. La jarre d’origine et sa collision sont masquées pendant le portage ; les autres récipients restent en place. L’état `quete.eau` suffit à la reprendre dans un autre lieu ou depuis une sauvegarde. Aucun objet d’inventaire, malus de vitesse, pouvoir, texte ou montant de récompense ajouté : les **30 Cauris** et la fin de quête restent au récit partagé 2D / 3D.

Les mains corrigent la pose **après** toute nouvelle interprétation du corps ; les os ne s’allongent pas. Une erreur de suppression d’un accessoire frère pendant la destruction du lieu est corrigée. Neuf tests couvrent source / duplication, contacts avant levée, appuis, vraie locomotion, enveloppe et changement de lieu, tableau restauré, dépôt / nettoyage, sauvegarde achevée, ancien lieu et mouvements réduits.

Prise native finale construite : **623 images / 25,958 s à 24 images/s**, toutes fraîches, pilote Dummy, fenêtre minimisée dès la création, piste vidéo seule. Survol 0–25,95 s à 0,25 image/s et captures natives ciblées relus. Les huit premières images installent le banc ; le changement de lieu est construit après lecture de l’enveloppe, donc ce film ne prouve pas encore la traversée de toute la quête. Écart résiduel aux contacts jusqu’à **4,54 cm** sur les mesures natives au dépôt ; la pose reste procédurale. Sept RIDs de texture retenus à la fermeture de cette capture, pas de propreté mémoire générale revendiquée. [Prise](../qa/captures/campagne-2026-12-24/jarre-sika-prise.jpg), [port](../qa/captures/campagne-2026-12-24/jarre-sika-port.jpg), [dépôt](../qa/captures/campagne-2026-12-24/jarre-sika-depot.jpg), [jarre rendue](../qa/captures/campagne-2026-12-24/jarre-sika-rendue.jpg), [mesures](../qa/captures/campagne-2026-12-24/jarre-sika-controle.json).

Régression finale : **41 scripts / 290 tests / 8 280 assertions**, aucun script ignoré ni erreur de parse ; import sans erreur. Chapitre 3 final réussi en **39,98 s en 3D / 8,49 s en 2D**, sources identiques avant/après la régression et les parcours (`build/qa-campagne/reprise-ch3/final/`). **1 705 fichiers de code ≤ 400 lignes, 2 112 données valides, 5 034 textes traduits.** **18/20 non validé.**


## Jarre revue dans le chapitre 3 continu — `d03b3479`

**14 300 images / 1 787,5 s à 8 images/s**, **82 repères**, sortie **0**, `SESSION_COMPLETE` et contrôle de session réussi. Départ depuis la **sauvegarde exacte du chapitre 2 `bbb807ee`**, empreinte `d0262ba690d887a0becb794d49504bb3b29b29c2ad694dcec2126a3ba317f4d6`, copiée et comparée avant démarrage. Le réveil initial de Sika y était déjà joué : aucun départ debug ni remise à zéro. L’enveloppe finale valide la quête de l’eau finie, l’ellipse de Sika et l’équipe de Kamé conservée. Code / données figés à `d03b3479`, assets partagés ; fenêtre minimisée dès la création, Dummy et vidéo sans piste audio.

Onze vues natives relues : début de leçon et premier duel, approche / prise, marche avec la jarre, début / fin du dépôt et réponse du porteur, Owona et dernier mensonge d’Aya. Elles confirment la jarre dans le vrai trajet Maison des soins → cour. [Prise](../qa/captures/campagne-2026-12-24/chapitre3-d03b3479-prise.jpg), [port](../qa/captures/campagne-2026-12-24/chapitre3-d03b3479-port.jpg), [dépôt](../qa/captures/campagne-2026-12-24/chapitre3-d03b3479-depot.jpg), [mesures](../qa/captures/campagne-2026-12-24/chapitre3-d03b3479-parcours-controle.json). Revue ciblée, pas de chaque seconde.

Le film révèle la leçon d’Ahou déclenchée alors que Sika se tient encore près de l’autel, à distance des trois interlocuteurs : [avant](../qa/captures/campagne-2026-12-24/chapitre3-d03b3479-ahou-avant.jpg). Prochain lot : seuil d’approche, regroupement et plans lisibles. La gestuelle d’Owona et les effets réservés à la Vision restent à approfondir. Sept RIDs de texture retenus à la fermeture. **18/20 non validé.** Les JPEG temporaires des films `eebbdce3` et `bbb807ee` sont nettoyés après vérification des MP4, empreintes et vues natives conservées.


## La leçon d’Ahou commence auprès des élèves

Le déclenchement régional attend désormais Sika près d’Ahou (rayon **1,8 m**, centre **−44,5 / −43,2**) ; le trajet existant du bot l’atteint toujours. Sika rejoint la maîtresse, Ndèye et Tano se rapprochent, puis la caméra passe du groupe au visage d’Ahou. Le héros est relâché après la prise ; les **trois duels et toutes les répliques** restent inchangés. Le générateur régional garde ce réglage. Ce lot corrige l’approche et les cadrages : la démonstration complète de prise du bâton reste à travailler.

**42 scripts / 296 tests / 8 393 assertions**, sans script ignoré ni erreur de parse ; import sans erreur. Chapitre 3 réussi en **42,09 s en 3D / 8,72 s en 2D**. Code, données et scripts de test identiques avant/après ; seul l’UID du nouveau test est généré pendant l’import, différence conservée dans le rapport. Format initial du fichier des déclencheurs rétabli ensuite avec égalité JSON décodé vérifiée. **1 706 fichiers de code ≤ 400 lignes, 2 112 données valides, 5 034 textes traduits.** Six tests propres : seuil d’approche, vrais corps et espacement / appuis, enveloppe et restauration, caméras au-dessus du terrain / visibilité d’Ahou, mouvements réduits et ancien lieu, ordre des trois combats.

Natif construit final : **294 images / 12,25 s à 24 images/s**, toutes fraîches, Dummy et fenêtre minimisée dès la création, vidéo seule. Survol 0–12,25 s à 0,5 image/s et vues natives ciblées relus. Huit premières images d’installation du banc ; arrêt avant le premier duel. Le journal de cette prise ne signale pas de rétention, sans effacer les avertissements des autres bancs. [Approche](../qa/captures/campagne-2026-12-24/ahou-exercice-approche.jpg), [groupe](../qa/captures/campagne-2026-12-24/ahou-exercice-groupe.jpg), [leçon](../qa/captures/campagne-2026-12-24/ahou-exercice-lecon.jpg), [mesures](../qa/captures/campagne-2026-12-24/ahou-exercice-controle.json). Film continu postérieur à ce lot encore à produire ; **18/20 non validé**.


## Les glyphes de la Vision s’allument réellement

Après le fragment de Fatou et le déblocage écrit de VISION, trois tracés fins turquoise et or apparaissent sur la stèle de l’autel. Le cadrage d’insert suit cette surface ; la montée de lumière est progressive, sans pulsation ni nouvelle source sonore. L’effet est propre à Sika et au tableau en cours, ne modifie pas les matériaux partagés de l’autel et disparaît avec la scène. Reprise et mouvements réduits donnent les glyphes fixes. Aucun déblocage, choix ni résultat de combat n’est attribué à l’effet.

**43 scripts / 302 tests / 8 434 assertions**, sources identiques avant/après, aucun script ignoré ni erreur de parse ; import sans erreur. Chapitre 3 réussi en **40,17 s en 3D / 8,25 s en 2D**. Six tests propres : ordre avant la narration et après le déblocage, absence avant la Vision, trois glyphes / progression monotone / matériau préservé, mouvements réduits et insert, tableau sauvegardé / nettoyage, ancien lieu inchangé. Le contrôle des inserts passe aussi.

Prise native finale construite : **452 images / 18,833 s à 24 images/s**, toutes fraîches, Dummy et fenêtre minimisée dès la création, vidéo seule. Fragment et vrai déblocage joués par le récit ; arrêt sur la réplique des glyphes, avant le choix et le duel. Survol 0–18,83 s à 0,25 image/s et vues natives ciblées relus ; huit premières images d’installation du banc. Le journal de cette prise ne signale pas de rétention, sans validation mémoire globale. [Avant dans la partie `d03b3479`](../qa/captures/campagne-2026-12-24/vision-autel-avant.jpg), [révélation construite](../qa/captures/campagne-2026-12-24/vision-autel-revelation.jpg), [réplique](../qa/captures/campagne-2026-12-24/vision-autel-texte.jpg), [mesures](../qa/captures/campagne-2026-12-24/vision-autel-controle.json).

La revue du film `d03b3479` confirme un autre défaut : Ndèye proteste tandis que la caméra montre Sika, faute de corps de Ndèye pendant cette scène. Prochain lot : sa présence, l’approche d’Owona et le jeu des deux choix autour de l’autel. **18/20 non validé.**


## Ahou et la Vision dans le chapitre 3 continu — `a751c2cc`

Depuis la même sortie exacte du chapitre 2 : **14 374 images / 1 796,75 s à 8 images/s**, **82 repères**, sortie **0**, `SESSION_COMPLETE`, session et enveloppe valides. Quête de l’eau finie, ellipse de Sika et équipe de Kamé conservée ; code / données figés, assets partagés, Dummy et fenêtre minimisée dès la création, vidéo seule.

Quatre vues natives ciblées relues : [approche du groupe](../qa/captures/campagne-2026-12-24/chapitre3-a751c2cc-approche.jpg), réponse de Ndèye après le premier duel, instruction suivante d’Ahou et [glyphes dans la partie](../qa/captures/campagne-2026-12-24/chapitre3-a751c2cc-vision.jpg). La réponse révèle un regard encore pris par l’ancien tableau : [à corriger](../qa/captures/campagne-2026-12-24/chapitre3-a751c2cc-regard-a-corriger.jpg). La libération des acteurs et leur remplacement sans empiler les poses sont en cours de contrôle ; ils sont postérieurs à ce film. [Mesures](../qa/captures/campagne-2026-12-24/chapitre3-a751c2cc-parcours-controle.json). Revue ciblée, pas de chaque seconde ; sept RIDs de texture retenus à la fermeture, **18/20 non validé**.


## Les acteurs retrouvent le dialogue après leur prise

Les trois acteurs de l’approche d’Ahou sont relâchés après le regroupement : gestes et regards du dialogue peuvent reprendre, au lieu de rester sur le tableau. Une nouvelle prise du même acteur remplace désormais la précédente sans empiler les `PerformancePose` ; la destruction de l’ancienne prise ne libère plus la nouvelle par erreur. Les positions restent celles de la scène, le souffle précédent est restauré. Nettoyage différé pendant la destruction du lieu.

**44 scripts / 305 tests / 8 456 assertions**, sources identiques avant/après, import sans erreur ni script ignoré. **16 parcours réussis** : prologue, chapitres 1, 2, 3 et 11, trois fins du palais, chacun en 3D / 2D (`build/qa-campagne/reprise-ch3/handoff-final/`). Ce sont des départs directs de contrôle, pas une traversée unique ni une mesure de performance téléphone. Trois nouveaux tests : véritable porteur rejoué / état de souffle / ancien tableau supprimé ; enveloppe restaurée deux fois sans doubler une pose ni payer une récompense ; Ahou et novices rendus au dialogue.

Natif construit relu avant le premier duel : **294 images / 12,25 s à 24 images/s**, toutes fraîches, Dummy et fenêtre minimisée dès la création, vidéo seule. Survol 0–12,25 s à 0,25 image/s et captures ciblées relus ; huit premières images d’installation. [Ahou libérée pendant sa réplique](../qa/captures/campagne-2026-12-24/ahou-dialogue-libere.jpg), [mesures](../qa/captures/campagne-2026-12-24/ahou-dialogue-libere-controle.json). Pas de rétention signalée par le journal de cette prise, pas de validation mémoire globale. Le retour de Ndèye après duel sera revu dans un film continu plus récent que `a751c2cc`. **18/20 non validé.**

## Reprises après insertion d’une prise — correction isolée

Une ancienne sauvegarde v8 à l’autel pouvait reprendre sur une mauvaise étape après
l’insertion d’une prise, puis rejouer le bonus Ndèye : **4 → 8 reproduit** dans une
fixture QA isolée. Les nouvelles reprises portent des repères canoniques calculés avant
traduction ; les anciennes reprises main `143ef044` et QA `6540ccee` sont reconnues
lorsque leur correspondance est unique. Voir [méthode et limites](reprises-recit.md).
La mise en scène d’Owona est gardée à part pendant cette correction ; aucune sauvegarde
personnelle n’est utilisée.

Huit nouveaux tests : insertion avant une réplique après gain, reprise après paiement,
choix non fait et options réordonnées, réplique réécrite, deux anciennes fixtures de
l’autel, français → anglais, scène ancienne inconnue. **10 scripts / 98 tests /
1 670 assertions** avec les suites existantes de récit et de sauvegarde. Régression
élargie : **53 scripts / 391 tests / 9 893 assertions**, aucun script ignoré ni erreur
de parsing. Les `push_error` attendus par les tests de garde-fous sont distingués des
erreurs de script. **Seize parcours directs 2D / 3D réussis**, sources identiques avant/après : prologue, chapitres 1, 2, 3 et 11, trois fins du palais, dans les deux versions. Résultats dans
`build/qa-campagne/reprise-ch3/checkpoint-final/`. Tests headless / Dummy, profil QA isolé.
Le collecteur Git reproduit exactement les deux instantanés canoniques utilisés ;
513 scènes dans le manifeste suivi. **18/20 non validé.**

## Sika et Owona autour de l’autel — deux choix joués

Sika contourne le côté ouest de l’autel, se baisse derrière la stèle et conserve sa cachette
pendant le fragment. La Vision apparaît sur la face qu’elle regarde. Ndèye, Tano et Ahou
sont présents pendant ce récit ; Ndèye est filmée quand elle proteste. Si Sika se montre,
elle ressort par le côté et Owona avance vers elle ; si elle reste cachée, il contourne
la pierre pour la trouver. Corps, poses et clips existants ; aucune nouvelle attaque,
réplique, récompense ou règle de combat. Les prises régionales restent inactives dans
l’ancienne cour. Repère d’insert `autel` partagé avec l’objet existant, pour conserver un
cadrage valide dans l’ancien lieu.

La première direction de marche est calculée depuis la vraie arrivée vers le premier
angle du trajet. Les deux sorties sont testées contre le volume de collision réel de
l’autel, avec une marge de 27 cm, puis avec des capsules de rayon 24 cm contre le décor voisin, depuis six arrivées praticables ; séparation des deux corps conservée. La reprise
répétée retire l’ancien tableau avant de recréer les glyphes : un seul effet, sans bonus.
Neuf tests dédiés couvrent aussi les présences, les deux choix / groupes de combat, les
mouvements réduits, la cour ancienne, le premier virage, la hauteur de caméra et la visibilité du portrait.
La revue native reste nécessaire : le test statique des rayons ne reproduit pas toute
l’occlusion du visage en mouvement.

Un premier parcours complet termine l’histoire mais le bot repart vers un point ancien
après le déplacement joué : `STUCK` au point 54. Le dernier point redondant est supprimé
du seul parcours de contrôle et de son générateur ; la transition est maintenant testée
dès l’entrée dans le déclencheur automatique. Nouveau parcours intégral réussi en
**43,46 / 8,91 s en 3D / 2D**, puis **54 scripts / 399 tests / 10 804 assertions** sur ce
réglage, sources stables. Le contrôle suivant détecte encore une borne devant le portrait et sur le trajet. Le détour latéral / arrière est donc raccordé à la vraie arrivée de Sika ; Owona contourne aussi la borne. **Validation finale : 54 scripts / 400 tests / 12 453 assertions**, sources stables, chapitre 3 réussi en **43,88 / 8,03 s en 3D / 2D**, import sans erreur ni script ignoré (`owona-final-v4/`).

Deux prises natives finales construites, arrêtées avant les duels : **1 126 images /
46,917 s** (cachée), **1 130 images / 47,083 s** (se montre), 24 images/s, images fraîches,
une seule piste vidéo chacune. Dummy, fenêtres minimisées dès la création, profil QA
isolé. Survols des films à 0,2 image/s et vues natives ciblées relus ; les huit
premières images installent le banc de capture. [Cachette](../qa/captures/campagne-2026-12-24/owona-autel-cachette.jpg),
[Ndèye présente](../qa/captures/campagne-2026-12-24/owona-autel-ndeye.jpg),
[Owona contourne](../qa/captures/campagne-2026-12-24/owona-autel-contourne.jpg),
[Sika sort](../qa/captures/campagne-2026-12-24/owona-autel-sika-sort.jpg),
[portrait retenu](../qa/captures/campagne-2026-12-24/owona-autel-reponse.jpg),
[Vision côté Sika](../qa/captures/campagne-2026-12-24/owona-autel-vision.jpg),
[portrait rejeté](../qa/captures/campagne-2026-12-24/owona-autel-portrait-avant.jpg),
[mesures](../qa/captures/campagne-2026-12-24/owona-autel-controle.json).
Pas de rétention signalée dans les journaux de ces deux dernières prises, sans validation
mémoire globale. Modèles des novices et gestes encore inégaux ; retraite blessée et
approche d’Aya restent à jouer. Film continu plus récent à produire. **18/20 non validé.**


## Contrôle CI des classes — après `08bca0cb`

Le run `51804257097` échoue sur `check_core_tests.py` : `StoryCheckpoint` était exercée par les reprises de `StoryRunner`, mais aucun test ne nommait directement la classe. Ajout d’un cas direct sur deux répliques identiques, leur numéro d’occurrence et la conservation de la reprise après insertion / changement de cadrage. **10 scripts / 99 tests / 1 672 assertions** réussis ; les quatre tests Python du contrôle et son seuil de **175 classes** passent. Personnages, droits, version et traductions également vérifiés. Aucun code de jeu modifié par ce complément ; nouvelle CI à confirmer. Le film continu `08bca0cb` est terminé, session et enveloppe valides ; encodage et revue ciblée en cours.


## Chapitre 3 continu — `08bca0cb`

Depuis la sortie exacte du chapitre 2 `bbb807ee` (SHA identique) : **14 521 images /
1 815,125 s à 8 images/s**, **82 repères**, sortie **0**, session et enveloppe valides,
quête de l’eau finie, ellipse adulte et équipe de Kamé conservée. Sources de jeu figées,
assets partagés, Dummy, fenêtre minimisée dès la création, une seule piste vidéo ;
200,06 s de capture réelle. Sept RIDs de texture retenus à la fermeture.

Extraits du vrai film relus : Ahou / réponse après duel (source 132–161 s, revue locale
7–29 s à 0,2 image/s), autel / choix cachée (1 388–1 458 s à 0,125 image/s), Soin
(718–754 s, revue locale 4–36 s à 0,125 image/s). Vues natives ciblées en complément ;
pas de revue de chaque image du chapitre. Le regard de [Ndèye après duel](../qa/captures/campagne-2026-12-24/chapitre3-08bca0cb-ndeye-apres-duel.jpg)
et les bras d’[Ahou au dialogue](../qa/captures/campagne-2026-12-24/chapitre3-08bca0cb-ahou-dialogue.jpg)
sont libérés. [Cachette](../qa/captures/campagne-2026-12-24/chapitre3-08bca0cb-cachette.jpg),
[Vision de jour](../qa/captures/campagne-2026-12-24/chapitre3-08bca0cb-vision.jpg),
[Ndèye à l’autel](../qa/captures/campagne-2026-12-24/chapitre3-08bca0cb-ndeye-autel.jpg)
et [contournement](../qa/captures/campagne-2026-12-24/chapitre3-08bca0cb-owona-contourne.jpg)
sont revus dans cette partie. [Mesures](../qa/captures/campagne-2026-12-24/chapitre3-08bca0cb-parcours-controle.json).

La revue révèle la priorité suivante : au Soin, protection / blessure / mains lumineuses
restent racontées, [Sika reste debout](../qa/captures/campagne-2026-12-24/chapitre3-08bca0cb-soin-a-jouer.jpg).
Un retour de caméra vers Tano montre la cour alors que le groupe est dans la Gorge :
présences et placements à corriger avant de jouer la guérison. Ensuite : [retrait blessé
d’Owona](../qa/captures/campagne-2026-12-24/chapitre3-08bca0cb-owona-blesse-a-jouer.jpg)
et approche d’Aya ; gestes du traqueur à retenir, or des glyphes peu contrasté en plein
jour. Les modèles des novices et les peaux restent inégaux. **18/20 non validé** ; ni
équilibrage humain, ni écoute du son, ni performances téléphone déduits de ce film.


## Gorge — présence physique des novices aux deux étapes

Le film continu `08bca0cb` montrait Tano resté dans la cour lors du premier Soin.
Deux prises régionales de 2,4 s placent désormais les corps existants de Ndèye et Tano
au départ puis au fond de la Gorge. Les dialogues visent Sika et gardent les visages
lisibles ; les poses sont relâchées après le plan de groupe. Les reprises anciennes
sans tableau rétablissent aussi cette présence, sans déplacer Sika, rejouer une récompense
ou débloquer le Soin avant son événement. Les anciennes cartes et la 2D conservent leurs positions.

La première traversée a révélé une collision avec Ndèye dans la descente. Son placement
est décalé à côté du passage ; le nouveau contrôle vérifie la distance aux segments du
vrai trajet. Une première relance a été interrompue après une erreur de nom dans l’appel
au chargeur du test ; ce journal n’est pas une preuve verte.

Régression finale : **409 tests / 12 555 assertions dans 55 scripts**, sans erreur de script.
Parcours directs réussis : chapitre 3 **37,25 / 7,53 s en 3D / 2D**, prologue **7,36 / 7,23 s**, chapitre 5 régional **67,66 s**. Sources stables. Le nom inexistant `chapitre5` utilisé par le banc 2D complémentaire a été rejeté ; les variantes existantes Justice / Pardon passent ensuite en **16,83 / 17,96 s**, le palais en **14,41 / 6,13 s en 3D / 2D**. **Neuf parcours valides**, sources stables dans les deux lots. Journaux dans `build/qa-campagne/reprise-ch3/gorge-presence-final-v3/`.
Deux prises natives construites de **260 images / 10,833 s chacune**, 24 fps, muettes,
relues par échantillonnage et plan de groupe natif. Aucun avertissement de ressources dans
les deux journaux finaux de capture ; cela ne valide pas toute la gestion mémoire du jeu.
[Départ](../qa/captures/campagne-2026-12-24/gorge-depart-groupe.jpg),
[fond de la Gorge](../qa/captures/campagne-2026-12-24/gorge-soin-groupe.jpg),
[réponse de Tano](../qa/captures/campagne-2026-12-24/gorge-soin-dialogue.jpg)
et [mesures](../qa/captures/campagne-2026-12-24/gorge-presence-controle.json).

Limites : présence aux deux étapes, pas de suivi continu pendant la descente. La protection,
la blessure, la guérison et la fuite restent à jouer. Ces captures s’arrêtent avant le
premier combat ; le film continu du lot n’est pas encore produit. **18/20 non validé.**

## Gorge — le premier Soin se joue dans les corps

Reprise du lot après Codex (`1fe203c3`). La séquence racontée par des répliques entre
parenthèses est maintenant jouée par huit prises régionales, insérées dans `ch3_04_soin`
sans changer une réplique, un choix, un combat ni une récompense :

1. **Cueillette** : Ndèye marche jusqu’aux herbes, pose un genou, cueille de la main droite
   et range dans le panier posé à côté d’elle. Tano la rejoint.
2. **Alerte** : Tano se retourne vers la grotte, d’où la meute surgit dans le combat ; Ndèye se relève.
3. **Dernier chien** (après `meute_1`) : plan par-dessus l’épaule de Sika sur le chien qui
   arrive par le sentier, dans son dos ; Ndèye court s’interposer, le chien l’atteint aux
   jambes, elle tombe (clip de chute existant), le chien repart, Tano s’agenouille près d’elle.
4. **Premier Soin** (après le fragment et le déblocage écrit) : Sika contourne Ndèye,
   s’agenouille, pose les deux mains sur l’avant-bras blessé ; une petite spirale turquoise,
   six filaments turquoise / or et une lueur de courte portée apparaissent puis s’éteignent ;
   Ndèye se redresse, assise, et regarde son bras ; Sika regarde ses mains.
5. **Fuite** : Sika se relève, recule, court jusqu’aux fougères de la paroi et s’y accroupit.
6. **Revenir** : Sika ressort et revient se tenir devant Ndèye, tête basse. **Rester
   cachée** : Ndèye se lève, traverse le fond de la Gorge et s’accroupit près d’elle.
7. **Remontée** (après `meute_2`) : le groupe se rassemble, Tano tient le panier.

Trois types d’objets de prise nouveaux, tous faits de ressources déjà au registre :
`animal` (modèle et clips du chien sauvage du bestiaire), `accessoire` (panier
`paniers.glb` ramené à 34 cm, trois touffes `fleurs_1.gltf`, posés au sol ou tenus par un os)
et `soin` (rubans du shader de glyphes existant). Aucun nouvel asset, aucun son.
La lueur n’existe que pour Sika et seulement après `deblocage.voie.soin`. Mouvements réduits,
toucher pour passer et reprise donnent le tableau final : pas de caméra de prise, lueur fixe
qui s’éteint seule (ou absente à la reprise), chien déjà parti, un seul panier.
La 2D et l’ancien lieu `gorge_echos` ignorent ces prises.

**Tests** : `tests/integration/test_gorge_first_heal.gd`, huit tests / 256 assertions :
ordre des prises autour des répliques, combats `meute_1` / `meute_2`, +3 pour le retour
volontaire et 0 sinon, chaque branche ne joue que son retour, panier unique à taille de main,
main de Ndèye aux herbes, Ndèye sur le trajet du chien sans traverser ni Sika ni l’animal,
pattes au sol, chien reparti, lueur absente avant le déblocage puis faible (énergie < 1,
portée ≤ 1,2 m, sans ombre) avec les deux mains à moins de 30 cm de la plaie, Ndèye
redressée, Sika réellement dans les fougères puis retrouvée dans chaque branche, cinq
tableaux sauvegardés puis relus à leur place sans bonus rejoué, mouvements réduits,
poses / panier / caméra rendus en fin de scène, ancien lieu inchangé.
Suite complète locale lancée pendant les captures : **501 scripts / 3 140 tests, 3 138 réussis**.
Les deux échecs ne tiennent pas : le contrôle du regard de Tano a été lu avant sa retouche
(la donnée avait changé en cours de suite), et `test_linked_contact` mesure un temps de
contact qui a glissé sous la charge des rendus. Relancés ensuite avec les suites voisines :
**12 scripts / 80 tests / 3 520 assertions réussis**. Chapitre 3 rejoué en entier par les
bots, **3D et 2D réussis** (`chapitre3_region`, `chapitre3`), avec `allegeance.ndeye=13`
attendu. Tailles, données, traductions (aucun texte nouveau) et budget vérifiés.

**Films natifs muets par le vrai récit** (déclencheur automatique, répliques, fragment,
choix, deux combats, retour à la main) : « Revenir » **5 587 images / 232,792 s**,
« Rester cachée » **5 543 images / 230,958 s**, 24 images/s, une seule piste vidéo,
Dummy, fenêtre minimisée dès la création, profil QA isolé. Scène finie dans les deux cas ;
Allégeance de Ndèye **3** puis **0**, Soin débloqué, deux combats gagnés, étape `calme`.
Dans le banc, les combats sont joués par l’IA à vitesse 4 ; `meute_2` a été perdu cinq
fois puis gagné dans chaque film (Sika y entre avec 13 PV sur 180). Le banc rejoue alors
le combat, alors que le jeu recharge la sauvegarde : ces passages ne jugent ni le rythme
ni l’équilibrage. Films et journaux dans `build/qa-campagne/reprise-ch3/soin-final/`.
Relecture : survols à 1 image/s des deux films hors combats, planches à 2 images/s des
prises isolées, arrêts sur les contacts.
[Cueillette](../qa/captures/campagne-2026-12-24/gorge-soin-cueillette.jpg),
[alerte](../qa/captures/campagne-2026-12-24/gorge-soin-alerte.jpg),
[cause](../qa/captures/campagne-2026-12-24/gorge-soin-cause.jpg),
[contact](../qa/captures/campagne-2026-12-24/gorge-soin-contact.jpg),
[chute](../qa/captures/campagne-2026-12-24/gorge-soin-chute.jpg),
[mains sur la plaie](../qa/captures/campagne-2026-12-24/gorge-soin-mains.jpg),
[redressement](../qa/captures/campagne-2026-12-24/gorge-soin-redressement.jpg),
[surprise](../qa/captures/campagne-2026-12-24/gorge-soin-surprise.jpg),
[fuite](../qa/captures/campagne-2026-12-24/gorge-soin-fuite.jpg),
[revenue](../qa/captures/campagne-2026-12-24/gorge-soin-revenue.jpg),
[retrouvée](../qa/captures/campagne-2026-12-24/gorge-soin-retrouvee.jpg),
[panier porté](../qa/captures/campagne-2026-12-24/gorge-soin-panier.jpg)
et [repères](../qa/captures/campagne-2026-12-24/gorge-soin-controle.json).

**Ce qui reste approximatif** (constaté sur les films, non corrigé dans ce lot) :

- Ndèye à terre garde la fin du clip de chute, bras et jambes en croix ; une pose couchée
  plus ramassée demanderait une animation dédiée.
- Les mains de Sika tiennent le poignet et l’avant-bras tendu vers elle plutôt qu’une plaie
  dessinée : aucune marque de blessure n’existe sur le modèle, et aucun sang n’est ajouté.
- La lueur est volontairement petite ; en plan large de jour elle se lit peu, c’est le plan
  rapproché qui la porte.
- Le chien n’a que ses quatre clips (repos, marche, course, attaque) : pas de morsure
  tenue, il touche les jambes puis repart.
- La meute du combat sort de la grotte alors que le dernier chien arrive par le sentier,
  dans le dos de Sika ; le panier et les herbes restent visibles dans l’arène des combats.
- Dans la branche « Revenir », Ndèye répond encore assise et se retrouve debout au combat
  suivant sans s’être relevée à l’image.
- Le gros plan de la réplique de Ndèye pendant la cueillette montre surtout le haut de sa
  tête ; dans les fougères, une fronde passe devant son menton.
- La notification « Nouvelle voie : SOIN » n’apparaît à l’écran qu’au retour à la main, après
  le second combat, et non au moment du Soin : à examiner dans le film continu.
- Pas de son jugé, pas de validation téléphone. **18/20 non validé.**

## Autel — Owona recule blessé, Aya vient de la porte, glyphes lisibles de jour

Trois défauts encore ouverts après les lots de l’autel, constatés sur un film témoin du
récit avant correction ([Owona neutre](../qa/captures/campagne-2026-12-24/autel-retrait-avant.jpg)
pendant « Il recule, la main sur le flanc », et Mère Aya qui répond depuis la porte, à 32 m
du duel) :

1. **Owona blessé.** Une prise par branche (`autel_retrait_montree`, `autel_retrait_cachee`)
   suit le duel d’origine. Owona sursaute, recule d’un peu plus d’un mètre à l’opposé de
   Sika, le buste plié du côté touché, une main posée sur le flanc (contact mesuré sur son
   propre buste), genoux fléchis, pieds au sol. Aucune chute. La posture n’est pas rendue à
   la fin de la prise : il la garde pendant ses deux répliques et celle d’Aya, puis regarde
   Sika. La main change de côté selon la branche pour rester visible de la caméra.
2. **Mère Aya.** Son corps part de sa vraie place à la porte. Elle marche dans la cour
   pendant la cachette puis pendant la sortie de Sika ou le contournement d’Owona, et
   attend au bord de la cour pendant le duel. Après le duel, un plan large la montre
   finir son trajet entre les novices et la grande borne, puis s’arrêter face à Owona, à
   3,2 m (Sika montrée) ou 3,4 m (Sika cachée, côté ouest de l’autel). Son portrait
   n’arrive qu’ensuite, à cette place. Jamais plus de 3 m/s, aucun saut de position.
3. **Glyphes de jour.** L’or pâle se perdait sur la stèle claire en plein soleil. Chaque
   trait repose maintenant sur un sillon sombre à peine plus large (2,1 fois le trait, 55 %
   d’opacité), révélé avec lui ; turquoise `38e6dc` et or `e9bd67` inchangés, traits de 13
   et 11 mm. Aucune lumière, aucune émission relevée, aucun écran blanc : le contraste
   vient du fond local. Le sillon disparaît de lui-même sur la pierre sombre du soir.

Répliques, choix, groupes `owona_montree` / `owona`, +4 pour Ndèye ou 0, déblocage de la
Vision et étapes inchangés. Les prises de la cachette et des deux sorties ne changent que
par l’ajout d’Aya en marche. Mouvements réduits, toucher pour passer et reprise donnent
les tableaux finaux. La 2D et l’ancienne cour ignorent ces prises. Aucun nouvel asset.

**Tests** : `tests/integration/test_altar_aftermath.gd`, cinq tests / 4 264 assertions :
ordre duel → retrait de la bonne branche → trois répliques d’origine, un seul retrait,
+4 / 0 ; recul court sans décor ni retour vers Sika, main à moins de 5 cm de sa cible
entre hanche et poitrine et hors du corps, tête abaissée d’au moins 6 cm, posture tenue
après la prise ; Aya suivie tous les dixièmes de seconde depuis la porte à travers les
trois prises (aucun saut, décor, novices, Owona et Sika à plus de 90 cm), vue en marche
par la caméra plus d’une seconde sans décor devant elle, arrêt entre 2,5 et 4 m face à
Owona, rien entre eux ; sauvegarde relue dans un lieu neuf, deux fois, sans prise en
double, bonus ni duel rejoué ; mouvements réduits, fin de scène qui libère tout le monde,
ancienne cour inchangée. Un sixième test dans `test_altar_vision_glyphs.gd` vérifie le
sillon (un par trait, sous le trait, contraste de luminance supérieur à 4,5, couleurs et
énergie d’origine, aucune lumière, révélé avec le trait).
Avec les deux autres fichiers de l’autel : **3 scripts / 21 tests / 6 905 assertions**.
Suites voisines (Gorge, prises, reprises, plans, inserts) : **20 scripts / 135 tests /
5 274 assertions**. Chapitre 3 rejoué en entier par les bots, **3D et 2D réussis**.
Tailles, données, traductions (aucun texte nouveau) et budget vérifiés.

**Films natifs muets par le vrai récit**, de la cachette au retour à la main, duel compris,
de jour : Sika montrée **4 163 images / 173,458 s**, Sika cachée **3 695 images /
153,958 s**, 24 images/s, une seule piste vidéo, Dummy, fenêtre minimisée dès la création,
profil QA isolé, aucune erreur au journal. Scène finie dans les deux cas ; Allégeance de
Ndèye **4** puis **0**, Vision débloquée, bon duel gagné sans défaite de l’IA, étape
`mensonge`. Duels joués par l’IA du banc à vitesse 4, non jugés. Films et journaux dans
`build/qa-campagne/reprise-ch3/autel-final/`. Relecture : planches à 1,5 image/s des
séquences après duel et de la Vision, arrêts sur les contacts, comparaison avec le film
témoin.
[Recul, Sika montrée](../qa/captures/campagne-2026-12-24/autel-retrait-montree-recul.jpg),
[Aya arrive](../qa/captures/campagne-2026-12-24/autel-retrait-montree-aya.jpg),
[portrait d’Owona courbé](../qa/captures/campagne-2026-12-24/autel-retrait-montree-portrait.jpg),
[portrait d’Aya à sa nouvelle place](../qa/captures/campagne-2026-12-24/autel-retrait-aya-portrait.jpg),
[regard vers Sika](../qa/captures/campagne-2026-12-24/autel-retrait-montree-regard.jpg),
[recul, Sika cachée](../qa/captures/campagne-2026-12-24/autel-retrait-cachee-recul.jpg),
[Aya contourne l’autel](../qa/captures/campagne-2026-12-24/autel-retrait-cachee-aya.jpg),
[glyphes de jour dans le récit](../qa/captures/campagne-2026-12-24/autel-glyphes-jour-recit.jpg),
[avant / après de jour](../qa/captures/campagne-2026-12-24/autel-glyphes-jour-avant-apres.jpg),
[jour haut, jour bas, soir, nuit](../qa/captures/campagne-2026-12-24/autel-glyphes-moments-niveaux.jpg)
et [repères](../qa/captures/campagne-2026-12-24/autel-retrait-controle.json).

**Ce qui reste approximatif** :

- « Ses hommes se regroupent derrière lui » n’est pas joué : aucun soldat n’a de corps
  dans cette scène.
- Le recul utilise le clip de marche ralenti, joué à reculons, et non une animation de
  recul dédiée ; aucune marque de blessure sur le vêtement.
- Sika montrée, la grande borne blanche occupe le quart droit du plan large d’Aya.
  Sika cachée, Owona est vu de dos pendant l’arrivée d’Aya et Sika reste masquée.
- Le trajet d’Aya avant le duel se déroule hors champ ou en arrière-plan : c’est le
  dernier tiers, après le duel, qui est cadré.
- À la fin de la scène, Owona, Aya et les novices disparaissent d’un coup au retour à la
  main, et « Nouvelle voie : VISION » ne s’affiche qu’à ce moment : comportements
  antérieurs à ce lot, à examiner dans le film continu.
- Une reprise ancienne sans tableau place Aya directement au bord de la cour.
- Pas de son jugé, pas de validation téléphone. **18/20 non validé.**

## Chapitre 3 continu après les lots Soin et autel — `d6926cca` puis `bd2fb944`

**Procédure.** Copie exacte de `build/qa-campagne/film-ch2-bbb807ee/chapitre2_region-save.json` (SHA-256 `d0262ba6…7f4d6`) dans l'emplacement `qa_session_ch3` d'un profil QA isolé ; aucun départ de débogage, aucun drapeau injecté. Rendu natif 1170×540, fenêtre minimisée dès sa création, pilote audio Dummy, 8 images/s, vidéo sans piste audio. Conducteur : bot à lecture temporisée (vitesse 1, combats à vitesse 1). La sauvegarde personnelle n'est pas touchée.

**Premier film, `d6926cca`** : code 0, 200 s réelles, **15 004 images, 1 875,5 s**, session terminée, `problems` vide, 0 erreur au journal, 82 répliques repérées. Repères (image de début) : clé 130, exercice 561, quête de l'eau 3624, ruches 3917, Gorge 4518, Soin 5258 (choix 6413), calme 7456 (choix 7833), fougères 7999, chemin 9250, soldats 10332, fouille 11149, autel 11601 (choix 11902), mensonge 14384, retour du chapitre 4 14659.

**Sortie vérifiée.** Sauvegarde `trone-vacant` v8 lisible avec somme de contrôle ; `chapitre3.fini`, `ch3.etape = fin`, `ch4.etape = gorge` ; quêtes eau, fougères et ruches `finie` ; aucun drapeau du chapitre 2 perdu ; équipe de Kamé (`equipes.kame`) identique octet pour octet ; Allégeance de Ndèye 10 → 13, soit le +3 compté une seule fois ; voies Soin et Vision ouvertes ; neuf combats gagnés. Le bot a joué « revenir » dans la Gorge et « rester cachée » à l'autel, et partagé la ration.

**Défauts confirmés du jeu, corrigés.**

1. *Caméra d'exploration dans les branches* (images 3816 et 11520 : une fourche sombre couvre un tiers de l'image). Seuls les troncs arrêtaient le bras de la caméra, et les arbres semés n'ont aucun corps. Chaque arbre à branches basses déclare maintenant sa ramure en deux étages, couronne et fourche ([CameraCanopy], champ `ramure` des formes, semis compris) ; la caméra se pose devant, puis recule à 5 m/s. Ce volume n'est pas physique : ni le héros ni les rayons du jeu ne le rencontrent. Quatre commits (`7176ada5`, `9b7ff036`, `d559ec96`, `bd2fb944`), car trois films de contrôle ont montré tour à tour que les arbres de la cour étaient des semis, que la caméra passait sous la couronne à hauteur de fourche, puis que le banc dessinait après un pas de physique qui replaçait la caméra.
2. *Coiffes blanches tachées de rose et fendues à la nuque* (Mère Aya image 192, Sœur Néné image 7560 ; même corps que Sœur Ahou et cinq autres). Le masque de peau du visage prenait le tissu ombré pour de la peau : `masque_repeint.py` accepte un plancher de chroma (6,5 – 9,5 ici) qui sort le tissu neutre du masque. Des texels noirs du fond dessinaient la fente : `couture_coiffe.py` les referme avec le tissu voisin (8 488 texels). `cdb42d0c`.
3. *Maison des Soins* : « Mais j'ai peur de lui. » était un plan par-dessus la coiffe de Néné, Sika minuscule ; les pleurs de Sika n'avaient pas son visage. Plans imposés (`rapproche`, `gros_plan`) et humeurs posées. `96d6fd46`.

**Film de confirmation, `bd2fb944`** : code 0, 180,7 s réelles, **15 004 images, 1 875,1 s**, session terminée, `problems` vide, 0 erreur ; sauvegarde de sortie identique à celle du premier film (toutes les clés de la charge utile). Avant / après aux mêmes images : `docs/qa/captures/campagne-2026-12-24/ch3-continu-camera-avant-apres.jpg` (3816, 11520) et `ch3-continu-coiffes-cadrage-avant-apres.jpg` (7560, 192). Films : `build/qa-campagne/film-ch3-bd2fb944/film.mp4` et `film-leger.mp4` (dossier ignoré par Git).

**Défauts ouverts, par impact.**

- *Récit* : l'arrivée des soldats (« des lances, une bannière rouge… ») et « Ses hommes se regroupent » ne sont que du texte sur un portrait ; aucun soldat à l'image.
- *Continuité* : Ndèye, Tano et Ahou apparaissent comme alliés de combat alors que Sika explore seule (chiens du chemin, singes du belvédère) ; en branche cachée, Owona trouve Sika à l'autel, le duel se joue dans la cour, puis l'on revient à l'autel.
- *Mise en scène* : la première image d'un dialogue de quête montre l'épaule de Sika en très gros plan avec le bouton PARLER encore visible (3624) ; les bannières SOIN et VISION n'arrivent qu'au retour du contrôle ; les personnages d'une scène disparaissent d'un coup à sa fin ; geste de salut des novices répété.
- *Combat* : duel d'Owona long (environ 226 s à vitesse 1), un soldat tombé reste allongé tout du long.
- *Interface* : l'astuce du bestiaire s'affiche deux fois (vers 8690 et 9024). Le titre de lieu reste pendant les scènes d'arrivée : c'est une demande de Kevin, donc pas un défaut, mais il tient environ une minute dans la Maison des Soins.
- *Critique de l'équipe artistique (premier tour, 26/12)* : Soin refusé (9/20 des trois avis), autel refusé (13, 11 et 10/20). Second tour à faire avant le chapitre 4.

**Conducteur automatique, pas le jeu** : la route de discrétion traverse le milieu de la cour à côté d'un soldat ; Sika tombe environ 40 s pendant l'exercice d'Ahou et Ndèye finit le combat. **Banc** : première image grise ; il dessine après un pas de physique (d'où le dernier commit caméra).

**Tests.** `test_camera_canopy.gd` (4 tests : volumes déclarés, semis compris, calcul du recul, balayage 18 caps × 3 inclinaisons dans la vraie cour, dialogue laissé intact) ; test Python du plancher de chroma. Trois échecs de `test_skin_look` et `test_face_hd` n'apparaissent que lorsque ces suites tournent après d'autres (ordre) : elles passent seules, avec ou sans ces changements.

**Limites.** Un seul parcours de choix filmé en continu (revenir, cachée, ration partagée) ; les autres branches sont couvertes par les films des lots Soin et autel. Le son et le toucher sur téléphone ne sont pas jugés. Le recul de caméra sous un arbre n'a été vu qu'aux deux endroits du film et en test. **Aucun 18/20 n'est validé** : un film vert n'est pas une validation artistique.

## Gorge — premier Soin, second tour après la critique de l'équipe artistique

Premier tour refusé (9/20 des trois avis, `equipe-agents/chapitre3/`). Ce tour reprend les huit
points bloquants et une partie des points « à corriger ». Répliques, choix, combats, +3 / 0,
déblocage et sauvegarde inchangés ; seules deux répliques de récit reçoivent un cadre (`plan`).

**Ce qui change à l'image.**

1. *Morsure* (`contact`) : pose tenue de profil. Ndèye fait face au chien, dos à Sika, bras droit
   en garde ; le chien se cabre (22°) sur l'image d'attaque de son clip, figée 0,3 s, la gueule
   sur l'avant-bras droit. La caméra reste du même côté de la ligne Sika-chien que le plan `cause`
   (plus de saut d'axe).
2. *Chute* : Ndèye finit couchée sur le flanc, bras mordu replié vers l'objectif ; Sika recule,
   mains à la bouche, visage de peur ; Tano court et pose un genou. Cadre du côté de la tête.
3. *Où est la blessure* : l'avant-bras droit partout. Une trace sombre de trois sillons
   (`performance_mark.gd`, type `marque`, sans rouge) apparaît sur la manchette à la morsure, reste
   pendant la chute et le début du Soin, et se referme sous les mains (fondu de 1,3 s).
4. *Mains* : Sika pose un genou sans lame sous la robe, deux paumes sur l'avant-bras (cibles au
   tiers et aux deux tiers du membre réellement posé) ; la lueur naît sur la plaie et non à côté
   (`performance_heal.gd` lisait l'os au repos, il lit maintenant le point posé), sept filaments or
   et turquoise, portée 0,95 m, énergie 1,0.
5. *Redressement* : Ndèye s'assoit un pied à plat, une main en appui au sol derrière le bassin,
   puis regarde son bras. Tano a les mains sur les cuisses (plus de poings levés).
6. *Surprise* : plan poitrine de Sika seule, paumes ouvertes sous son regard, humeur `surprise`
   puis `peur`.
7. *Fuite* : Sika court jusqu'à la touffe de la paroi et s'y tapit ; plan de trois quarts dos,
   frondes aux épaules, Ndèye et Tano au fond.
8. *Retours* : « rester cachée » se filme par-dessus la touffe, Ndèye accroupie à découvert, les
   deux corps lisibles ; « revenir » montre Sika debout tête basse devant Ndèye assise, Tano
   s'écarte hors du cadre.
9. *Rocher flottant* des Monts au-dessus de la pente : retiré (`rocher_monts` 130 → 129 points,
   bloc `rocher_monts_84`), filtre équivalent dans `tools/region/source.py`. **Limite** : le
   générateur (Blender, scipy) n'a pas été relancé ici ; le JSON a été retouché à la main à
   l'identique de ce que le filtre produit.
10. *Répliques de récit* : « (Un dernier chien bondit…) » et « (Les mains de Sika s'allument…) »
    montraient une main ou une tête géante au premier plan (caméra de dialogue automatique entre
    trois corps serrés). Elles gardent le cadre écrit de la prise (`inserts` `chute` et `soin`).

**Outils du moteur ajoutés** : `cabre` et `fige` pour un animal en prise ; `vers` / `part` pour
viser un point entre deux os (mains, lueur, marque) ; `humeur` posée sur Sika dans ses prises.

**Preuves.** Deux films natifs muets par le vrai récit, combats compris, profil QA isolé, fenêtre
minimisée, audio Dummy : « revenir » **5 640 images**, « rester cachée » **5 625 images**, 0 erreur
au journal ; sorties `revenue` / `attendue`, Allégeance 3 / 0, `ch3.etape = calme`. Planches dans
`docs/qa/captures/campagne-2026-12-24/` :

- `gorge-soin2-morsure-jeu-24ips.jpg` et `gorge-soin2-morsure-profil-24ips.jpg` : 56 images
  consécutives à 24 images/s, de 0,5 s avant le contact à la chute, depuis la caméra du jeu et de
  profil avec la ligne de sol ;
- `gorge-soin2-mains-jeu.jpg` et `gorge-soin2-mains-dessus.jpg` : agenouillement et pose des
  mains, une image sur trois, caméra du jeu et vue de dessus ;
- `gorge-soin2-redressement.jpg`, `gorge-soin2-fuite-jeu.jpg`, `gorge-soin2-retour-jeu.jpg`,
  `gorge-soin2-retrouvee-jeu.jpg`, `gorge-soin2-fuite-retour-profil.jpg`.

**Tests.** `test_gorge_first_heal.gd` : la trace n'existe qu'après la morsure, à moins de 8 cm du
milieu de l'avant-bras posé ; Ndèye à terre ; la lueur à moins de 10 cm de la plaie ; chaque main
de Sika à moins de 16 cm ; trace refermée ; Sika dans la touffe et accroupie ; les deux répliques
gardent le cadre de la prise. 17 tests de la Gorge verts.

**Non traité, à juger.**

- *Visages de Ndèye et de Tano* (orbites sombres, plaques) : texture d'origine à une dizaine de
  pixels par centimètre, sans visage HD. Le remède est la chaîne `tools/assets/visage/` (lot à
  part, budget `visage`), pas cette scène.
- *Peau de Sika* orange saturé, décor des plans larges (terre étirée, grotte en blocs, cascade en
  rayures), boule jaune au-dessus de la jarre, panier fermé à trois pots : non repris.
- *Alerte de Tano* et *cueillette* : cadres et doigts inchangés.
- La morsure est une pose tenue 1 s, sans clip de morsure ; la chute passe de debout à couchée en
  une dizaine d'images par interpolation de pose, sans clip de chute dédié.
- Âge apparent de Ndèye et Tano (lus adultes) : décision de Kevin.

**Aucun 18/20 n'est validé.**

## Autel — après le duel, second tour après la critique de l'équipe artistique

Premier tour refusé (13, 11 et 10/20). Ce tour reprend les trois points bloquants et la plupart des
points « à corriger ». Répliques, choix, duels, +4 / 0, déblocage de la Vision et sauvegarde
inchangés ; trois répliques reçoivent seulement un cadre (`plan`, `objet`, `interlocuteur`).

**Ce qui change à l'image.**

1. *Owona blessé, branche « se montrer »* : pose refaite (buste enroulé sur la main, épaule du
   côté touché tombée, tête basse, poids sur la jambe opposée, pieds décalés), paume ouverte à plat
   sous les côtes, doigts étendus, coude collé. Plus de poing sur la hanche.
2. *Un seul flanc* : le flanc gauche dans les deux branches, sans miroir.
3. *La blessure reste à l'image pendant les répliques* : « (Il recule, la main sur le flanc…) » est
   un plan mi-cuisse où l'on voit la main, les deux soldats et Aya ; la réplique d'Aya est prise
   par-dessus l'épaule d'Owona, Aya de face à trois mètres, mains jointes ; « Je me suis trompé
   d'enfant » est le plan le plus serré, depuis le côté de Sika, Owona regarde Sika. Ces cadres sont
   écrits dans la prise (`inserts` `retrait`, `aya`, `aveu`) et ne dépendent plus de la caméra de
   dialogue automatique. Même côté de la ligne Sika-Owona que le recul.
4. *« Ses hommes se regroupent derrière lui »* : deux soldats (`chercheur_a`, `chercheur_b`, corps
   `garde_essomba` déjà présent dans la cour) marchent à 2 m/s jusque derrière Owona et s'y
   tiennent, tournés vers Sika. Aucun texte changé.
5. *Grenier blanc* : hors champ en branche cachée ; en branche montrée il reste une amorce au bord
   droit du plan de recul (moins de 10 % du cadre) et il sort des trois répliques.
6. *Mère Aya* : entre en marchant dans le plan du recul (visible avant son portrait), s'arrête à
   environ trois mètres, mains jointes devant elle.
7. *Glyphes* : sillon sombre élargi (2,1 → 2,9 fois le trait) et décalé de 4 à 6 mm vers le bas et
   la droite, pour lire un creux et non un autocollant ; toujours sans émission ni lumière ajoutée.

**Preuves.** Deux films natifs muets par le vrai récit, duel compris (profil QA isolé, fenêtre
minimisée, audio Dummy) : « se montrer » **4 163 images**, « rester cachée » **3 695 images** ;
sorties `montree` / `cachee`, Allégeance 4 / 0, `ch3.etape = mensonge`, Vision ouverte. Journal :
aucune erreur en jeu ; la branche cachée affiche à la fermeture « 4 resources still in use at
exit » (fuite de fin de processus, sans effet sur le film). Planches dans
`docs/qa/captures/campagne-2026-12-24/` :

- `autel2-recul-montree-jeu-2img.jpg`, `autel2-recul-cachee-jeu-2img.jpg` : le recul toutes les
  2 images depuis la caméra du jeu (60 images à partir de 3663 et de 3152) ;
- `autel2-recul-montree-profil-2img.jpg` (profil droit, ligne de sol) et
  `autel2-recul-cachee-profil-2img.jpg` (vue haute de côté : un buisson bouche le profil strict) ;
- `autel2-raccord-duel-retrait.jpg` : 16 images consécutives autour de la fin du duel, par branche ;
- `autel2-pose-tenue-1img-s.jpg` : une image par seconde pendant les trois répliques, par branche ;
- `autel2-aya-arrivee.jpg` : fin de marche et arrêt d'Aya, une image sur trois ;
- `autel2-aya-face-owona-large.jpg` : plan large d'Aya arrêtée face à Owona, par branche ;
- `autel2-glyphes-moments-niveaux.jpg` : jour, crépuscule, nuit × niveaux haut et bas, légendés.

**Tests.** `test_altar_aftermath.gd` : main gauche dans les deux branches, buste abaissé tenu après
la prise, nouveau test des deux soldats (visibles, venus de leur poste, derrière Owona par rapport
à Sika, hors décor, pas confondus) et des trois cadres écrits, Aya vue en marche par la caméra du
recul ; `test_altar_vision_glyphs.gd` : sillon décalé. 13 tests de l'autel verts.

**Non traité, à juger.**

- Le recul reste une interpolation de pose, sans clip de blessure dédié (la critique suggérait un
  clip Mixamo) ; la mâchoire serrée n'est pas posée.
- Peaux d'Aya (trois teintes) et d'Owona (crâne orange) : non reprises, relèvent de la charte
  `peaux.md`.
- Les glyphes restent visibles après le duel ; herbe vert acide et lumière dure du lieu ; cadence
  de marche d'Aya non mesurée contre son cycle.
- En profil, le grenier est tout près d'Owona en branche montrée : la mise en place tient au
  cadre, pas à un espace dégagé.
- Les deux soldats disparaissent avec les autres personnages à la fin de la scène, d'un coup.

**Aucun 18/20 n'est validé.**

## Chapitre 4 continu — `d52622d0` puis `11325f01`

Départ : copie exacte de `build/qa-campagne/film-ch3-bd2fb944/chapitre3_region-save.json` (sortie réelle du chapitre 3), profil QA isolé, rendu natif, fenêtre minimisée dès sa création, pilote audio Dummy, film sans piste audio. Robot `chapitre4_region`, aucun départ de débogage.

| Film | Commit | Images | Durée de jeu | Fin | Erreurs |
|---|---|---|---|---|---|
| Premier passage | `d52622d0` | 19 852 | 2 481 s | parcours terminé, chapitre 5 atteint | 0 |
| Contrôle final | `11325f01` | 20 098 | 2 512 s | parcours terminé, chapitre 5 atteint | 0 |

La sauvegarde de sortie du contrôle final est identique à celle du premier passage, à la durée de jeu près (`build/qa-campagne/film-ch4-11325f01/chapitre4_region-save.json`) : mêmes drapeaux, même équipe, mêmes récompenses, même choix. Quatre films intermédiaires (`93f4bbcb`, `5cd3b0b0`, `da5de963`, `847d7fea`) ont servi à régler le rempart.

### Trois défauts retenus et corrigés

1. **Le capitaine Ewané n'était pas à l'image** (`ch4_07_ewane`). Ses répliques tombaient sur le portrait de Sika, seule sur le Chemin des pèlerins. Il a maintenant un corps (`capitaine_essomba`), deux soldats et deux hommes de Kossa, distribués seulement pendant la scène. Quatre prises : il descend le chemin et s'arrête à distance de parole ; après le combat il est à genoux et les hommes de Kossa montent derrière les soldats ; selon le choix il repart avec ses soldats ou il est emmené, encadré par les deux villageois. La rencontre est jouée sur le plat du chemin (z ≥ 38) : la première mise en place, sur la pente, donnait des plongées.
2. **Rempart de Kossa** (`ch4_05_rempart`). « (Elle est devant l'enfant sans savoir comment.) » et les répliques suivantes étaient filmées dans le dos de Tano. Sika marche maintenant se placer bras ouverts entre l'enfant et le soldat, qui avance lance levée ; elle tient sa place après le fragment de mémoire ; après le combat les deux soldats s'enfuient vers le chemin, filmés par-dessus son épaule, et les deux dernières répliques gardent un cadre de groupe (Sika, l'enfant, la cheffe). Le second soldat a reçu un identifiant de corps distinct (`soldat_lance_b`) pour pouvoir être dirigé.
3. **Première réplique de Mère Aya au Bassin** (`ch4_02_maitrise`). Elle tournait le dos à l'arrivée de Sika : la caméra montrait sa nuque. Son orientation de départ est retournée (`aya_maitrise`).

Aucune réplique, aucun choix, aucun combat, aucune trace (`trace.misericorde`, `trace.durete`), aucun déblocage (`deblocage.voie.rempart`) n'a changé. Les prises sont inactives hors de `source_region` : la 2D et l'ancien lieu `chemin_pelerins` ne les jouent pas.

Planches : `docs/qa/captures/campagne-2026-12-24/ch4-aya-rempart.jpg` et `ch4-ewane.jpg` (images du film de contrôle final).

### Vérifications

- `tests/integration/test_ch4_ewane_parley.gd` : 7 tests, 65 assertions (ordre des prises autour des répliques et du combat pour les deux choix, traces et étape inchangées, Ewané et ses soldats à niveau et à distance de parole, genou posé, hommes de Kossa derrière les soldats, départ ou remise, Sika sur la ligne enfant-soldat bras ouverts, fuite des deux soldats, cadres écrits présents).
- `tools/test.sh -f region,ch4,dialogue_staging,linked_contact,story_cast` : 121 tests, 120 verts. L'écart est `test_linked_contact` (« bouclier_d_orage : contact du partenaire », 0,775 pour 0,93 ± 0,09). Il passe quand il est lancé seul (24 tests sur 24 avec `dialogue_staging`) et échoue quand la machine est chargée par un film en parallèle : il dépend du temps réel, pas de ce lot. À rendre déterministe dans un lot à part.
- `test_dialogue_staging`, en écart dans la suite complète précédente, repasse : l'erreur venait d'une lecture du fichier de prises pendant sa réécriture.
- Robot 3D `chapitre4_region` : BOT RÉUSSI. Robot 2D `chapitre4` : BOT RÉUSSI (270 s, 40 sauvegardes relues).
- `check_size` (1 729 fichiers ≤ 400 lignes), `check_data` (2 113), `i18n` (5 034 textes), `check_budget` : verts.

### Défauts ouverts du chapitre 4

- Dans le film continu, Ndèye et Tano ne sont pas visibles au rempart après le combat : la prise les place, mais le robot ne les a pas à cet endroit du parcours. À revoir avec un parcours humain.
- « (Une fille au collier. Sa main se pose sur la clé, sous sa tunique.) » : le plan reste sur le visage de Sika, la main sur la clé n'est pas montrée.
- Sœur Néné parle sans corps à l'image ; la réplique du villageois est dite par un des deux hommes de Kossa sans plan sur lui.
- Soldats vaincus allongés sur le chemin pendant la scène d'Ewané.
- Combats longs avec le robot : siège 575 s, Ewané 372 s, rempart 253 s, varan 196 s. Rythme réel non jugé.
- Pose de victoire bâton levé avant les répliques graves du rempart.
- Une villageoise d'ambiance (porteuse d'eau) se tient près du rempart : les cadres l'évitent, elle n'est pas dirigée.
- Non vérifié : téléphone, son, niveau moyen, anglais à l'image. Aucun 18/20 validé.


## Chapitre 3, troisième passe — `21bc96b2` (autel) et `27832f03` (Soin)

Réponse au second tour de critique. Scènes réelles filmées par le banc muet (fenêtre minimisée, pilote audio Dummy, profil isolé), deux branches par scène.

| Scène | Branche | Images | Fin | Drapeaux |
|---|---|---|---|---|
| Autel | montrée | 4 163 | finie | `montree`, `owona_montree`, `vision`, allégeance 4 |
| Autel | cachée | 3 695 | finie | `cachee`, `owona`, `vision`, allégeance 0 |
| Soin | revenir | 5 640 | finie | `revenue`, `soin`, deux meutes, allégeance Ndèye 3 |
| Soin | rester cachée | 5 625 | finie | `attendue`, `soin`, deux meutes |

- Planches : `autel3-cachee.jpg`, `autel3-montree.jpg`, `soin3-morsure.jpg`, `soin3-cadres.jpg` dans `docs/qa/captures/campagne-2026-12-24/`.
- Tests : `altar` 13/13, `gorge` 20/20 (nouveau `tests/unit/test_gorge_line_frames.gd`), `check_size`, `check_data`, `i18n` verts.
- Limites : gueule du chien fermée (pas d'os de mâchoire) ; après la coupe le chien finit son attaque puis repart ; le grenier occupe encore environ 15 % du cadre du recul en branche montrée ; cadre « Tes mains… » où Sika est en partie devant Ndèye. Reports listés dans `docs/etat-projet.md`. Aucun 18/20 validé.

## Chapitre 4, réponse au premier tour — `870e15a6`

- Film continu depuis `film-ch3-bd2fb944/chapitre3_region-save.json` : 20 114 images, 2 514 s, terminé, 94 repères, 0 erreur ; dossier `build/qa-campagne/film-ch4-870e15a6/`.
- Scènes réelles relues au banc : rempart (2 967 images, finie) et Ewané (7 399 images, finie, branche épargner).
- Tests : `ch4_ewane_parley` 8/8 (lance dressée puis abaissée vers l'enfant, une seule lance d'une prise à l'autre, corps de Ndèye et Tano), 140 tests de région et de mise en scène, `gorge` et `altar` verts après la retouche des accessoires ; robots 3D et 2D du chapitre 4 réussis ; taille, données, traductions, budget verts.
- Code : `game/story/performance_prop.gd` accepte une arme du registre `armes_combat.json` (aucune ressource nouvelle) et garde un objet sur son attache d'une prise à l'autre.
- Limites : branche « Livrer » non refilmée ; l'enfant reste debout ; lumière de Kossa, Bassin et combats non repris. Aucun 18/20 validé.

## Chapitre 5, premier passage — `a7c089f9`

- Film continu depuis `film-ch4-870e15a6/chapitre4_region-save.json` à `b08a2a95` : 31 162 images, 3 895 s, terminé, 0 erreur ; dossier `build/qa-campagne/film-ch5-b08a2a95/`. Relu sur 52 repères (convoi, Assiatou, Koffi, feu, Nafi, camp, falaises, épreuve, conseil, nuit, Grenier, tour, Massamba, serment).
- Trois défauts retenus et corrigés par les données : corps `epreuve_soldat` dans `data/recit/declencheurs/savanes_region.json` (jusqu'à `combat.falaises`), `interlocuteur: kame` sur deux répliques de Koffi (`ch5_07_conseil.json`) et sur la dernière de Nafi (`ch5_12_serment.json`). Aucune ressource nouvelle.
- Scènes réelles relues au banc après correction : épreuve (3 344 images, finie, combat compris), conseil branche Justice (733, finie), serment (1 198, finie).
- Tests : nouveau `tests/unit/test_ch5_line_partners.gd` 2/2 ; `ch5`, `savanes`, `kelenga`, `story_cast`, `dialogue_staging` 53/53 ; robot 3D `chapitre5_region` réussi ; robots 2D `chapitre5_justice` (455 s, 54 sauvegardes relues) et `chapitre5_pardon` (497 s, 64) réussis ; taille, données, traductions verts.
- Sauvegarde de sortie relue : `ch5.choix=justice`, `ch5.massamba=epargne`, `ch5.issa=capitale`, `serment.hautes_savanes=jure`, `nafi.compagne`, équipe Kamé, Tidiane, Nafi.
- Limites : le film continu n'a pas été refait après les trois retouches (elles sont vues scène par scène) ; branches Pardon, mère, Issa délivré, puits et vent non filmées en 3D ; Grenier très sombre ; 0 cauri et sac vide pour l'équipe de Kamé : limite du conducteur (il ne ramasse aucune trouvaille, aucun drapeau de trouvaille dans la sauvegarde ; les combats ne donnent pas de cauris par conception, partie neuve à trois baumes et aucun cauri), pas une récompense perdue. Aucun 18/20 validé.

## Chapitre 6, premier passage

- Film continu depuis `film-ch5-b08a2a95/chapitre5_region-save.json` à `6d905b97` : 28 992 images, 3 624 s, terminé, 0 erreur ; dossier `build/qa-campagne/film-ch6-6d905b97/`. Relu sur 68 repères.
- Compagnon de route : `StoryCatalog.travel_companions` lit la clé `compagnons` des déclencheurs d'un lieu ; `PartyFollowers.with_guests` l'ajoute aux suiveurs dans la limite des corps visibles, sans toucher à l'équipe ni à la sauvegarde. Ndèye suit Sika dans `lacs_region` tant que `chapitre6.fini` n'est pas posé.
- Prises ajoutées à `data/recit/interpretation_3d.json` (poses d'os, aucune ressource nouvelle) : `owona_genoux`, `owona_bascule`, `nanga_ebene` ; appelées par `ch6_11_owona.json` et `ch6_12_serment.json` (branche Ébéné revenu seulement).
- Scènes réelles relues au banc : réveil (538 images, finie), conseil branche Brume (680, finie), Owona branche repêcher (933, finie), serment avec Ébéné (1 078, finie). Au banc, le combat d'Owona est raccourci (option `--facile`, ennemis à 1 PV) : l'équipe de l'état de test perdait seize fois de suite ; le film continu, lui, le gagne normalement.
- Tests : nouveau `tests/unit/test_ch6_staging.gd` 4/4 ; 164 tests de région, de récit et de mise en scène ; robots 3D `chapitre6_region` et `chapitre6_region_jour` réussis ; robot 2D `chapitre6` réussi (454 s, 55 sauvegardes relues) ; taille, données, budget verts.
- Limites : film continu non refait après les retouches ; pas d'eau au sommet, Owona sort du cadre ; nombreuses actions encore racontées (liste dans `docs/etat-projet.md`). Aucun 18/20 validé.

## Dernière passe sur les chapitres 3, 4 et 5 — `f3be1d3e` à `09e6d0e1`

Demandée par l'équipe artistique après le film du chapitre 6 ; ce qui résiste est écrit ici comme limite ouverte, et la campagne passe au chapitre 7.

- **Soin (`09e6d0e1`)** : le chien part de 9 m, galope, bondit et reste accroché à l'avant-bras, avant-train levé (`hauteur` et `cabre` d'une bête dans `performance_animal.gd`) ; un plan serré de 0,6 s coupe sur ce contact. Chute : la pose `tombee` porte `_sol` ; `performance_pose.gd` pose alors le corps sur son appui le plus bas (bassin, épaule, tête, jambes) et non sur ses pieds, les jambes reposent ensemble. Scène réelle filmée : 5 640 images, finie. Tests `gorge`, `soin`, `performance`, `pose` : 71/71 (nouveau `test_gorge_fall.gd`, test de la morsure réécrit : chien en l'air au contact, retombé à 3,3 s).
- **Autel (`5698f4a0`)** : main d'Owona sous les côtes (`Spine1`), coude collé (`coude_serre`), appoint de lumière de la prise porté à 1,15 (`appoint`) ; branche cachée ouverte sur le cadre trois quarts face. Deux branches filmées : 4 163 et 3 695 images, finies. 42/42.
- **Chapitre 4** : villageois de « Donne-le-nous » amenés à hauteur d'Ewané (moins de 3,2 m de lui, plus de 3 m de Sika), insert du genou abaissé, lance qui descend en 1 s vers l'enfant avec un plan par-dessus l'épaule, course et arrêt de Sika visibles dans le même film (rempart 1 373 images, Ewané 1 454, finies). 39/39.
- **Chapitre 5 (`879150ee`)** : Nafi sur la place du conseil face à Koffi, Kamé en amorce ; « Une jeune » reçoit un corps de jeune femme (`pileuse`) ; deux braseros existants (`brasero_pied.glb`) portent les feux du conseil et ne sont construits que feu allumé (budget 600 000 triangles respecté) ; un même clip de parole joué à des vitesses et phases différentes selon l'orateur ; tache rouge de la gorge de Nafi repeinte dans sa texture existante ; fin d'ouverture de scène rendue en coupe franche. Conseil 733 images, serment 1 198, finies. 257/257.
- **Générateurs (`f3be1d3e`)** : `tools/region/recit_*.py` et `savanes.py` reproduisent maintenant exactement les données retouchées à la main (acteurs sans corps emprunté, compagnons de route). Toute retouche de distribution passe par eux.
- **Image blanche du serment** : ce n'est pas un défaut du jeu. L'enregistreur de capture dessinait une image avant que la nouvelle caméra ait reçu sa position ; il force désormais la transformation avant de dessiner (banc et `qa-film-next.py`, hors dépôt).
- Planches : `ch3-soin-derniere-passe.jpg`, `ch3-autel-derniere-passe.jpg`, `ch4-derniere-passe.jpg`, `ch5-derniere-passe.jpg` dans `docs/qa/captures/campagne-2026-12-24/`. Clips muets dans `build/qa-campagne/derniere-passe/` (non versionnés).
- Vérifications d'ensemble : suite complète 3 170/3 172 (286 742 assertions, 509 scripts, 2 196 s) ; les deux rouges passent seuls (17/17) et dépendent de l'ordre : marge de 2 mm entre le visage de Sika et la lueur du Soin, nœud de coiffure HD de Tidiane (non touché par cette passe) — à stabiliser ; robots 3D des chapitres 3, 4, 5 et 6 réussis ; robots 2D `chapitre5_justice` (455 s, 54 sauvegardes), `chapitre5_pardon` (497 s, 64) et `chapitre6` (454 s, 55) réussis ; taille 1 733 fichiers ≤ 400 lignes, 2 113 données valides, 5 034 textes traduits, budget d'assets respecté.
- **Limites ouvertes** : mâchoire articulée des bêtes (réservée à l'équipe) ; la gueule tient le poignet et le bas de l'avant-bras plutôt que son milieu exact, et la main passe derrière la tête du chien ; Ndèye tombe sur le flanc d'un seul mouvement, sans appui de la main ni rebond (aucune animation Mixamo de chute dans le dépôt, à importer avec ses droits) ; variantes de gestes de parole (un seul clip `talk`) ; regards vers l'objectif ou le ciel et plan de situation du conseil ; branches jurée, Pardon, mère, Issa délivré, puits et vent non filmées en 3D ; Grenier très sombre ; films continus des chapitres 3 à 5 non refaits après cette passe. Aucun 18/20 validé.

## Chapitre 7, premier passage

- Film continu depuis `film-ch6-6d905b97/chapitre6_region-save.json` à `b10675ed` : 37 876 images, 4 734 s, terminé, 82 repères ; dossier `build/qa-campagne/film-ch7-b10675ed/`. Un premier essai limité à 4 200 s s'arrêtait devant le Colosse (`film-ch7-b10675ed-partiel/`) : le chapitre est plus long que les précédents.
- Sauvegarde de sortie relue : `chapitre7.fini`, `serment.collines_de_fer=jure`, `ch7.choix=lame_felee`, `ch7.gibet=decroche`, `ch7.registre`, `ch7.mineurs`, `ch7.soufflet=rendu`, équipe Kamé, Tidiane, Nafi, Abena, 200 cauris.
- Trois défauts retenus et corrigés par les données, sans ressource nouvelle :
  1. L'intendant Bilé n'avait aucun corps à Sombe : une gélule bleue parlait à l'apprenti. Il reçoit le corps qu'il a déjà au combat du Colosse (`garde_essomba`, `combattants.json`), par `tools/region/recit_collines.py`.
  2. Dans la chambre de foudre, toutes les répliques de Bilé et l'agenouillement du Colosse se jouaient sur le visage de Kamé. Bilé et le Colosse (`colosse_fer`) sont maintenant présents dans `declencheurs/chambre_foudre.json` tant que `ch7.etape=coeur` ; deux répliques prennent le Colosse pour interlocuteur (`ch7_11_colosse.json`).
  3. Sur la crête, Abena tournait le dos à Kamé pendant ses deux répliques, derrière un paratonnerre ; elle fait face au chemin.
- Scènes réelles relues au banc après correction : Sombe (638 images, finie), crête (229, finie), Colosse (845, finie, combat raccourci par `--facile`). Planche `docs/qa/captures/campagne-2026-12-24/ch7-corps.jpg` (avant puis après).
- Vérifications : nouveau `tests/unit/test_ch7_cast.gd` 3/3 ; 265 tests de récit, de distribution, de région et de scène de combat verts ; robot 3D `chapitre7_region` réussi ; robot 2D `chapitre7` réussi (446 s, 49 sauvegardes relues) ; 1 735 fichiers ≤ 400 lignes, 2 113 données valides, traductions complètes (« The Iron Colossus » repris de la fiche de combat).
- Limites : film continu non refait après les retouches ; Bilé partage le corps des gardes d'Essomba (pas de modèle propre) ; le Colosse ne s'agenouille pas et la réplique qui le raconte reste sur Kamé ; « (Au loin.) » de Bilé au Fourneau sans corps ; coup porté à l'apprenti, registre jeté au feu, marteau posé, corde du gibet tranchée : racontés entre parenthèses, non joués ; première réplique de Kalla sur le plan large d'ouverture, une marmite au premier plan ; mine, cœur du Fourneau et chambre de foudre en volumes neutres et très sombres. Aucun 18/20 validé.

## Chapitre 8, premier passage

- Film continu depuis `film-ch7-b10675ed/chapitre7_region-save.json` à `9457c768` : 27 414 images, 3 427 s, terminé, 76 repères ; dossier `build/qa-campagne/film-ch8-9457c768/`. Sauvegarde de sortie : `chapitre8.fini`, `ch8.choix=bois`, `yande.compagne`, `serment.foret_racines=refuse` (issue prévue par le récit quand l'allégeance est trop basse : le conducteur ne fait aucune quête annexe), lieu `fleuve_region`, équipe active de Kamé pour le chapitre 9, 200 cauris.
- Trois défauts retenus et corrigés par les générateurs, sans ressource nouvelle :
  1. Au sommet (bois sacré), les six répliques de Zoa et de Bakary se jouaient sur le visage de Sika : aucun des deux n'avait de corps. `tools/region/recit_foret.py` place Zoa sur son terrain de combat et fait entrer Bakary une fois `acte.foret_racines.zoa_vaincu` posé, dans les deux branches (bois et clairière, où Kassoum est aussi présent).
  2. Au camp rebelle, Kassoum était filmé de dos, la nuque en gros plan ; il fait face à l'entrée du camp.
  3. À l'arrivée à Ekok, un taro géant couvrait un tiers du cadre : `tools/region/decor_foret.py` retire après tirage les taros et jeunes arbres à moins de 4,5 m de la scène (48 points en moins, le reste du semis est inchangé).
- Scènes réelles relues au banc : sommet branche bois (912 images, finie, combat raccourci), camp (309, finie), Ekok. Planche `docs/qa/captures/campagne-2026-12-24/ch8-corps.jpg` (avant en haut, après en dessous).
- Vérifications : nouveau `tests/unit/test_ch8_cast.gd` 3/3 ; 273 tests de récit, de distribution et de région verts ; robots 3D `chapitre8_region` et `chapitre8_region_paix` réussis ; robot 2D `chapitre8_bois` réussi (539 s, 57 sauvegardes relues ; le parcours 2D `chapitre8` n'existe pas) ; 1 736 fichiers ≤ 400 lignes, 2 113 données valides, traductions complètes, budget d'assets respecté.
- Limites : film continu non refait après les retouches ; branche clairière corrigée par les données mais non filmée ; Sika « à genoux dans la cendre » reste debout ; Bakary « à cheval » est à pied et son modèle paraît très jeune pour un général ; ouverture sombre de la lisière brûlée ; poteau devant Mâ Ekobo au conseil ; soins du camp et barrage du ravin racontés, non joués. Aucun 18/20 validé.

## Chapitre 6, second tour (critique de l'équipe artistique, 26/12)

Critique reçue : `equipe-agents/chapitre6/critique-tour1.md` (refusé, 8 à 9/20). Les trois bloquants unanimes sont traités ; ce sont des corrections, pas une validation.

1. **Pirogue.** Le chapitre s'ouvrait sur Ndèye debout dans l'herbe, à 27 m de l'eau. Une pirogue du décor existant (`pirogue_15`, `tools/region/decor_lacs.py`) a le nez sur la rive du chenal ; `chenal_pose` installe Sika couchée au fond et Ndèye à la poupe avant le rêve et le carton, `chenal_pirogue` joue les coups de perche et le réveil, les trois répliques se cadrent à bord (`sika`, `ndeye`, `eau`), `chenal_rive` rend la main à Sika sur la rive. Ndèye à bord est un corps de scène (`ndeye_pirogue`, `pendant: ch6_01_reve`) : une compagne qui suit le héros ne prend pas de pose. `recit_commun.py` accepte pour cela un sixième champ `pendant` dans la foule. Aucune ressource nouvelle : la perche est celle du modèle de pirogue.
2. **Chute dans le lac.** Owona attendait au milieu du plateau, à 30 m de l'eau. Il tient maintenant le bord est (`owona_sommet` en −78,8 ; −95), dos au lac visible dans le champ. `owona_bascule` le fait partir à la renverse, glisser sur le dos le long du talus et couler dans l'eau (`_sol`), en trois plans du même côté ; la réplique regarde l'eau qui se referme. Le repêchage a sa prise (`owona_repeche`, sur la berge).
3. **À genoux, debout, à genoux.** Il n'était jamais debout : sans `pieds_au_sol`, le genou plié flottait à hauteur d'homme, et le gros plan coupait les jambes. Les trois prises l'ancrent au sol et le plan de « C'était toi » est élargi, pris de l'épaule de Sika, genou et sol visibles. Caméra toujours au sud, Sika à gauche (saut d'axe levé).

Constat annexe : dans mes clips du premier tour, le carton recouvrait le dialogue. C'était un effet du banc, qui lançait la scène une seconde fois par-dessus le déclencheur d'arrivée ; en jeu le carton bloque bien la suite. Le banc pose désormais `recit.ch6_01_reve`.

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch6-tour2.jpg` ; clips `build/qa-campagne/ch6-tour2/` (pirogue 862 images, Owona repêché 1 050, Owona noyé 977, scènes finies). `tests/unit/test_ch6_staging.gd` 5/5 (départ sur le plateau, arrivée sous le niveau de l'eau, bord derrière lui, équipage à bord et sur l'eau, Sika rendue sur la rive) ; 313 tests de récit et de mise en scène verts ; robot 3D `chapitre6_region` et robot 2D `chapitre6` (454 s, 55 sauvegardes) réussis ; données, traductions, tailles et budget valides.

Encore ouverts au chapitre 6 : la pirogue ne bouge pas et ne tangue pas (un objet de prise ne s'anime pas en continu) ; Ndèye reste assise pendant le débarquement puis réapparaît derrière Sika ; pas d'éclaboussure ; peau de Ndèye, étreinte de Nanga, insert du collier, lampes du ponton et ciel brûlé non repris ; film continu non refait.

## Chapitre 3, autel : la main d'Owona (critique artistique, 26/12)

Critique : 12/20, refusé sur un point, la main à la hanche, coude sorti, du côté que la caméra ne voit pas, et les bras qui pendent à la dernière réplique. La blessure reste au flanc gauche (même duel, pas de miroir), mais la caméra des deux branches est à sa droite : la main gauche était donc cachée par le buste. La main droite croise maintenant le buste et se plaque sous les côtes, coude serré (`contacts.owona.Right`, lié à sa propre `Spine1`), en plus de la main gauche. Elle tient pendant les trois répliques, aveu compris.

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch3-autel-main.jpg` (branche montrée en haut, cachée en dessous) ; clips `build/qa-campagne/derniere-passe/ch3-autel-main-montree.mp4` et `ch3-autel-main-cachee.mp4` ; scènes réelles finies (4 163 et 3 695 images, duel compris). `tests/integration/test_altar_aftermath.gd` 14/14 avec un test nouveau sur les deux mains.

Limite : dans la branche cachée, Owona reste dans l'ombre portée du dortoir sur les plans larges ; la main se lit surtout au plan de l'aveu.

## Chapitre 3, Soin : la chute et le redressement de Ndèye (critique artistique, 26/12)

Critique : 14/20. Trois points repris.

1. **Chute d'un bloc, jambes raides.** Entre la morsure et le sol, deux poses nouvelles : `flechit` (les genoux cèdent, le buste part) puis `a_terre` (hanche au sol, genoux encore pliés), avant `tombee`.
2. **Tête et épaule décollées.** `tombee` penche le buste, le cou et la tête vers le sol et l'épaisseur d'appui passe de 0,11 à 0,08 m : la base du crâne descend de 0,27 à 0,21 m, l'épaule porte.
3. **Saut couché-assis à la coupe.** Elle passait de couchée sur le flanc à assise en une image. Au plan large, elle est maintenant sur le dos, en appui sur les coudes (`coude`), et se redresse à vue en 1,3 s avant de s'asseoir.

La portée de la lueur du Soin passe de 0,95 à 0,90 m : le visage de Sika restait à un millimètre du seuil du test, qui échouait selon l'ordre de passage.

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch3-soin-chute.jpg`, clip des deux prises `build/qa-campagne/derniere-passe/ch3-soin-chute.mp4` (banc d'essai des prises, le rond turquoise est le repère du banc) ; scène réelle complète rejouée avec la chute (5 640 images, finie). `tests/integration/test_gorge_fall.gd` 2/2, 53 tests gorge, soin et poses verts, dont celui de la lueur.

Limites : la coupe reste un raccord, pas un mouvement continu du flanc au dos (essayé : le corps décolle pendant le mélange des deux poses) ; la scène complète n'a pas été refilmée après le dernier réglage du redressement.

## Chapitre 4, rempart de Kossa (critique artistique, 26/12)

Critique : 14/20, deux points.

1. **L'enfant debout alors que le texte la dit couchée.** Le texte n'est pas touché : elle est couchée sur le dos (`couchee`, posée au sol par `_sol`) dans les cinq prises du rempart, sur une natte. La natte est une ressource existante du projet (`assets/decor/interieurs/natte_tissee.glb`, déjà utilisée à la maison de soins), posée comme objet de prise : aucune ressource nouvelle.
2. **L'arrêt de Sika, quatre images cachées par la tête du soldat et la hampe.** La caméra du premier plan est décalée d'un mètre à gauche (le soldat reste en amorce à droite, Sika est dégagée), Sika arrive en courant (`allures.sika: run`), freine sur une pose tenue 0,4 s, puis ouvre les bras ; le plan dure 3,5 s au lieu de 2,5.

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch4-rempart-tour2.jpg`, clip `build/qa-campagne/derniere-passe/ch4-rempart-tour2.mp4` ; scène réelle finie (1 397 images, combat compris, 0 erreur). `tests/unit/test_ch4_rempart_child.gd` 3/3 ; 11 tests du chapitre 4 verts ; robot 3D `chapitre4_region` réussi.

Limites : la hampe de la lance traverse encore le cadre pendant une demi-seconde à l'arrivée de Sika ; la tête de l'enfant n'est pas sur le traversin ; avant le début de la scène, l'enfant est encore debout dans la place (la pose n'existe que pendant les prises).

## Chapitre 5, conseil et serment : qui parle à qui (critique artistique, 26/12)

Critique : 13 à 15/20. Trois points repris, sur les deux scènes de la place.

1. **Regards vers l'objectif ou le ciel, personne ne sait qui est où.** Les deux scènes passaient par les cadres automatiques du dialogue. Chacune s'ouvre maintenant sur une prise (`conseil_place`, `serment_place`) : Kamé entre et se place face à Assiatou, plan large de situation, puis chaque réplique a son cadre écrit (`plan: insert`, un cadre par personne). Les corps et les regards sont tournés vers l'interlocuteur : au conseil Koffi, l'Ancien et la Jeune plaident devant Assiatou, puis tout le cercle se tourne vers Kamé après son choix (`conseil_verdict`), ou vers Kadi et Bouba quand la mère juge (`conseil_mere`) ; au serment Kamé se tourne vers Koffi pour sa question (`serment_vers_koffi`). Les visages sont cadrés au tiers haut, au-dessus de la boîte de dialogue.
2. **Assiatou en profil perdu au serment.** Son cadre est pris de trois quarts face, à une vingtaine de degrés de son axe, coiffe entière, le brasero hors du champ.
3. **La place en plein jour autour du rêve.** Deux causes. Le carton « Cette nuit-là, Kamé rêve. » laissait voir la place : le jeton `NUIT` est translucide (84 %), le carton est désormais opaque (`game/story/story_card.gd`, vaut pour tous les cartons). Et après le rêve on revenait sur la place au soleil : la scène se termine maintenant par un passage à Kélenga de nuit, comme le conseil, et l'écran reste noir entre la fin du rêve et ce passage (`StoryCard.hold`, seulement si la scène voyage ensuite). Le chapitre 6 repart au matin (`ch6_00_raccord`).

Constat annexe : Tidiane, qui suit Kamé, s'arrêtait devant Assiatou et bouchait son cadre. Il a un corps de scène au conseil et au serment, derrière Kamé (`conseil_tidiane`, `serment_tidiane`).

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch5-tour2.jpg` (conseil en haut, serment en bas) ; clips `build/qa-campagne/ch5-tour2/ch5-conseil-tour2.mp4` (branche Pardon, 853 images) et `ch5-serment-tour2.mp4` (1 291 images), scènes finies sans erreur ; la branche Justice du conseil a aussi été filmée. `tests/unit/test_ch5_council_staging.gd` 4/4 ; 286 tests du chapitre, du récit et des régions verts ; robot 3D `chapitre5_region` et robot 2D `chapitre5_justice` (455 s, 55 sauvegardes) réussis ; données, traductions et tailles valides.

Limites : le fût de l'arbre occupe encore le bord gauche du cadre d'Assiatou ; les regards sont fixés par groupe de répliques, pas réplique par réplique ; les branches Mère et Issa délivré ne sont pas filmées ; le réveil de nuit n'est pas visible au banc (il ne joue pas les voyages), il est prouvé par les robots et reste à voir dans un film continu ; même clip de parole pour tous, Nafi isolée de sa texture et flamme du foyer non repris ici.

## Chapitre 9, premier tour : Modou à l'image, le sacrifice de Pa Eboa, le festin (26/12)

Film continu `build/qa-campagne/film-ch9-0e356e78/` (46 800 images, 97 min, parcours `chapitre9_region` depuis la sauvegarde du chapitre 8, terminé sans erreur). Trois défauts retenus, tous de mise en scène.

1. **Le sacrifice de Pa Eboa se jouait dans une clairière, sans pirogue ni eau.** « Il pousse la pirogue dans le courant », « la perche tombe dans l'eau » étaient dits sur trois personnages debout dans l'herbe, à trente mètres de la rive. Après le combat, la scène passe maintenant sur la berge sud de l'île : Kamé est assis dans une pirogue à flot (ses compagnons ne s'y sont assis qu'au tour suivant : jusque-là une prise ne pouvait pas diriger un compagnon qui suit le héros, ils restaient debout autour de lui, et les deux gardes de Modou n'étaient pas dirigés non plus ; voir « Chapitres 7 et 8, second tour »), Ekwalla pagaie à la poupe, Pa Eboa pousse puis reste sur la berge, la perche à la main (`rive_pousse`, `rive_ordre`). Modou et ses deux gardes arrivent en courant, la lance frappe, Pa Eboa plie et tombe, la perche flotte (`rive_perche`). La pirogue est `pirogue_13` du décor : elle était enterrée sous trois mètres de terrain à (-100, 82), elle est posée sur l'eau à (-94, 43,6).
2. **Modou n'était jamais à l'image quand il parlait.** Ses deux répliques (embuscade, tour) tombaient sur le visage de Kamé : il n'avait pas de corps de récit. Il en a un pendant les deux scènes, ses deux gardes aussi à l'embuscade, et ils cèdent la place à leurs doubles de combat (`personnage_recit` dans `combattants.json`). Embuscade : il sort de l'ombre en courant, la lance sur Kamé avant la première réplique (`embuscade_lame`). Tour : il attend devant la tour (`tour_face`) ; vaincu, il recule jusqu'au bord, regarde Kamé, saute et disparaît dans le fleuve (`tour_saut`) ; Yao et Kamé ont leur cadre pour la fin.
3. **Festin d'Itôndo : image noire et marché vide.** Étondè parlait à quinze mètres de Kamé, le villageois était cadré de l'intérieur d'une case (image noire), Sahko « au bout du marché » n'existait pas à cette étape. Étondè vient à Kamé, le villageois s'approche, Sahko est là, les yeux baissés (`festin_table`) ; au nom de Modou, Étondè tourne la tête vers l'amont puis revient (`festin_amont`).

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch9-tour1.jpg` ; clips `build/qa-campagne/ch9-tour1/ch9-emb.mp4` (1 620 images), `ch9-tour.mp4` (1 039), `ch9-festin.mp4` (694), scènes finies, aucune erreur. `tests/unit/test_ch9_staging.gd` 4/4 ; 674 tests du chapitre, du récit, des régions et du combat verts ; robot 3D `chapitre9_region` réussi, robot 2D `chapitre9` réussi (880 s, 74 sauvegardes) ; données, traductions, tailles et budget valides.

Limites : le banc joue ces scènes de jour, alors que l'embuscade a lieu de nuit en jeu réel (torches des gardes non jugées) ; la pirogue ne glisse pas, l'éloignement est suggéré par les coupes ; des racines de palétuvier traversent la poupe ; Pa Eboa finit à genoux, pas étendu ; la réplique finale d'Ekwalla n'a pas été filmée (le banc prend la branche « perte ») ; Yao ne touche aucun levier ; même clip de parole pour tous. Non repris ici : épreuve du gué, veillée, aveu aux salines, funérailles.

## Chapitres 5 et 6, troisième tour : le noir avant le rêve, Owona à genoux (26/12)

Deux bloquants relevés par l'équipe artistique sur les seconds tours.

**Chapitre 5, serment.** Après le carton « Cette nuit-là, Kamé rêve », la place revenait en pleine lumière une demi-seconde avant le rêve. `StoryCard.play` garde maintenant son fond noir quand l'étape suivante est une vision (`keep`), seul le texte s'efface ; le routeur relâche le noir après le rêve, ou le tient si un voyage suit. Vérifié image par image sur `ch5-serment-tour3.mp4` : carton, noir, rêve, sans retour à la place. Test `test_the_night_card_keeps_its_black_until_the_dream`. Au conseil, les trois déserteurs et Tidiane regardent Assiatou pendant la délibération, la caméra du chef n'est plus sur l'axe de Kamé (données régénérées, non refilmées : limite).

**Chapitre 6, Owona.** La pose « un genou à terre » reprise du chapitre 4 gardait le bassin à 0,76 m et se lisait debout de face : la réplique « C'était toi » semblait dite debout. Owona tombe maintenant sur les deux genoux (jambes repliées, appui au sol), relève la tête, et son gros plan est pris à hauteur de son visage. Il bascule depuis les genoux (`bascule_g`), sans se relever ; le deuxième plan de la chute est pris depuis la berge, face à la pente : le corps dévale vers l'objectif, entre dans l'eau, et une gerbe jaillit. La gerbe est un nouvel objet de prise, `{"type": "gerbe"}` (`game/story/performance_splash.gd`), qui réutilise les particules « eclaboussure » du combat : aucune ressource nouvelle.

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch5-ch6-tour3.jpg` ; clips `build/qa-campagne/ch6-tour3/` (repêché 1 050 images, noyé 991, serment 1 291), scènes finies, aucune erreur ; 253 tests verts (`ch6,ch5,card,story,cast,performance,lacs`) ; robots 3D `chapitre6_region` et `chapitre5_region` réussis, robots 2D `chapitre6` (454 s, 55 sauvegardes) et `chapitre5_justice` (455 s, 55 sauvegardes) réussis ; données, traductions et tailles valides.

Limites : la gerbe n'a pas de cercles sur l'eau ni de son propre ; Owona dévale la pente sans vraie roulade (glissé à plat dos) ; non repris dans ce tour : pagaie en travers, Sika et Ndèye posées sur l'eau à l'ouverture, sauvetage sans contact, peau de Ndèye, ciel brûlé, collier, étreinte.

## Chapitres 7 et 8, second tour : le coup, la génuflexion, l'arrestation (26/12)

Critique de l'équipe artistique : `equipe-agents/chapitres7-8/critique-tour1.md` (bibliothèque du projet).

**Défaut commun annoncé (« la locutrice n'est pas à l'image »).** Deux causes, une fausse et une vraie.
- Fausse : mes films de banc du premier tour partaient du départ de débogage, où Abena et Yandé ne sont pas encore dans l'équipe. Une locutrice sans corps retombe sur le héros (`dialogue_staging.gd`, « voix hors champ »). En vraie partie elles ont rejoint l'équipe et sont cadrées. Le banc accepte maintenant `--rejoint=abena` ; les films de ce tour l'utilisent.
- Vraie : **Ndèye ne rejoignait jamais l'équipe en partie continue.** Le départ du chapitre 4 posait `ndeye.compagne` et notifiait « Ndèye part avec Sika » sans événement `rejoint` ; seuls les départs de débogage des chapitres 6 et 8 l'avaient comme combattante. En campagne suivie, Sika se battait donc sans elle et ses répliques du chapitre 8 se disaient sur le visage de Sika. Corrigé : `rejoint` dans `ch4_08_depart`, et rattrapage sans effet si elle est déjà là en tête de `ch6_01_reve` et de `ch8_01_lisiere` (sauvegardes antérieures). Test `test_ndeye_joins_the_road.gd`.

**Deux manques de l'outil de mise en scène, corrigés.**
- Une prise ne pouvait pas diriger un compagnon qui suit le héros (`StagingCast.find` le rendait sans modèle, la prise le sautait en silence). `PartyFollowers.hold()` le confie à la prise et le suivi le lâche jusqu'à la fin du tableau (`release`). Effet immédiat : Tidiane et Abena saisissent Bilé ; au chapitre 9, Nafi, Tidiane et Abena prennent enfin leur place dans la pirogue.
- Deux figurants du même rôle ne pouvaient pas être dirigés séparément : la distribution se cherche maintenant aussi par identifiant (`garde_a`, `bois_homme_b`). Effet : les deux gardes de Modou au chapitre 9 et les deux hommes de Bakary au chapitre 8 jouent.

**Chapitre 7.**
1. *Le coup de Bilé.* `sombe_menace` : Bilé marche sur l'apprenti, qui recule les mains levées ; la réplique se dit en plan à deux, le gibet dans le fond ; `sombe_coup` : revers du bras droit, la main va au visage (contact), l'apprenti part d'un pas, se courbe, la main à la joue ; sa réplique suivante est cadrée sur lui, courbé.
2. *Le Colosse.* `colosse_cle` en plan large : Kamé lève sa demi-clé (objet en main), le Colosse avance, penche la tête, met un genou à terre ; la réplique d'Abena est prise par-dessus l'épaule de Kamé, le Colosse incliné. `colosse_pris` : Kamé baisse la clé, Tidiane et Abena viennent tenir Bilé par les bras, tête basse.
3. *« Plus tard, au pied du Fourneau ».* Le voyage vers Sombé (et la pose `ch7.etape=serment`, qui y place le Doyen et Kalla) passe avant la réplique : elle ne se dit plus dans la chambre sur le visage de Kamé. Le banc n'exécute pas les voyages : vérifié par les robots 3D et 2D, pas encore par un film (limite).
4. *Capsule bleue de `ch7-corps.jpg`* : c'était la vignette « avant » de la planche du premier tour (volume provisoire déjà remplacé), pas l'état livré.

**Chapitre 8.**
1. *L'arrestation.* `bois_entree` : Bakary entre à pied depuis le nord du cercle, ses deux hommes derrière lui, bras tendu vers Zoa. `bois_chaines` : les deux hommes rejoignent Zoa, le saisissent aux bras, il tombe à genoux, tenu ; sa réplique est cadrée à sa hauteur, entre eux. Deux figurants ajoutés à la distribution (`bois_homme_a`, `bois_homme_b`, corps `garde_essomba` existant, après `zoa_vaincu`).
2. *« Il regarde Sika, longtemps ».* `bois_regard` : Bakary se tourne vers elle, champ à hauteur de regard puis contrechamp sur Sika ; la réplique reste sur lui, les yeux sur elle.
3. *Kassoum.* Le plan « large » cadrait un habitant à treize mètres de lui (d'où les deux costumes). `camp_cri` puis `camp_soupcon` : plan moyen puis gros plan pris près de Kassoum, bras tendu vers l'entrée puis bras refermés, avec lumière d'appoint.

4. *Choix « paix ».* La clairière des armes reçoit la même arrestation (`clairiere_entree`, `clairiere_chaines`, `clairiere_regard`, deux figurants `clairiere_homme_a/b`) ; scène finie au banc, robot `chapitre8_region_paix` réussi. Dans son plan large, les deux hommes entrent par le bord gauche et ne sont pleinement visibles qu'au plan suivant.

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch7-ch8-tour2.jpg` ; clips `build/qa-campagne/ch7-ch8-tour2/` (`ch7-sombe-coup`, `ch7-colosse-genou`, `ch8-bois-arrestation`, `ch8-camp-kassoum`), scènes finies au banc sans erreur de script. Tests : `test_ch7_staging.gd` 4/4, `test_ch8_arrest_staging.gd` 5/5, `test_ndeye_joins_the_road.gd` 3/3 ; 330 puis 302 tests verts sur les filtres de récit, distribution, régions et équipe. Robots 3D réussis : `chapitre4_region`, `chapitre6_region`, `chapitre7_region`, `chapitre7_region_fourneau`, `chapitre8_region`, `chapitre8_region_paix`, `chapitre9_region`. Robots 2D réussis : `chapitre4` (270 s, 40 sauvegardes), `chapitre6` (454 s, 55), `chapitre7` (446 s, 49), `chapitre7_fourneau` (225 s, 20), `chapitre8_bois` (539 s, 57), `chapitre9` (880 s, 74). Données, traductions, tailles et budget valides.

Limites : le revers de Bilé reste un geste posé, pas un clip de gifle (la main s'arrête à quinze centimètres du visage sur certaines images) ; les bras qui saisissent Bilé et Zoa sont tendus et raides ; la chambre de foudre reste sombre hors de la lumière d'appoint, et le combat du Colosse (salle noire, Bilé caché) n'est pas repris ; le Doyen Tchakounté (visage, barbe, peau) demande un modèle refait, non traité ici ; la fenêtre du bureau de Bilé n'existe pas dans le décor ; l'interface du combat du bois (lettres à la place des portraits) et le cavalier sans cheval ne sont pas repris ; banc de jour.

## Chapitre 10, premier tour : le tribut, la Pierre, le Feu-signal (26/12)

Film continu `build/qa-campagne/film-ch10-93e74a1c/` (commit `93e74a1c`, 43 500 images environ, 615 s réels, fenêtre minimisée, audio Dummy), repris de la sauvegarde de fin du chapitre 9. Le parcours va de l'arrivée au sentier jusqu'au message du chapitre 11 sans blocage : festin, tribut, soin de Tamo, veuves, bergeries, falaises, grotte, cavalier, Pierre du serment, tempête et choix de l'Hospitalité, serment de Mvondo, vision, frère de Tamo, tour et lettres, crêtes, porte, Ngambi, aube. Ndèye est dans l'équipe (rattrapage en tête de `ch10_01_sentier`), Tamo rejoint après son soin.

Trois défauts principaux, tous du même ordre : l'action décisive était racontée sur le visage de Sika.

1. **Le tribut.** Les coups du collecteur n'existaient pas à l'image. `tribut_corde` : Tamo s'accroche au bras du collecteur (contact des deux mains). `tribut_coup` : le collecteur lève une perche nue et frappe deux fois, Tamo se protège puis tombe à genoux, les deux hommes s'en vont sur le chemin. `tamo_soin` : Sika s'agenouille, les mains à ses côtes (contact), la lueur du Soin, il se redresse.
2. **La Pierre du serment.** La caméra finissait dans un pilier. `pierre_paume` : Sika monte sur le socle et pose la paume sur le monolithe, les glyphes s'allument sur la pierre (mêmes tracés que la vision de l'autel, agrandis). `pierre_aigle` : le Grand Aigle d'ardoise (modèle du bestiaire `grand_aigle_epreuve`) descend du ciel, Sika lève le bras contre le vent. `pierre_aigle_pose` après le combat : il est posé au sommet de la Pierre, la regarde, repart.
3. **Le Feu-signal.** Rien ne s'allumait. Ngambi reste à l'image après sa défaite (condition de distribution `ch10.etape=tour`) : `ngambi_fuite`, elle recule, se retourne et s'enfuit en courant. `feu_cle` : Sika lève la demi-clé, face caméra. `feu_flamme` : la flamme turquoise prend au sommet de la tour du col, puis sur la tour du fort en plan large. Nouvel objet de prise `flamme` (`game/story/performance_flame.gd`) : particules de flammes du combat teintées, cœur en goutte, lueur ; aucune ressource nouvelle.

Les compagnons visibles sont rangés hors de l'axe dans ces prises (au premier essai, le dos de Coumba bouchait le plan de la tour).

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch10-tour1.jpg` ; clips `build/qa-campagne/ch10-tour1/` (`ch10-tribut`, `ch10-soin-tamo`, `ch10-pierre-aigle`, `ch10-feu-signal`), scènes finies au banc sans erreur de script. Tests `test_ch10_staging.gd` 6/6 ; 335 tests verts sur les filtres de récit, distribution, régions et équipe. Robots 3D `chapitre10_region` et `chapitre10_region_renvoi` réussis ; robot 2D `chapitre10` réussi (960 s, 97 sauvegardes relues) ; données, traductions, tailles et budget valides. Le parcours 2D `chapitre10_renvoi` n'existe pas (seul `chapitre10` est défini).

Limites : pas de vache à l'image au tribut (aucun modèle de vache dans le dépôt), la corde non plus ; la flamme est stylisée (une goutte turquoise) et ne reste pas allumée dans la région après la scène, alors que le texte dit que « tout le nord se répond » ; seules deux tours s'allument dans le cadre ; Ngambi court au lieu de sauter du parapet au toit ; l'aigle n'a pas de clip de vol propre (clip de course) ; le cavalier de `ch10_05_cavalier` est raconté sans cheval ni cavalier à l'image (aucun modèle de cheval) ; les autres actions racontées du chapitre (festin, veuves, tempête, vision de l'anneau) restent sur un visage ; banc de jour, la scène du Feu-signal se joue de nuit en vraie partie.

## Chapitre 11, premier tour : le gué, la clé, Kouassi, la nuit (26/12)

Film continu `build/qa-campagne/film-ch11-d2fddedd/` (commit `d2fddedd`, 24 192 images à 8 images par seconde de jeu, 3 024 s de jeu, fenêtre minimisée, audio Dummy), repris de la sauvegarde de fin du chapitre 10. Le parcours va du messager jusqu'aux cartons « Fin de la partie II » et « Partie III » sans blocage : piste est, bascule, rumeur, piste ouest, gué, les deux moitiés du duel, clé, retrouvailles, Kouassi, nuit.

Trois défauts principaux.

1. **Le mauvais héros au gué, et Kamé absent des retrouvailles.** Après le carton « Rive est », aucun drapeau ne rendait la main à Kamé : toute la première moitié du duel se jouait avec le corps de Sika debout sur la rive de Kamé, son double en face, et les répliques de Kamé et de Tidiane sur le visage de Sika. Le corps de Kamé disparaissait ensuite à l'instant où la clé se referme, si bien que « … Alma. » et « Je t'ai lâché la main » n'avaient personne à l'image. Correctifs : `heros: kame` à la fin de `ch11_03_gue` ; distribution refaite dans `tools/region/recit_gue.py` (Kamé et Tidiane sur la berge est à l'arrivée de Sika, plus de seconde Sika, Kamé, Tidiane et Ndèye tenus jusqu'à l'étape `cle`). Prises : `gue_autre_berge` (Sika descend à l'eau, longue focale sur la silhouette de Kamé en face), `gue_kame_entre`, `gue_defi` (ils marchent l'un vers l'autre, profil large), `gue_genou_sika`, `gue_sika_releve`, `gue_a_genoux`, `gue_cle` (les deux moitiés glissent dans l'eau, s'emboîtent, veine turquoise puis clé blanche), `gue_alma`, `gue_main_tendue`, `gue_mains` (contact des mains d'Alma sur la main de Kamé). Nouvel objet de prise `cle_aube` (`game/story/performance_key.gd`) : géométrie de la clé de la vision du lac, aucune ressource nouvelle.
2. **Kouassi de dos.** Sa première réplique se cadrait dans son dos, sans entrée ni sortie. `kouassi_entree` : il arrive de l'est avec ses deux lanciers, vu par-dessus l'épaule des jumeaux, puis de face. `kouassi_retraite` après le combat : blessé, il recule puis regagne la berge.
3. **La nuit debout.** Tout le monde restait planté, Ndèye et Coumba parlaient sans corps, la Braise de vie et la chanson n'étaient que du texte. Deux compagnons seulement suivent le héros : le cercle est donc une distribution posée (Alma, Tidiane, Ndèye, Nafi, Coumba, étape `nuit`), comme Alma face à Kouassi. `nuit_cercle` (assis autour du foyer, flamme), `nuit_galette` (Nafi tend la galette à Coumba), `nuit_braise` (les mains d'Alma sur l'avant-bras de Kamé, lueur du Soin, la flamme grandit), `nuit_chanson`. Le Soin joue désormais quand Alma est une actrice de la prise (`soigneuse`), et plus seulement quand on la joue.

Preuves : planche `docs/qa/captures/campagne-2026-12-24/ch11-tour1.jpg` ; clips `build/qa-campagne/ch11-tour1/` (`ch11-gue`, `ch11-duel-kame`, `ch11-cle-retrouvailles`, `ch11-kouassi`, `ch11-nuit`), cinq scènes finies au banc sans erreur de script. Tests `test_ch11_staging.gd` 8/8 ; 237 tests verts sur les filtres de récit, distribution, prises, équipe et Soin, sans erreur d'analyse. Robots 3D `chapitre11_region` (842 s) et `chapitre11` (802 s) réussis ; robot 2D `chapitre11` réussi (283 s, 25 sauvegardes relues) ; données, traductions, tailles et budget valides. Le robot a attrapé un vrai blocage en cours de route : assis entre Alma et le foyer, Kamé restait coincé à la fin de la nuit ; les sièges des jumeaux ont été échangés et un test garde le chemin libre.

Limites : Kamé n'a pas sa lance dans les prises (l'arme équipée par une prise reste collée au corps et barrait les gros plans des retrouvailles) ; la chanson n'a pas de musique propre ; les lanciers de Kouassi reculent sans se retourner franchement ; Alma est un corps posé immobile pendant les quelques pas qui mènent à Kouassi ; l'hippopotame de la faune peut encore passer devant la caméra de combat ; banc au crépuscule, la scène du feu se joue de nuit en vraie partie.

## Relecture artistique : reprises des chapitres 7, 8 et 10 (26/12)

Points refusés par l'équipe artistique sur les clips des seconds tours, repris un par un. Scènes rejouées au banc (rendu natif, fenêtre réduite, pilote audio Dummy), zéro erreur de script.

**Chapitre 7.**
- « Il s'incline devant toi » était dit hors champ : seuls deux compagnons suivent le héros, Abena n'avait pas de corps à cet instant. Elle a un corps posé dans la chambre de foudre (`abena_chambre`), sa place dans la prise `colosse_cle` et un cadre à elle, Kamé la clé levée derrière.
- Le coup de Bilé partait sans armé : `sombe_coup` passe de 2,6 à 3,4 s, l'armé se tient une demi-seconde, le contact arrive à 1,15 s.
- Non repris : combat du Colosse trop sombre (éclairage du lieu), modèle du Doyen Tchakounté.

**Chapitre 8.**
- « Bakary entre dans le cercle » était dit alors qu'il était déjà au centre. Son corps attend maintenant à la lisière ; la prise `bois_seuil` / `clairiere_seuil` le fait sortir du couvert avec ses deux hommes, il donne son ordre de là, puis `*_entree` le fait entrer.
- Un passant traversait le gros plan de Yandé au camp : elle a un corps posé près de Kassoum le temps de la scène (`camp_yande`) et un cadre dessiné, en légère contre-plongée.
- Visage de Kassoum dans l'ombre : gros plan pris du côté de sa lanterne, avec une lueur d'appoint. Nouvel objet de prise `lueur` (`game/story/performance_glow.gd`) : une lumière ponctuelle sans ombre portée, donc peu coûteuse sur mobile.

**Chapitre 10.**
- Ndèye traversait Sika agenouillée : `tamo_soin`, `tribut_corde` et `tribut_coup` donnent leur place aux compagnons.
- Collecteur à contre-jour : cadre pris du côté éclairé ; « Une armée ? » a son cadre sur Ndèye.
- Feu-signal : le fort et la Pierre du serment répondent en deux plans de longue focale ; Yandé et Sika ont leur cadre ; scène rejouée de nuit.

Preuves : planche `docs/qa/captures/campagne-2026-12-24/relecture-ch7-8-10.jpg` ; clips `build/qa-campagne/relecture-ch7-10/`. Tests : `test_ch7_staging`, `test_ch8_arrest_staging`, `test_ch10_staging` complétés (26 tests verts sur les trois chapitres, aucun « Parse Error ») ; robots 3D `chapitre7_region_fourneau`, `chapitre8_region`, `chapitre8_region_paix`, `chapitre10_region` réussis ; données, tailles et traductions valides. Aucune donnée partagée avec la 2D n'a changé de texte.

Limites : le visage de Ndèye reste pâle au tribut en plein jour ; au seuil du bois, un totem borde encore le cadre selon l'angle ; les plans de crêtes montrent des flammes agrandies, pas un vrai relais de feux ; ces clips sont des scènes de banc, pas un nouveau film continu.

## Relecture artistique : reprise du chapitre 9 (26/12)

Les clips refusés dataient d'avant la correction des compagnons ; les scènes ont été rejouées au banc sur le code courant, l'embuscade de nuit, puis reprises.

- **Nuque de Kamé devant Modou** : le cadre de Modou est pris devant Kamé, de côté, la lance au premier plan.
- **Passagers debout, personne ne pousse** : les passagers sont assis depuis la correction des compagnons ; la poussée est filmée de profil, près de la proue, Pa Eboa arc-bouté qui avance de soixante-dix centimètres.
- **Sacrifice sans coup ni chute** : Modou porte un coup d'estoc tenu (`estoc`), Pa Eboa chancelle, plie le genou et finit étendu (`a_terre`) ; un second plan serré prend le relais du plan d'Ekwalla à 1,6 s. La prise passe à 5,2 s.
- **Saut de Modou illisible** : premier plan sur lui qui recule jusqu'au bord, second plan de profil sur la berge jusqu'à l'eau, avec une gerbe à l'entrée (prise de 5,6 s).
- **Levier et chaîne jamais montrés** : nouvelle prise `tour_levier` (Yao va au levier, pose la main, l'abaisse ; le levier est une perche existante qui bascule). La chaîne cédait déjà quand l'étape passe (`eau.cede`), mais la scène partait aussitôt à Itôndo : la prise `tour_chaine` vient après la pose de l'étape et montre la chaîne qui s'enfonce avant le voyage.
- **Mère Étondè, bras dorés et visage cireux** : non corrigé. Elle partage le corps de Yandé (`ramata`), dont les bras portent une armure dorée ; changer les teintes de sa tenue ne suffit pas (essai annulé). Il lui faut un corps ou une matière à elle : à confier à la passe modèles.

Preuves : planche `docs/qa/captures/campagne-2026-12-24/relecture-ch9.jpg` ; clips `build/qa-campagne/relecture-ch9/` (`ch9-embuscade-nuit`, `ch9-tour`), scènes finies sans erreur de script. `tests/unit/test_ch9_staging.gd` 5/5.

Limites : la pirogue ne glisse toujours pas ; le levier est une perche plantée, pas une pièce du treuil ; Modou court dans l'eau plus qu'il ne plonge ; la gerbe est petite dans le cadre ; le festin n'a pas changé.

## Chapitre 12, premier tour (26/12)

Film continu : `qa-film-next.py 12 chapitre12_region` depuis la sauvegarde du chapitre 11, commit `9ab2d7d6`, profil QA isolé, fenêtre minimisée, audio Dummy. 84 répliques, 1 282 s, terminé sans erreur ; sauvegarde de sortie `build/qa-campagne/film-ch12-9ab2d7d6/chapitre12_region-save.json`.

Trois défauts retenus et corrigés :

1. **Des locuteurs sans corps.** La novice, le geôlier, Bakary et le garde des faubourgs parlaient sur le visage de Kamé ; Tidiane et le messager étaient mal cadrés. Corps posés `pendant` la scène (`novice_portes`, `aya_tombeau`, `geolier_garde`, `bakary_camp`, `garde_patrouille`) et un cadre par locuteur dans neuf scènes.
2. **Des gestes écrits non joués.** `portes_novice`/`portes_ecart` (elle s'écarte), `aya_face`/`aya_ciseau` (le ciseau tendu et reçu), `tombeau_grave`/`tombeau_eau` (Alma grave à genoux, Kamé verse, gerbe et lueur turquoise sur la pierre, compagnons tenus hors du cadre), `camp_relais`/`camp_carte`, `camp_bakary`/`camp_collier` (il vient seul, mains ouvertes, baisse la tête), `fin_messager`/`fin_redresse` (course, essoufflement, plan sur l'allée des bannières), `geoles_garde`, `geoles_mariam` (elle se redresse), `patrouille_halte`.
3. **Des visages dans l'ombre.** Lueurs d'appoint dans la chambre d'Aya et dans les geôles (objet `lueur`).

Preuves : planche `docs/qa/captures/campagne-2026-12-24/relecture-ch12.jpg` ; neuf clips `build/qa-campagne/relecture-ch12/ch12-*.mp4`, tous finis sans erreur de script. `tests/unit/test_ch12_staging.gd` 4/4, `-f chapter12` 36/36, tailles, données et traductions vérifiées ; robots `chapitre12_region` (3D) et `chapitre12` (2D) réussis.

Limites : le modèle de Mariam mesure 1,15 m et se lit comme une enfant (aucun âge inventé, à trancher par la direction artistique) ; Alma reste en partie à contre-jour dans la chambre ; ni ciseau, ni carte, ni vasque portée ; au banc, Awa n'est pas dans l'équipe et sa réplique des geôles tombe sur Kamé (elle a son corps dans le film continu) ; les scènes de peur, de seconde, d'attaques liées, des toits et des appartements n'ont pas été reprises. Validation fonctionnelle seulement, pas artistique.

## Chapitre 13, premier tour (26/12)

Film continu : `qa-film-next.py 13 chapitre13_region` depuis la sauvegarde du chapitre 12, commit `45e246e9`, mêmes règles. 55 répliques, 1 482 s, terminé sans erreur ; sauvegarde `build/qa-campagne/film-ch13-45e246e9/chapitre13_region-save.json`.

Trois défauts retenus et corrigés :

1. **La preuve et le serment.** La fille de la sage-femme n'avait pas de modèle (gélule bleue) : corps `riziculteuse`. `mbanda_fille`/`mbanda_lit` : elle tend la feuille, Alma la déplie (objet `lettre`). `camp_braises`/`camp_fil` : Kamé tend la main, Alma noue le fil, plan sur les mains, compagnons écartés.
2. **Le garde du couloir.** Corps posé `garde_lampe` ; `couloir_garde` le fait sortir avec une lueur de lampe ; `couloir_jarre` montre la jarre ; `couloir_souffle` amène Kamé du côté de la caméra après le combat pour qu'Alma, qui se tourne vers lui, soit de face, et couche le garde battu. Le film continu de vérification (`build/qa-campagne/film-ch13-12dc5698/`, 57 répliques, 0 erreur) a montré qu'Awa n'obéit pas aux cadres posés tant qu'elle marche : ses répliques du couloir et de la chambre reprennent le cadrage par défaut, qui la montre.
3. **La chambre scellée.** `scellee_cle` (clé de l'Aube qui se joint, six lueurs turquoise et or qui montent, plan large), `scellee_table` (table de pierre ajoutée au lieu, lueur dorée), `scellee_lit` (testament déplié), `scellee_arme` (l'arme passe de la table à la main de Kamé, lueur chaude).

Preuves : planche `docs/qa/captures/campagne-2026-12-24/relecture-ch13.jpg` ; clips `build/qa-campagne/relecture-ch13/ch13-{preuve,couloir,garde,chambre}.mp4`, sans erreur de script. `tests/unit/test_ch13_staging.gd` 4/4, `-f chapter13` 18/18, tailles, données, traductions vérifiées ; robots `chapitre13_region` (3D) et `chapitre13` (2D) réussis sur `12dc5698`.

Essai abandonné : déplacer le serment au camp de l'Aube par une étape `lieu` en milieu de scène arrêtait la scène au banc ; le serment reste à Mbanda.

Limites : pas de feu ni de soir pour le serment ; table et salle en volumes neutres ; l'arme du roi reprend la lance du jeu ; salle du trône, jardins et retour au camp non repris. Validation fonctionnelle seulement.

## Chapitre 14, le siège, premier tour (26/12)

Film continu : `build/qa-campagne/film-ch14-33242cbe/` (35 répliques, 1358 s, 0 erreur, partie de `film-ch13-12dc5698`). Il couvre le conseil, la plaine, Modou, la brèche, la porte du fleuve, Kouassi, la jonction et l'entrée dans la cour du palais.

Trois défauts les plus pénalisants, tous de la même famille : les moments écrits du siège n'étaient que des gros plans de visage.

1. **Le conseil.** « Kamé plante la lance de son père » : aucune lance. Prise `conseil_lance` : la lance passe de la main au sol devant la tente et y reste. Sœur Ahou n'avait pas de corps (réplique sur un plan vide) : acteur `ahou_conseil`, présent seulement si `unite.veilleuses`.
2. **La plaine et la porte.** `plaine_lance` (Kamé lève la lance) ou `plaine_main` (Alma lève la main, lueur turquoise) selon le choix du joueur, puis `plaine_repos` qui rabaisse le bras avant la bataille (sinon le geste restait figé jusqu'au duel de Modou). Bakary (`bakary_plaine`) lève son bouclier dans `plaine_bakary`. Mère Étondè (`etonde_porte`, seulement si le Grand Fleuve a juré) montre la herse puis tombe (`porte_tombe`) avant la notification de sa mort.
3. **La jonction.** L'être cher qui se jette devant les flèches n'existait pas à l'image, et il change d'une partie à l'autre. Nouveau : un acteur de prise nommé `@fin.etre_cher|fin.etre_cher_blesse` est résolu par `game/story/performance_dynamic_cast.gd` (26 lignes) vers le personnage que le drapeau désigne ; treize corps `cher_<id>` (un par candidat de `data/armee/fins.json`) n'apparaissent que pendant la scène. `jonction_fleches` : il court, tombe, les jumeaux s'agenouillent ; `jonction_releve` : lueur du soin, il se relève (fins sans prix fort) ; `jonction_debout` : les jumeaux se relèvent avant « Le palais ».

Piège trouvé : une prise sans `plans` arrête le script (`scene_performance.gd`, `_apply`) ; le test du chapitre l'interdit. La lance tenue suit la prise de combat : bras levé à la verticale, elle se couche vers la caméra ; le geste « levé » garde donc le bras à mi-hauteur, lance droite.

Preuves : banc, `ch14-conseil.mp4`, `ch14-plaine-signal.mp4` (variante Alma), `ch14-plaine-bakary-modou.mp4`, `ch14-porte.mp4`, `ch14-jonction-prix-fort.mp4` (Nafi tombe), `ch14-jonction-blesse.mp4` (Tidiane se relève), 0 erreur de script ; planche `docs/qa/captures/campagne-2026-12-24/relecture-ch14.jpg`. `tests/unit/test_ch14_staging.gd` 5/5 ; tailles, données, traductions vérifiées.

Limites : aucune flèche visible ; la chute est une pose à genoux repliée, pas un corps étendu ; la lueur d'Alma sur la ligne se voit peu de jour ; le geste d'Étondè lit comme une main au visage ; Sékou garde le cadrage par défaut ; la brèche, Kouassi, la cour et les trois fins du palais ne sont pas repris ; modèles d'Étondè inchangés (un autre fil s'en charge). Priorité suivante : les bloquants de la relecture artistique du chapitre 11 (eau du gué brûlée, mains qui ne se touchent pas), puis le palais.

## Chapitre 11, bloquants de la relecture artistique (26/12)

Relecture de l'équipe artistique : refusé, 11/20, cinq bloquants. Repris au banc (`t-sika`, `t-kou`, `t-nuit`).

1. **Gué brûlé à blanc.** Cause trouvée par élimination (dalles enfoncées, reflets coupés : la bande restait) : la tache de lumière du soir posée sur le gué (`lueurs.taches`, `[0, 4.6, 12]`, `ffd890`) saturait le sable sous 12 cm d'eau. Teinte ramenée à `5c4c30` (donnée et `tools/region/gue.py`). En plus, le reflet du soleil sur l'eau est plafonné sous un angle rasant (`running_water.gdshader`, `glare_roughness`, `glare_specular`) : la bande blanche sous le soleil couchant disparaît.
2. **« La main tendue, prise ».** Dans `gue_mains`, les jumeaux se rapprochent (de 1,36 m à 1 m) pendant le geste : les mains se rejoignent ; cadre resserré.
3. **Braise de vie.** `nuit_braise` filmait à travers le feu ; caméra passée au sud-ouest, Alma penchée sur le bras de Kamé, et le cadre des répliques monte au-dessus du contact.
4. **« Je t'ai lâché la main ».** `gue_main_tendue` a son propre cadre sur le visage de Kamé penché (il passait sous le panneau).
5. **« Qu'il revienne ».** Cadre `alma` serré dans `kouassi_retraite` (une alliée occupait le premier plan).

Preuves : `ch11-cle-v2.mp4`, `ch11-kouassi-v2.mp4`, `ch11-nuit-v2.mp4`, planche `relecture-ch11-v2.jpg`. Test ajouté dans `test_ch11_staging.gd`. Limites : doigts non refermés (pas d'animation de doigts), peaux, ciel, feu de jour, bornes lisses et les autres points « sans bloquer » ne sont pas repris ; l'eau est un peu moins miroitante partout où ce matériau sert.

## Chapitre 14, le palais et les trois fins, premier tour (26/12)

Film continu `build/qa-campagne/film-ch14p-e6f17b51/` (de la cour à la fin du prix fort, 42 répliques, 1378 s, 0 erreur), puis banc scène par scène (antichambre, duel, exil, couronnement : 0 erreur de script). Planche : `docs/qa/captures/campagne-2026-12-24/relecture-ch14-palais.jpg`.

| Défaut | Correction | Preuve |
|---|---|---|
| Antichambre : Ebongué et Ngono sans corps (volumes gris), le meurtre raconté par le seul texte | corps empruntés (`modeles.json`, ressources existantes), sept prises `antichambre_entree`, `_poignard`, `_ngono`, `_fils`, `_coup`, `_akissi`, `_range`, treize répliques cadrées | banc `anti`, test |
| Mort d'Essomba : répliques sur un gros plan du torse vu du dessus | cadres `essomba_sol`, `kame_genou`, `veille` ajoutés aux prises existantes | banc `duel` |
| Fins : Essomba debout devant le trône à l'exil ; au couronnement, le griot sur le dos de Kamé et aucune main prise | `exil_trone`, `exil_colonne` (clé `hauteurs`, assis sur le siège, lettre en main, plan large final) ; `couronnement_fete`, `couronnement_mains` | bancs `exil`, `couronnement` |

Limites : les chutes restent une pose à genoux repliée ; pas de couronne ni de Mariam portée ; lettre peu lisible ; corps d'Ebongué et de Ngono provisoires (Sékou et Ahou reteints) ; Akissi et les corps quittent la pièce à la fin de la scène sans transition ; la fin du prix fort n'a pas été retouchée (cadres existants jugés lisibles) ; brèche et Kouassi à la porte vus au film du siège, non retouchés. Vérifié au banc, pas encore en film continu.

## Chapitre 13, bloquants de la relecture artistique (26/12)

| Bloquant | Correction | Preuve |
|---|---|---|
| Serment : carton « Le soir, au feu de camp » puis plein jour blanc et brume | scène coupée : `ch13_01_preuve` finit par `lieu: mbanda, moment: nuit`, nouvelle scène `ch13_01_serment` à l'arrivée (`ch13.etape=serment`) | banc `serment` (nuit, braises, silhouettes), robots 3D et 2D du chapitre réussis |
| Révélation sur Essomba dite de dos | cadre `kame` de `mbanda_fille` et `mbanda_lit` placé face à lui | banc `preuve` |
| Fil noué poignets à 40 cm | `camp_fil` : jumeaux à 0,8 m, cadre `mains` resserré | banc `serment` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-ch13-v2.jpg`. Limites : le nœud lui-même n'est pas animé (pas de fil visible) ; la feuille se déplie toujours sans geste de doigts ; chambre scellée non reprise dans ce lot (clé, arme, lueur, table) ; le changement de moment recharge le lieu (fondu de lieu entre l'aveu et le serment).

## Chapitre 14, le siège, bloquants de la relecture artistique (26/12)

| Bloquant | Correction | Preuve |
|---|---|---|
| Mort de l'être cher illisible | `jonction_interpose` (course, bras écartés devant Alma) puis `jonction_fleches` (impact, clip `chute` tenu, Kamé et Alma à genoux, main de Kamé posée sur le corps) | banc `jmort` (Nafi) |
| Blessé relevé en 0,6 s, de dos, sans contact | `jonction_releve` 5 s, main d'Alma sur le torse, lueur au sol, passage par un genou, de face | banc `jblesse` (Tidiane) |
| Bakary « lève son bouclier » main vide | accessoire `bouclier` en main gauche | banc `plaine` |
| Étondè, avant-bras devant le visage, chute verticale | bras levé sur le côté, chute étendue ralentie, cadre large | banc `porte` |
| Lance qui pivote seule et réapparaît plus loin | Kamé s'avance jusqu'à la lance avant le geste | banc `conseil` |
| Peaux vertes sous la lueur | points de lueur de `plaine_main` abaissés à 0,15 m | non revu au banc |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-ch14-siege-v2.jpg`. Limites : le clip `chute` est celui des combats, le corps tombe sur le dos bras ouverts quel que soit le personnage ; pas de flèches visibles ; Modou après son duel reste debout ; la herse et les hommes de Bakary ne sont pas montrés ; vu au banc seulement, pas en film continu.

## Chapitre 14, le palais et les fins, bloquants de la relecture artistique (26/12)

| Bloquant | Correction | Preuve |
|---|---|---|
| Dernière image : les mains ne se tiennent pas | `couronnement_mains` : contacts des deux mains vers un même point, plan serré puis plan taille | banc `couronnement` |
| « La couronne sur la tête », sans couronne | accessoire `couronne.tscn` sur la tête de Kamé, insert `couronne` | banc `couronnement` |
| Poignard lu comme une allégeance, coup de deux images | bras levé au-dessus de la tête, tenu 1 s, abattu et tenu 0,75 s | banc `anti` |
| Riposte d'Essomba illisible, main vide | sabre en main, bras levé puis abattu, Ebongué encaisse et tombe étendu | banc `anti` |
| Ngono en boule, main non jouée | chute étendue, Essomba à genoux, main tendue vers elle (contact) | banc `anti` |
| Mort d'Essomba : gros plan renversé, Kamé debout | inserts `essomba_sol` et `kame_genou` refaits, Kamé à genoux dans `essomba_yeux_fermes` | banc `duel` |
| Exil : silhouettes dans la salle vide, pas de lettre | jumeaux placés hors champ, lettre agrandie en main droite levée | banc `exil` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-ch14-palais-v2.jpg`. Ressource nouvelle : `assets/decor/recit/couronne.tscn`, maillages primitifs de Godot assemblés à la main pour ce jeu, sans source externe. Limites : la lettre reste peu lisible ; Ngono au sol est vue de dessus, pas de face ; le sabre d'Essomba apparaît au changement de plan ; pâleur d'Essomba sous la verrière non traitée ; retour en jeu caméra dans le dos non traité ; vu au banc seulement.

## Contrôle automatique des visages sous le panneau (26/12)

`DialogueLens.panel_drop(pose, visage)` rend de combien baisser la visée d'un insert pour que le menton de celui qui parle remonte au-dessus du panneau ; `insert_pose` l'appelle pour chaque insert de prise et écrit un avertissement « Visage sous le panneau : prise X insert Y baisser Z ». Procédure : lancer les robots 3D, chercher cette phrase dans leurs journaux, baisser de Z la hauteur du `point` de l'insert nommé, relancer. État au 26/12 : 40 cadres corrigés (chapitres 4, 7, 10, 12, 13, 14), 0 signalement au second passage sur les 14 robots des chapitres 4 à 14. Réserve du chapitre 11 levée au banc (« … Alma. », nuit). Limites : inserts de prise seulement ; pas de jugement sur les mèches, les profils ou les dos ; prologue et chapitres 1 à 3 non passés.

## Seconds tours des chapitres 13 et 14 (27/12)

| Refus | Correction | Preuve |
|---|---|---|
| Chutes sautées (Nafi, Étondè, Ebongué) | clip `chute` joué sans `clip_fin`, puis tenu avec `clip_fin` | bancs `jmort`, `porte`, `anti` |
| Blessé : de couché à bras en l'air | pose `assis` intermédiaire, prise de 6 s | banc `jblesse` |
| Main de Kamé au-dessus du corps, corps sous le panneau | Kamé rapproché, contact à 2 cm, cadre abaissé | banc `jmort` |
| Essomba planté dans le corps d'Ebongué, sabre détaché | frappe à 1,1 m, départ debout | banc `anti` |
| Kamé jamais un genou au sol | pose à un genou reprise de l'antichambre, cadre large | banc `duel` |
| Couronne lue comme un bac | bandeau d'or sur le front | banc `couronnement` |
| Lettre absente | feuille `lettre.tscn` en main gauche, cadre sur le roi assis | banc `exil` |
| Visage de Kamé coupé pendant le serment | plan plus large sur `camp_fil` | banc `serment` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-ch13-ch14-v3.jpg`. Ressources nouvelles, originales, faites de maillages primitifs de Godot : `couronne.tscn` (refaite) et `lettre.tscn`. Limites : dans le plan au sol, le visage d'Essomba reste tourné tête vers la caméra ; bras clairs d'Essomba non traités ; mains des jumeaux doigts ouverts ; Ngono vue de dessus ; vu au banc seulement.

## Chapitre 12, bloquants de la relecture (27/12)

| Refus | Correction | Preuve |
|---|---|---|
| Tombeau en bloc bleu nuit | pierre modelée à la place de la bâtisse `rocher` | banc `tombeau` |
| Caméra dans un pilier au retour au jeu | angle dégagé cherché à la fin d'une scène, sonde élargie à trois rayons ; `test_arrivee_3d` | banc `tombeau`, dernières images |
| Kamé traverse Alma | trajet par le nord en trois temps, prise de 5 s | banc `tombeau` |
| Eau versée bras le long du corps | calebasse en main, poses `porte` puis `verse` | banc `tombeau` |
| Ciseau : bras tendus à 1 m, mains vides | Alma s'avance, contact de main, ciseau tenu par Aya | banc `chambre` |
| Mariam trop petite | figure `mariam_grande` (1,40 m provisoire) après le prologue, aucun âge écrit ; `test_character_age` | banc `mariam` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-ch12-v2.jpg`. Contrôles : `-f character` 25, `-f model` 61, `-f portrait` 32, `-f ch12` 4, `-f chapter12` 36, `-f camera` 27, `-f dialogue` 76 ; robots 3D `chapitre12_region` et `chapitre4_region` (même lieu) réussis sans avertissement de visage ; robot 2D `chapitre12` réussi. Limites : le burin reste dans la main d'Alma pendant l'eau ; torchère du camp et toiles de l'étendoir sont des modèles à reprendre par l'équipe artistique ; Awa à confirmer en film ; `test_figures_painted_2d` échouait déjà avant ce lot.

## Chapitre 9, bloquants de la relecture (27/12)

| Refus | Correction | Preuve |
|---|---|---|
| Saut de Modou trop bref, trop petit, texte en retard | prise `tour_bord`, réplique, puis `tour_saut` : gros plan du regard, course, saut de profil, gerbe | banc `tour` |
| Pa Eboa à genoux, coupé par le cadre | clip `chute` joué puis tenu, cadre abaissé | banc `emb` |
| Pa Eboa pousse à 1 m de la coque | positions rapprochées de 0,5 m | banc `emb` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-ch9-v2.jpg`. Contrôles : `-f ch9` 5, `-f chapter9` 17, `-f performance` 20 ; robots 3D `chapitre9_region` et 2D `chapitre9` réussis (avant le dernier réglage du point de chute). Limites : torches peu lisibles, eau de nuit bleu électrique, estoc qui pivote ; vu au banc seulement.

## Chapitres 7, 8 et 10, relecture (27/12)

| Refus | Correction | Preuve |
|---|---|---|
| Ch. 7 : coup de Bilé en retard sur sa réplique | bras armé en fin de `sombe_menace`, frappe à 0,6 s de `sombe_coup`, mains de l'apprenti basses | banc `sombe` |
| Ch. 7 et 8 : caméra dans le sol ou dans un objet au retour au jeu | `open_turn` par sphère balayée, angle dégagé à la fin de chaque scène | bancs `sombe`, `camp` (héros posé contre une lampe) |
| Ch. 10 : mains de Sika à 30 cm de Tamo | Sika rapprochée à 0,7 m | banc `tamo` |
| `test_figures_painted_2d` rouge | trois acteurs 3D masqués en 2D | `-f figure` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-ch7-8-10-v2.jpg`. Contrôles : `-f ch7`, `-f ch8` 11, `-f ch10` 7, `-f chapter7` 26, `-f chapter8` 10, `-f chapter10` 21, `-f camera` 27, `-f arrivee` 4 ; robots 3D `chapitre7_region`, `chapitre8_region`, `chapitre10_region` réussis sans avertissement ; robots 2D `chapitre7` et `chapitre10` réussis. Limites : peau de Ndèye, feux des crêtes, saut d'axe et regards non traités ; vu au banc seulement.

## Troisième tour : palais, fins, siège, chapitres 13 et 12 (27/12)

| Refus | Correction | Preuve |
|---|---|---|
| Sabre au-dessus du crâne, poignard flottant | poing fermé (`_poing_Right`), Essomba en garde lame dressée | banc `anti` |
| Essomba les pieds dans le corps d'Ebongué | Ebongué recule de 0,55 m avant la chute, Essomba se dégage | banc `anti` |
| Tête d'Essomba à l'envers | insert filmé du côté des pieds | banc `duel` |
| Couronne en lingot à la tempe | anneau fermé, posé sur la tête au repos (`repos`) | banc `couronnement` |
| Mains des jumeaux à 10 cm | insert retiré, plan moyen des jumeaux côte à côte ; mains pas encore jointes de façon lisible (limite) | banc `couronnement` |
| Relevé du blessé en deux images, texte en retard | soin, réplique, puis relevé derrière une coupe | banc `jblesse` |
| Plan de deuil coupé au torse | insert reculé et abaissé | bancs `jmort`, `jblesse` |
| Serment coupé au sourcil | insert reculé à 3,1 m | banc `serment` |
| Aucune gravure sur la pierre | signe gravé, montré sur la réplique | banc `tombeau` |
| Awa parle, on voit Kamé | constat de banc : filmée quand elle est dans l'équipe (`--rejoint=awa`) | banc `mariam` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-troisieme-tour.jpg`. Limites : bras clairs d'Essomba (modèle), le modèle d'Essomba ne ferme pas la main (doigts presque sans poids), foyer du serment hors cadre, Ngono vue de dessus, Modou intact, herse, preuve en aplat blanc, ciseau, taille de Mariam ; vu au banc seulement.

## Quatrième tour (27/12)

| Refus | Correction | Preuve |
|---|---|---|
| Serment : cadre sur le paysage pendant la réplique | cause moteur : fin de prise sous une réplique ; la caméra de la réplique est gardée | banc `serment`, images 172 à 186 |
| Essomba mort, tête à l'envers | caméra haute côté pieds, tête à l'endroit | banc `duel` |
| Ngono vue de dessus | caméra basse de trois quarts, le fils derrière | banc `anti` |
| Signe flottant au-dessus de la pierre | abaissé et incliné sur la pierre | banc `tombeau` |
| Kamé collé derrière Tidiane | décalé de 0,6 m | banc `jblesse` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-quatrieme-tour.jpg`. Limites : visage de Ngono caché par la coiffe, visage d'Essomba petit, peau claire d'Essomba (modèle), pas d'arme avant le duel, mains des jumeaux, Kamé encore proche de Tidiane. Restent à traiter : bloquants des chapitres 7, 8 et 10 de la relecture du 27/12.

## Chapitres 7, 8 et 10, seconde relecture (27/12)

| Refus | Correction | Preuve |
|---|---|---|
| Ch. 7 : armé d'une image, main arrêtée à 40 cm | recul d'épaule sur huit images, Bilé rapproché, main qui traverse | banc `sombe`, images 286 à 318 |
| Ch. 8 : orbites bouchées de Kassoum | lueur devant le visage, caméra à hauteur d'yeux | banc `camp` |
| Ch. 8 : Yandé regarde hors champ | caméra dans l'axe de Kassoum | banc `camp` |
| Ch. 10 : saut d'axe | insert du même côté que la prise | banc `tamo` |
| Ch. 10 : mains sur l'épaule | contact sur les côtes | banc `tamo` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-ch7-8-10-v3.jpg`. Non traités : retour en jeu au camp (ch. 8), feux de crête, ciel brûlé, peau de Tamo (ch. 10).

## Cinquième tour, palais (27/12)

| Refus | Correction | Preuve |
|---|---|---|
| Ngono : visage jamais vu, cône blanc dans le tapis | corps couché plus recalé sur ses pieds (la tête sortait sous le sol), caméra basse côté visage, fils penché | banc `anti`, images 640 à 880 |
| Essomba : visage renversé, torse en plongée | caméra au sol de profil, Akissi derrière | banc `duel`, images 1560 à 1840 |
| Sabre apparu après une coupe | sabre à la ceinture dès l'entrée | banc `anti` |

Planche : `docs/qa/captures/campagne-2026-12-24/relecture-cinquieme-tour.jpg`. Limites : visages couchés de profil, pas menton en bas ; visage du fils hors du plan serré ; pas d'arme à « il lève son arme ».

## Retouches du 27/12 (ch. 12, 8, 10, 7)

Burin posé au sol après la gravure (banc `tombeau`), Kassoum moins brûlé et regards croisés (banc `camp`), cadre serré de Tamo remonté (banc `tamo`), tête de l'apprenti plus tôt (banc `sombe`). Planche : `docs/qa/captures/campagne-2026-12-24/relecture-retouches-27-12.jpg`. Non traités : retour en jeu au camp, bras orange du Doyen (modèle identique à main).

## Marque de fin de scène (27/12)

Refus du ch. 8 : retour en jeu avec feuilles floues sous le joystick et héros sombres. Correction : marque `retours.ch8_05_camp` (caméra vers [105, -8,4]), preuve au banc `camp`, images 300 à 370, planche `docs/qa/captures/campagne-2026-12-24/relecture-retour-camp.jpg`. Limite : l'abri de feuilles n'a pas été déplacé.

## Palais, retouches après acceptation (27/12)

Profils couchés à hauteur de tête pour Ngono et Essomba (bancs `anti` et `duel`). Planche : `docs/qa/captures/campagne-2026-12-24/relecture-palais-profils.jpg`.


## Référence Tamo — contacts, chronologie et reprise

Revue indépendante reprise sur la base `9401c3d1`. Le test sur les vrais corps reproduit cinq assertions en échec : contacts absents sur l’héroïne. Le simple raccord révèle ensuite un écart de 49–55 cm ; les anciennes cibles utilisaient un repère non exporté de la pose jouée. Les contacts pointent désormais `Spine2`, avec centre de paume et normale de surface, sans allonger les os. Le mode horizontal conserve sa normale par défaut.

La prise tient le soin pendant sa réplique. `tamo_relever` retire ensuite les mains, passe par un appui puis redresse les personnages ; les bras du berger restent sobres pendant ses réponses. Le nouveau cadre permet de lire les deux visages. Effet réduit, extinction en fin de geste et suppression lors du remplacement de la pose : le halo ne reste plus aux anciennes coordonnées. Aucun texte, recrutement ou chiffre de récompense modifié.

**98 tests / 5 426 assertions, 14 scripts**, import sans erreur de script. Paumes à moins de 4 cm des cibles, orientation contrôlée, pieds sans traversée et genou bas ; retrait, retour du contrôle, libération à la fin du dialogue, enveloppe et mouvements réduits. Les anciennes reprises ambiguës gardent les limites documentées par le système de repères.

Capture construite native finale : **620 images / 25,833 s à 24 fps**, muette, caméra et panneau du jeu. V1–V4 ont révélé successivement un cadre encombré, une gestuelle de dialogue trop expansive et une lueur persistante ; V5 relue jusqu’au retour au contrôle. [Contact](../qa/captures/campagne-2026-12-24/tamo-reference-contact.jpg), [réponse](../qa/captures/campagne-2026-12-24/tamo-reference-reponse.jpg), [retrait](../qa/captures/campagne-2026-12-24/tamo-reference-retrait.jpg), [mesures](../qa/captures/campagne-2026-12-24/tamo-reference-controle.json). Rétentions de ressources des tests toujours suivies ; aucune validation mémoire globale.

Suite de validation : parcours natif depuis la sauvegarde exacte `film-ch9-0e356e78/chapitre9_region-save.json`, avec une capture du soin dans cette partie, et chapitre 10 2D. Peau et texture de Tamo, blancs encore durs, gestes des doigts perfectibles : pas de note artistique de 18/20 attribuée.

Le chapitre 10 2D passe en **35,23 s**, 97 sauvegardes relues (avertissements de matériaux Dummy et ressources à la fermeture conservés). Premier essai de continuité rejeté : la sortie de `film-ch9-final-999ec308` vient d'un départ QA sans les pouvoirs de Sika, donc le parcours s'arrête avant la Vision de la nuit. La sortie continue `film-ch9-0e356e78`, elle-même issue de la fin du chapitre 8, est reprise octet pour octet ; aucun déblocage injecté. Capture et contrôle de fin en cours.

**Continuité finale vérifiée sur `06c3e3b6`** : code et données gelés puis comparés à l’archive du commit, aucune différence. Entrée exacte de `film-ch9-0e356e78/chapitre9_region-save.json` ; sortie **chapitre10.fini**, Tamo recruté, équipe inactive de Kamé identique, enveloppe valide après `SaveEnvelope.unwrap` et reconstruction de `GameState`. Parcours terminé avec succès en **5 278,55 s de jeu / 270,3 s réelles**. Le soin est capturé dans cette partie : **1 030 images / 42,917 s à 24 fps**, sans piste audio. Yandé est bien présente et cadrée dans cette vraie équipe ; ce n'était pas le cas dans la fixture incomplète rejetée. Le reste du chapitre est parcouru sans capturer son film : aucune revue visuelle intégrale nouvelle revendiquée. Répertoire des journaux : `build/qa-campagne/reference-tamo/continuite-v2/`.


### Référence Essomba — sol, paume et raccord après le Prix fort

La revue indépendante montrait un crâne presque dans le tapis. Mesure sur le vrai corps : centre à 2,35 cm ; la pose couchée le place maintenant à 12 cm, avec avant-bras et poignets hors du sol. Le clip de chute reste tenu à sa fin : le combat ne débouche pas sur un second effondrement. Bras moins écartés, doigts détendus et paupières se ferment sous la main d’Akissi.

La main se pose avec son centre de paume sur les yeux et reste pendant la narration ; une prise de recueillement retire ensuite la main avant le drapeau de mort. Une première version retirait le roi pendant ce retrait : rejetée à la capture. Un autre défaut ne se voyait pas sur des poses fixes : la main décrochait jusqu’à **6,9 cm** pendant le cycle de repos. Appuis d’Akissi rapprochés, test étendu à **trois secondes physiques** et 93 images natives mesurées pendant la réplique : contact maintenu. La caméra basse du geste était cachée par le genou de Kamé ; elle est remplacée par un plan d’approche puis une vue plongeante du contact, raccordée au vrai panneau de dialogue. Les mots, choix, combats, récompenses et état final sont identiques ; seul un retrait silencieux s’ajoute avant la transition.

Prise construite finale V9 : **520 images / 21,667 s à 24 fps**, sans son, minimisée dès sa création. Elle reprend le vrai récit avant le dernier souffle et va jusqu’au voyage suivant, mais ne prouve pas seule le raccord du combat. [Approche](../qa/captures/campagne-2026-12-24/essomba-reference-approche-akissi.jpg), [contact](../qa/captures/campagne-2026-12-24/essomba-reference-contact.jpg), [attente sous le texte](../qa/captures/campagne-2026-12-24/essomba-reference-attente.jpg), [retrait](../qa/captures/campagne-2026-12-24/essomba-reference-retrait.jpg), [manifestes et limites](../qa/captures/campagne-2026-12-24/essomba-reference-controle.json).

Régressions ciblées : restauration du corps et des appuis, paume/orientation/paupières, maintien pendant la lecture, enveloppe/recréation, retrait avant disparition, saut et mouvements réduits. La première commande GUT a chargé la suite globale par erreur ; elle a été arrêtée et remplacée par une configuration explicite. Le premier conducteur 2D employait la route 3D régionale inexistante ; le parcours 2D adapté est `chapitre14_palais`. Ces deux essais ne sont pas des défauts de jeu. Un ancien test imposait une caméra sous 80 cm ; il vérifie désormais la vue plongeante qui évite l’armure. Les rétentions de ressources à la fermeture restent suivies.

Reste artistique : dominante orange et avant-bras encore trop clairs ; réactions des témoins, visage et tissu perfectibles. Le cadrage serré ne résout pas la qualité de toute la salle. **18/20 non validé.** La continuité depuis la vraie sortie QA du siège doit être reprise avec le dernier plan corrigé.

Validation finale sur les sources de V9 : **100 tests / 5 446 assertions dans 14 scripts** réussis, quatre avertissements GUT suivis. Prix fort 3D régional réussi ; autres fins couronnement/exil passées en 3D et 2D avant le dernier ajustement propre au Prix fort. Le parcours 2D Prix fort adapté passe en **6,17 s** ; 3D régional en **16,9 s**. Aucune CI générale nouvelle revendiquée.


Continuité finale **c9ddbad5** vérifiée : copie gelée de `core/game/data/tools` comparée à l’archive du commit, zéro différence. Entrée exacte `film-ch14-33242cbe/chapitre14_region-save.json`, elle-même issue de la fin continue du chapitre 13 ; aucun drapeau injecté. **1 340,067 s jouées / 65,33 s réelles**, fin Prix fort atteinte, Essomba mort, chapitre fini. Enveloppe valide et `GameState` reconstruit. Les équipes inactives sont vides aux deux extrémités : aucune conservation d’une équipe absente revendiquée. Le raccord final est filmé : **794 images / 33,083 s à 24 fps**, sans piste audio ; dernier moment du combat, corps au sol, Kamé agenouillé, contact et retrait d’Akissi, puis [première réplique à l’aube](../qa/captures/campagne-2026-12-24/essomba-reference-aube-parcours.jpg) relus. La célébration standard est déjà désactivée par `sortie_recit` : aucun doublon ajouté. Le reste du palais est parcouru mais pas entièrement filmé dans ce contrôle. Journaux : `build/qa-campagne/reference-essomba/continuite-v2/`. Le premier film continu, antérieur au plan de contact corrigé, reste une preuve intermédiaire écartée pour ce cadrage.


### Palais — lumière de siège après la référence Essomba

Comparaison native aux mêmes moments V9 → V10 → V11 : réduction des quatre feux ambrés surpuissants, couleur moins saturée, spéculaire atténué, remplissage plus neutre. V10 assombrissait trop le mourant ; V11 remonte l’ambiance sans remettre les feux à leur ancienne puissance. La variante `siege` conserve les positions, le nombre de sources, le turquoise, la lune et la géométrie ; le prologue sans variante et le deuil restent inchangés. [Visage](../qa/captures/campagne-2026-12-24/essomba-lumiere-visage.jpg), [Kamé](../qa/captures/campagne-2026-12-24/essomba-lumiere-kame.jpg), [contact](../qa/captures/campagne-2026-12-24/essomba-lumiere-contact.jpg).

Ce réglage conserve l’identité chaude du palais ; il ne corrige pas les textures de peau hétérogènes ni l’absence d’une animation faciale détaillée. Le bras d’Akissi reste plus clair que celui de Kamé ; le corps et le visage d’Essomba ne partagent pas encore une matière parfaitement cohérente. Aucune note de 18/20. Les tests de variante vérifient surtout l’isolation de l’éclairage et la géométrie, pas sa beauté ; celle-ci est jugée sur les captures natives avec le panneau réel.

Validation lumière : **107 tests / 5 492 assertions, 15 scripts**, quatre avertissements GUT suivis. Prologue 3D **8,36 s**, Prix fort 3D **16,53 s**, 2D **6,36 s** réussis. Une première tentative de test de variante avait une indentation mixte et a été écartée, puis corrigée et la sélection complète relancée. Le garde-fou de profil a également refusé une commande chevauchant les tests : aucun fichier de configuration concurrent écrasé. [Contrôle lumière](../qa/captures/campagne-2026-12-24/essomba-lumiere-controle.json).


Contrôle de continuité `7c5924b6` : le palais finit bien le Prix fort, mais **la variante de lumière ne s’appliquait pas dans le vrai parcours**. Les deux entrées vers la salle imposaient `eclairage: ""`. Le banc direct conservait `siege`, d’où un faux sentiment de validation. Ces entrées demandent maintenant `siege` ; test ajouté sur les scènes réellement traversées. La continuité `7c5924b6` confirme la progression, mais n’est pas retenue comme preuve de la nouvelle lumière. Nouveau parcours gelé requis après ce raccord.

Raccord lumineux : **21 tests / 417 assertions dans trois scripts** réussis en headless/Dummy. Rétentions de ressources à la fermeture encore présentes.


Continuité lumineuse finale **a04564ab** : sources extraites directement de l’archive Git, hors chantier du Soin en cours. Même sauvegarde exacte du siège, **1 340,067 s jouées / 70,75 s réelles**, fin Prix fort et enveloppe valide ; le drapeau d’éclairage est bien **`siege` pendant le dernier souffle**, confirmé par le conducteur. **794 images / 33,083 s à 24 fps**, sans audio ; sortie du combat, paroles, contact, retrait et aube relus. [Paroles dans le parcours](../qa/captures/campagne-2026-12-24/essomba-lumiere-paroles-parcours.jpg), [contact dans le parcours](../qa/captures/campagne-2026-12-24/essomba-lumiere-contact-parcours.jpg). Le défaut de porte a donc été reproduit puis corrigé dans la vraie continuité. Le reste du palais est parcouru, sans nouvelle revue visuelle intégrale. Reste : matière de peau et intensité dramatique des témoins, pas de 18/20 validé.


### Première meute — pas de triomphe avant la morsure

`ch3_meute_1` rejoint les sorties écrites : pas de plan/pose de victoire ni de bilan interactif avant le dernier chien. La fin de combat coupe son mix sans lancer de fanfare quand le récit doit reprendre immédiatement ; les autres issues gardent leur annonce. Aucun nouveau son créé et aucune qualité sonore jugée à l’oreille. Test comparatif avec la présentation ordinaire : expérience, progression, sac et état d’équipe identiques. Les vraies défaites restent présentées. **Cinq tests de conclusion** passent dans la sélection de **114 tests / 5 599 assertions (16 scripts)**, headless/Dummy. Preuve visuelle du raccord dans le parcours continu du chapitre 3 encore à confirmer.


### Premier Soin de Sika — contact, appui et reprise

La nouvelle prise `gorge_soin_contact` maintient le soin pendant la narration : Sika contourne Ndèye, s’agenouille puis pose les paumes sur l’avant-bras. L’ancienne clé `gorge_premier_soin` reste la récupération après le soin pour préserver les reprises existantes. Ndèye repose sur le dos, puis se relève avec un appui gauche conservé jusqu’au redressement. La main est libérée avant le pivot vers Sika ; disparition du changement de direction en dix millisecondes. Les poses et positions se raccordent aux deux retours des fougères.

La base de repos figée est facultative et relâchée en sortie. Les humeurs écrites pour l’héroïne, auparavant ignorées, sont appliquées seulement aux prises qui en déclarent. Les regards de Tano suivent sa fuite. Aucun texte, choix, gain, combat ou ordre narratif modifié hors étapes de mise en scène ; comparaison des données effectuée.

Banc natif V11 : **789 images / 32,875 s à 24 fps**, sans audio et minimisé dès la création. Revue de l’ensemble et des contacts, puis fenêtre dense de récupération 12–18 s. [Contact](../qa/captures/campagne-2026-12-24/premier-soin-reference-contact.jpg), [texte réel](../qa/captures/campagne-2026-12-24/premier-soin-reference-texte.jpg), [appui](../qa/captures/campagne-2026-12-24/premier-soin-reference-appui.jpg), [réponse](../qa/captures/campagne-2026-12-24/premier-soin-reference-reponse.jpg), [contrôle](../qa/captures/campagne-2026-12-24/premier-soin-reference-controle.json). Ce banc commence après la vision et s’arrête volontairement au choix ; il ne valide pas toute la scène. V3, corps trop flottant malgré les tests, rejetée ; V10, conducteur empêchant le récit de démarrer, écartée comme défaut de banc.

**114 tests / 5 599 assertions / 16 scripts**, quatre avertissements GUT suivis. Chapitre 3 headless : 3D régional **45,7 s**, 2D **8,67 s**. Import sans erreur de script ; contrôles taille, données, traductions, personnages, droits et couverture structurelle exécutés. Sauvegardes anciennes/nouvelles, saut, mouvements réduits et libération des expressions couverts. Rétentions de ressources encore présentes à la fermeture de certains bancs.

Limites : le texte de fuite arrive encore après la course, les fougères cachent les yeux par instants, matières de peau et doigts restent perfectibles. Le pivot assis reste très stylisé. Aucun 18/20 validé ; parcours continu depuis une vraie sortie du chapitre 2 encore requis. [Demande artistique précise](brief-artistique-scenes-reference.md) préparée sans bloquer les corrections réalisables.


### Premier Soin — fuite et choix lisibles

Après une fuite entièrement jouée, sa didascalie reste dans l’historique sans apparaître une seconde fois après la course. Le texte reste affiché en 2D, en mouvements réduits, si le joueur passe la prise ou si elle est absente. La prise retourne désormais si elle a réellement atteint sa fin ; l’option reste explicite par scène. Les paroles véritables ne sont pas supprimées. Les choix peuvent déclarer leur propre insert ; les choix sans plan gardent leur cadrage habituel.

La cachette était filmée de dos, puis le choix reprenait un plan générique au travers des feuilles. Caméra dédiée face à Sika, visage au-dessus des feuilles, ancien panneau de Ndèye masqué pendant ce choix uniquement. [Cachette](../qa/captures/campagne-2026-12-24/premier-soin-reference-fuite.jpg), [choix réel](../qa/captures/campagne-2026-12-24/premier-soin-reference-choix.jpg). V15 construite : **744 images / 31 s à 24 fps**, sans audio ; revue de la transition, de l’accroupissement et du choix. Textes, décisions et conséquences identiques. **Neuf tests / 35 assertions dans deux scripts** réussis, y compris les replis et le vrai insert. Données, traductions et taille vérifiées. La sélection étendue a dépassé 180 s sur un test de conclusion ; ce test passe isolément (5 tests / 48 assertions), interférence de suite encore en diagnostic. Aucune sélection complète réussie nouvelle revendiquée.

Continuité intermédiaire **4ff161a7** : archive Git gelée, entrée exacte `film-ch2-bbb807ee/chapitre2_region-save.json`, issue du parcours des Monts puis du chapitre 2. Chapitre 3 terminé, **1 822,05 s jouées / 230,11 s réelles**, Soin/Vision débloqués, fragments obtenus, retour vers Ndèye et allégeance finale 13. Enveloppe valide et `GameState` reconstruit ; équipe inactive de Kamé inchangée. Le contrôle d’enveloppe a d’abord échoué sur un typage dans le conducteur, corrigé sans modifier le jeu. Film **6 756 images / 281,5 s**, muet ; aperçu échantillonné de l’ensemble. Cette version confirme encore le défaut de feuillage et de narration ensuite corrigé : elle ne prouve pas le raccord final. Retour « attendre » et continuité finale à vérifier.


### Premier Soin — rejet de la preuve continue et base neutre

Les parcours `6454aa3c` des deux décisions finissent (1 816,05 s / 232,12 s réelles pour revenir ; 1 814,217 s jouées / 220,1 s réelles pour attendre). Mais la revue native refuse le Soin : Ndèye flotte au-dessus de Sika et la traverse. Ni les réussites des bots ni les bancs rapprochés ne valident ce raccord. Les preuves de progression restent utiles ; ces films ne sont pas des preuves d’une scène aboutie.

Une prise avec `repos_fixe` utilisait encore `CharacterModel.play(idle)`, qui peut reprendre le repos de combat et un fondu antérieur avant de figer le lecteur. La base explicitement neutre est désormais jouée sans fondu avant la recherche temporelle et la pause. Régression : chute parcourue puis Soin, avec repos personnalisé hérité. Sur l’archive précédente, tête à **0,411 m**, bassin à **0,316 m**, base `marche` : trois assertions échouent. Avec le correctif, les six assertions passent. Cela démontre le défaut de base héritée ; un nouveau film continu reste indispensable pour confirmer qu’il explique entièrement le défaut natif observé.

La sélection étendue instrumentée passe 123 tests / 5 634 assertions (18 scripts), mais plusieurs sélections non instrumentées se bloquent ensuite dans un test comparatif. Le diagnostic et les instantanés de ce test sont encore en cours ; aucun succès de suite non instrumentée nouveau revendiqué. Aucun 18/20.


Contrôle QA complémentaire : le test comparatif de la meute construisait une équipe de Kamé malgré le drapeau Sika du départ debug. Il synchronise maintenant le héros, ajoute les deux compagnons réellement présents et prélève des instantanés profonds avant la libération des nœuds puis compare leur sérialisation canonique. Les mêmes gains, progression, sac et équipe sont exigés. La sélection complète **non instrumentée** passe désormais : **124 tests / 5 642 assertions dans 19 scripts**, **54,058 s**, quatre avertissements GUT suivis. Les essais instrumentés et bloqués restent des étapes de diagnostic, pas des succès globaux supplémentaires. Le correctif de base neutre est inclus dans cette sélection ; les deux nouveaux films continus restent à relire.


La régression distingue maintenant **chute normale** et **repos personnalisé** : les deux échouent sur les sources antérieures (respectivement tête/bassin 0,484 / 0,389 m et 0,417 / 0,322 m). Les deux passent après correction. Sélection complète actualisée : **125 tests / 5 648 assertions / 19 scripts**, **64,855 s**, quatre avertissements GUT suivis. Chapitre 3 headless sur `cc5fa708` : 3D régional **86,77 s**, 2D **11,14 s**, réussis.

Le nouveau rendu natif confirme la correction au moment du contact : tête à **0,160 m**, bassin à **0,188 m**, animation `repos` sans repos de combat. [Avant refusé](../qa/captures/campagne-2026-12-24/premier-soin-reference-continuite-refusee.jpg), [après partiel](../qa/captures/campagne-2026-12-24/premier-soin-reference-contact-parcours-partiel.jpg). Les deux captures V4/V5 ont ensuite échoué à l’écriture JPEG lorsque le disque s’est rempli ; l’arrêt natif n’est pas attribué au jeu. Les images critiques, vidéos et journaux sont conservés ; environ **9,9 Go** de mes intermédiaires générés ont été retirés. Aucun fichier du joueur effacé. Nouveaux films en encodage continu pour éviter cette croissance temporaire, natifs critiques conservés. [Contrôle et limites](../qa/captures/campagne-2026-12-24/premier-soin-reference-continuite-controle.json). V4/V5 ne comptent pas comme parcours terminés.


### Premier Soin — continuité finale après refus

Deux parcours depuis la **même sauvegarde exacte du chapitre 2**, sur les sources archivées de **cc5fa708** (même code de jeu que de951cb5) : **revenir**, 1 816,05 s jouées / **280,75 s réelles**, **6 612 images / 275,5 s** ; **attendre**, 1 814,217 s jouées / **254,24 s réelles**, **6 568 images / 273,667 s**. Les deux terminent le chapitre 3. Enveloppes valides, `GameState` reconstruits, équipe inactive de Kamé identique ; allégeance finale de Ndèye **13 / 10**, soit le +3 / +0 établi. La seconde branche utilise une surcharge QA du seul choix et des attentes correspondantes, sans modifier règles ou drapeaux du jeu. Tous les fichiers `core/game/data/tools` comparés à l’archive Git : zéro différence.

Revue échantillonnée de l’ensemble V6, fenêtre contact/récupération **123–139 s**, choix natif, retour Attendre **158–168 s**, fin et première réplique dans la Maison des Soins. Corps désormais soutenu, retrait avant redressement, narration maintenue pendant le contact, choix dégagé et raccord suivant vérifiés. [Contact réel](../qa/captures/campagne-2026-12-24/premier-soin-reference-contact-parcours.jpg), [réponse](../qa/captures/campagne-2026-12-24/premier-soin-reference-reponse-parcours.jpg), [choix](../qa/captures/campagne-2026-12-24/premier-soin-reference-choix-parcours.jpg), [retrouvée](../qa/captures/campagne-2026-12-24/premier-soin-reference-retrouvee-parcours.jpg), [suite](../qa/captures/campagne-2026-12-24/premier-soin-reference-suite-parcours.jpg), [manifeste final](../qa/captures/campagne-2026-12-24/premier-soin-reference-continuite-finale.json). Les films ne prouvent pas la fluidité réelle ni la lecture exhaustive de chaque image des combats.

Les deux films sont sans audio, fenêtres minimisées dès création, JPEG natifs critiques conservés et encodage au fil de l’écriture : l’incident de disque ne se reproduit pas. La séquence devient une référence technique de raccord, pas une scène notée 18/20 : pivot assis, doigts, textures et certains inserts qui coupent le visage d’un témoin restent perfectibles. Le brief artistique précise le complément requis ; le chantier suivant traite le poids du corps et la main du fils dans l’antichambre.


### Antichambre — corps, mains et dernier regard (premier lot)

Diagnostic natif avant modification : tête de Ngono à **5,8 cm du tapis**, main du fils environ 45 cm au-dessus de la sienne ; la fermeture des yeux était seulement racontée. Le corps repose désormais sur une épaisseur de 12 cm. Un léger relevé de sa main permet la prise sans allonger le bras d’Essomba ; les deux paumes restent liées pendant l’aveu, puis se retirent avant qu’il se relève. Ebongué bénéficie aussi d’un corps couché au-dessus du tapis. Le dernier repère `clip_fin` était ignoré à l’instant exact de fin : la chute pouvait rester figée à mi-course, puis sauter à la pose suivante. Correctif du drapeau final, sans rembobiner les clips non marqués. Il concerne aussi trois autres chutes explicitement marquées ; revue visuelle de ces séquences à poursuivre.

Le rig d’Essomba n’a **aucun os de pouce**, seulement poignet et index. Le contact ne pouvait donc pas construire son repère complet. Repli calibré sur le repos en T, testé contre un rig complet et sous rotation ; pas d’os ni de géométrie inventés. Le brief précise l’extension artistique requise. Résidu de paume natif du banc : environ **10⁻⁷ m** ; cette précision de repère ne prouve pas une préhension parfaite du maillage.

Les paupières se ferment sous la réplique canonique, sans retarder le texte. Sauvegarde/reprise, mouvements réduits, fin rapide et ancien point d’une autre scène couverts. Regard explicitement dirigé vers son fils ; aveu assumé, puis refus attristé d’Essomba. Après les gestes entièrement vus, seuls les mots prononcés restent affichés ; les parenthèses canoniques restent dans l’historique. La 2D et les scènes passées rapidement gardent leur texte complet. L’ancien mode des visions ne change pas. Textes, choix, ordre des conséquences et statistiques identiques après retrait des seules étapes de mise en scène ; aucune réécriture majeure du récit.

Les repères numériques 3D de `d2a4df55` sont ajoutés uniquement avec leur tableau, pour ne pas rendre ambiguës les anciennes reprises 2D de main `143ef044`. Les repères canoniques conservent leurs identités. Un premier conducteur de compilation de ces tables a échoué sur un typage ; corrigé sans changer la logique du jeu.

Banc construit V7 : **1 673 images / 69,708 s à 24 fps**, minimisé dès création, sans audio. [Avant](../qa/captures/campagne-2026-12-24/ngono-reference-avant.jpg), [après la chute](../qa/captures/campagne-2026-12-24/ngono-reference-apres-chute.jpg), [main tenue](../qa/captures/campagne-2026-12-24/ngono-reference-main.jpg), [dernier regard](../qa/captures/campagne-2026-12-24/ngono-reference-yeux.jpg), [contrôle](../qa/captures/campagne-2026-12-24/ngono-reference-controle.json). V2/V3 rejetées : prise de main absente ou trop éloignée et cadrages cachant les gestes. V6 corrige la vraie fin de chute ; V7 ajoute l’affichage des paroles après gestes déjà vus. **35 tests / 838 assertions dans sept scripts** passent après ce dernier changement. Sélection étendue précédente : **139 tests / 6 184 assertions / 22 scripts**, quatre avertissements suivis. Une nouvelle sélection étendue et un parcours continu sont encore requis après le dernier affichage.

Le retour au contrôle reste ouvert : les deux corps disparaissent avec les acteurs. Ce lot n’est donc pas une validation finale de l’antichambre. Matières, doigts et tissu restent perfectibles ; aucun 18/20.


### Appuis de main : contrôler la peau après le solveur

`tests/helpers/skin_ground_probe.gd` reconstruit les sommets skinnés après `JeuCorps`, puis les compare au terrain. La reconstruction est vérifiée au repos contre le maillage (écart <1 mm). Un repère de paume exact ne prouve plus à lui seul l’absence de pénétration des doigts. `test_gorge_hand_support.gd` vérifie toute la main, pouce inclus, au soin, au relevé, en mouvements réduits et après libération des poses.

Calibration de Ndèye : `tools/qa/calibrate_ndeye_support.py`, source et résultat dans `reference-gorge-main/`. Les quatre doigts étendus définissent le plan d’appui ; le pouce animé est contrôlé séparément et ouvert doucement pendant le contact. Les essais fondés seulement sur la paume ou les jointures ne suffisaient pas. Ne pas copier ces chiffres à un autre GLB : mesurer son propre repère et relire le résultat natif. Macro de diagnostic explicitement distincte de la caméra jouée ; elle ne remplace ni composition, ni contrôle de fluidité humaine.


### Référence Tamo : portée pendant la lecture réelle

Repos du patient et base de locomotion de la soigneuse tenus pendant le soin et son tableau final, puis libérés. Régression finale rouge sur 6b4a7e1d (109/113), verte sur le candidat ; 69 scripts / 440 tests / 11 337 assertions à 60 i/s, 86,59 s. Première suite libre au délai maximal de 300 s : non réussie. Après attente QA bornée sur les images physiques, enchaînement soin puis sorties de combat à cadence libre : 14 tests / 163 assertions, 17,362 s, tous réussis. Revue de la séquence réelle construite, 529 images / 22,04 s, puis mesure des deux peaux sur la même image : minimum paume/vêtement encore 51,5 / 51,4 mm. Cette correction stabilise le geste ; elle ne ferme pas la référence. Preuves, sources, avertissements et limites : `docs/qa/captures/campagne-2026-12-24/reference-tamo-base/REVUE.md`.


### Tamo : le repère IK ne suffit pas à valider un contact

Calibrage des vraies paumes / normales des côtes, direction explicite des doigts, pouce mesuré et relevé moins incliné. Contrôle après skinning : proximité de paume, surface de contact et minima signés, pouce inclus, modes normal / réduit. Deux régressions de prises de main détectées puis corrigées par limitation du nouveau repère aux contacts de surface concernés. Appoint derrière la plaie reproduit puis corrigé, intensité réduite après revue native. Outil reproductible et preuves dans `docs/qa/captures/campagne-2026-12-24/reference-tamo-peau/`.

Source 9a4 : 12 tests / deux rouges / 153 sur 163 assertions ; final : 70 scripts / 443 tests / 11 387 assertions, 194,897 s, tous réussis. Film construit complet et macro contrôlée relus ; cela ne clôt pas les défauts de vêtements, bandeau, attention, expressions et éclairage général. Parcours continu du nouveau commit à vérifier séparément.
