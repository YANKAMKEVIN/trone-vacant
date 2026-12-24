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
