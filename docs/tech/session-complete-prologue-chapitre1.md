# Session complète QA et direction artistique — prologue / chapitre 1

Commande de Kevin : examiner l’expérience en mouvement, y compris UI/UX, récit, cohérence, émotion et intrigue. Branche `codex/kelenga-arrivee-tribut`, sans fusion. Les notes précédentes sur captures (13 et 14/20) ne sont pas un verdict sur cette nouvelle session.

## Protocole et statut

Films natifs continus lancés dans [51568352273](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51568352273), source `0ad60204`. **En attente de rendu et de revue vidéo.** Aucun constat nouveau en mouvement n’est encore inventé.

- Deux parcours complets distincts : début du prologue avec l’introduction, et chapitre 1 jusqu’au retour avec le vrai modèle adulte. Le second départ utilise sa sauvegarde de départ de test ; ce n’est pas une seule sauvegarde humaine continue sur les deux chapitres.
- Rendu mobile Godot sous Xvfb distant, 960 × 442, 24 images/s imposées. Vitesse du monde et des combats ×1. Le temps réel de rendu ne mesure pas les performances sur téléphone.
- Lecture temporisée par page, choix après un délai de lecture ; cinématiques jouées jusqu’au bout. Aucun arrêt du monde pour prendre une photo, aucune coupe de montage. Introduction incluse dans le prologue ; écran titre et procédure « Nouvelle partie » non inclus.
- Conducteur automatisé utilisant les vrais déplacements et les vrais déclencheurs. Combats résolus par l’IA du banc, difficulté normale : la lecture manuelle des menus, les tutoriels de combat, les réflexes et la difficulté ressentie restent un périmètre distinct. Un succès du bot ne valide pas cette UX.
- Audio Dummy et encodage MP4 `-an` ; aucun son écouté, aucune note de bande sonore. Aucun essai humain ni tactile sur téléphone revendiqué.
- Rapport `session.json` avec répliques, scènes, lieux et images correspondantes ; `seconde_film` calculée à partir des images encodées. Conserver `source.txt`, `film.log` et le MP4 ensemble.

Les répétitions headless préparatoires passent : prologue avec intro et lecture par page, **520,12 s de parcours après l’intro, 59 repères** ; chapitre 1 **975,02 s, 68 repères**, modèle adulte et drapeaux attendus. Ces nombres ne prouvent aucun rendu artistique.

## Écart détecté avant tournage

La première répétition à lecture normale atteignait la fin du chapitre 1 sans `combat.loups`. Les ennemis sont évitables : le trajet passait en bordure du cône de détection et son balayage dépend du temps écoulé. La variante de trajet de nuit passe maintenant physiquement par le poste des loups (`[-6.1, -1.7]`). Aucun combat injecté et aucun critère de réussite supprimé. La répétition suivante réussit avec le combat attendu. Ce n’est pas déclaré bug du jeu : les rencontres visibles sont évitables selon la vision du projet.

## Grille de revue à remplir sur les films

| Axe | Questions à vérifier en mouvement |
|---|---|
| Progression et stabilité | Déclencheurs, sauvegardes, ordre des scènes, voyages, perte de contrôle, blocages, retour adulte |
| UI / UX | Objectif compréhensible, bouton contextuel, surcharge, durée des aides, lecture des pages, choix et confirmation, retour au contrôle |
| Caméra | Mise au point, occlusions, visage parlant, axe de regard, coupes, raccords exploration / dialogue / combat, traversées du décor |
| Animation | Appuis, départs et arrêts, mains, accessoires, gestes répétés, écoute, contacts, transitions vers la garde |
| DA | Cohérence des modèles et matières, lumière, silhouettes, profondeur, répétition du décor, effets qui brûlent les contrastes |
| Récit et émotion | Informations comprises, réaction après les pertes, présence d’Alma, ambiguïté d’Essomba, protection de Tidiane, temps laissé aux silences |
| Rythme | Temps sans action, retours dans les mêmes lieux, accumulation de leçons, combats redondants, respiration avant le saut de sept ans |

