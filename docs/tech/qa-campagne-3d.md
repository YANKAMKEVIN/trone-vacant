# QA de toute la campagne 3D — progression vers 18/20 hors son

## Périmètre et preuves

Demande du 24 décembre : étendre la QA au jeu entier, dresser les améliorations, puis les réaliser chapitre par chapitre. Même branche `codex/kelenga-arrivee-tribut`, sans fusion. La base main intégrée est `535814e8` ; le premier banc de campagne est `f3db1401`.

Périmètre : prologue, chapitres 1 à 14, séquence du palais et variantes de décisions/fins. L’audio est exclu de l’appréciation. Aucun test local ne doit ouvrir une fenêtre ou produire du son. Les films natifs passent exclusivement par Xvfb distant ; ils restent muets.

Les [preuves prologue–Monts](qa-3d-prologue-monts-18.md) constituent la première passe, pas une validation des autres chapitres. Le rapport du 16 décembre `docs/qa/qa-3d.md` est historique : ses constats sur les anciennes cartes ne sont pas automatiquement des défauts des régions actuelles.

Trois preuves distinctes sont nécessaires :

1. Contrôles de chaque chapitre depuis son départ direct, avec sauvegarde/relecture et choix : `python3 tools/qa/campaign_audit.py --branches`. Seize parcours principaux, huit variantes ; exécution séquentielle dans un profil QA isolé, journaux séparés, un échec ne masque pas les suivants. Cela ne prouve pas les raccords entre chapitres.
2. Parcours continus dans la même sauvegarde, sans drapeau injecté entre les phases, à partir de `tools/qa/session_complete.gd -- --controle --bot=prologue --depart=prologue --suite=...`. Cela contrôle la continuité ; ce n’est pas une revue artistique.
3. Films natifs relus : entrées, conversations, exploration, combats, retours au contrôle, transitions et fins. Les prises ciblées corrigées complètent les films de référence avec leur commit source. Un rendu en cours n’est pas un film validé.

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
