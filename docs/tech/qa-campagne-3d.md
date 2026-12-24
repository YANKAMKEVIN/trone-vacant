# QA de toute la campagne 3D — progression vers 18/20 hors son

## Périmètre et preuves

Demande du 24 décembre : étendre la QA au jeu entier, dresser les améliorations, puis les réaliser chapitre par chapitre. Même branche `codex/kelenga-arrivee-tribut`, sans fusion. La base main intégrée est `535814e8` ; le premier banc de campagne est `f3db1401`.

Périmètre : prologue, chapitres 1 à 14, séquence du palais et variantes de décisions/fins. L’audio est exclu de l’appréciation. Aucun test local ne doit ouvrir une fenêtre ou produire du son. Les films natifs passent exclusivement par Xvfb distant ; ils restent muets.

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