Chaque défaut devra avoir un identifiant, une gravité, une source et un horodatage, le résultat observé, son effet pour le joueur et une correction vérifiable. Gravité : bloquant, majeur, modéré, mineur. Séparer anomalie fonctionnelle, écart artistique et hypothèse à éprouver par un joueur.

## Questions éditoriales issues de la lecture des données — pas encore verdict vidéo

1. Le passage de la fête au coup d’État laisse-t-il assez de présence à la famille pour que la perte ait du poids ? Le récit commence vite et le cache-cache construit un lien ; ce bénéfice doit survivre au rythme réel.
2. Le dernier échange Ndoumbé–Essomba rend-il l’ambivalence perceptible, ou seulement compréhensible à la lecture ? Vérifier surtout les pauses, regards et contrechamps.
3. Les objets et gestes annoncés par les parenthèses sont-ils réellement visibles ? En particulier bol, couverture, lance, effondrements et inscription. Ne pas confondre texte descriptif et action jouée.
4. Le choix de prendre une main est-il vécu comme un geste intime ou présenté comme une décision stratégique dont le jeu ne donne pas les conséquences ? Ne pas changer sa fonction avant de juger sa présentation.
5. Sékou passe-t-il trop brutalement de refuge protecteur à l’épreuve solitaire, juste après la rumeur de mort d’Alma ? Le motif du feu prépare la torche, mais il faut juger la transition émotionnelle.
6. Le passage de sept ans crée-t-il une évolution sensible, au-delà du changement de corps et du carton ? Les enfants ont **12 ans au prologue** ; Kamé en a donc **19 après l’ellipse**.
7. L’aveu / mensonge, la blessure éventuelle de Tidiane et la miséricorde ont-ils une réponse visible ? La route principale ne couvre qu’une branche ; les variantes devront être distinguées des scènes effectivement filmées.

## Contrôles UI et branches du récit

Six suites complémentaires passent : **45 tests / 1208 assertions**, zéro échec (`/private/tmp/qa-session-ui.log`). Menus d’attaque, combat aéré 3D, menus généraux, pause, logique narrative et combats du chapitre 1. Le nombre d’assertions reflète notamment des contrôles géométriques répétitifs, pas un nombre équivalent d’essais utilisateur.

Quatre nouveaux tests rejouent les vraies scènes et leurs sauts : **4 tests / 40 assertions**, réussis (`/private/tmp/qa-session-branches.log`). Ils distinguent les deux mains, les drapeaux et gains de l’aveu / mensonge, la réplique de rappel du mensonge au chapitre 2, les trois possibilités de blessure de Tidiane et les deux réponses de Sékou après le léopard. Cela ne constitue pas un film de toutes ces branches.

**Écart éditorial vérifié dans les données** : `prologue.main` est posé et conservé, mais aucune scène ultérieure ne le lit actuellement, alors que le commentaire de `prologue_07` annonce une réplique plus tard. Ce n’est ni une sauvegarde perdue ni un blocage. C’est une promesse de rappel émotionnel non livrée. Prévoir un retour bref et distinct aux retrouvailles ou à l’approche du palais, sans transformer rétrospectivement ce geste intime en piège stratégique. Ne pas annoncer une conséquence dans les fins avant de l’avoir réellement écrite et intégrée.

**Complément UI natif** : [51568969977](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51568969977), aperçu des vrais menus FR/EN dans la cour. État construit, Kamé adulte ; ne pas le présenter comme une session du prologue ni comme une évaluation tactile. Revue de ses images encore attendue.

## Résultats de la revue vidéo

En attente. Ne pas présenter ce document préparatoire comme un audit visuel terminé, et ne pas augmenter une note à partir du nombre de tests.
