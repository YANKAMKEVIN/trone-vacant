# Session complète QA et direction artistique — prologue / chapitre 1

> Historique de la première passe. La reprise sur main et l’extension au chapitre 2 sont suivies dans [QA 3D du prologue et des Monts](qa-3d-prologue-monts-18.md). Les statuts de tournage ci-dessous décrivent cette première passe.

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

## Enchaînement fonctionnel sans remise à zéro

Le mode `--controle --enchainer` joue d’abord le prologue, puis charge le parcours du chapitre 1 sur **la même partie vivante** : aucune nouvelle `GameState`, aucun `Saves.reset` entre les deux. Il conserve les drapeaux et l’équipe, et attend le vrai retour adulte.

Contrôle réussi : **1477,60 s simulées après l’introduction, 123 repères**, deux bilans de progression réussis, aucun problème signalé. Au passage : `prologue.main=alma` et `objet.demi_cle_aube=true` ; à la fin, les drapeaux du prologue sont toujours présents et le modèle chargé est `res://assets/personnages/kame_adulte/kame_adulte.glb`. Journal `/private/tmp/qa-session-chain.log`, rapport `/private/tmp/qa-session-chain/session.json`. Six objets restent retenus à la fermeture ; aucune prétention de contrôle mémoire sans réserve.

C’est une preuve fonctionnelle headless, pas un film et pas un essai humain. Les deux films distincts restent nécessaires à la revue visuelle.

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

**Complément UI natif** : [51568969977](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51568969977), aperçu des vrais menus FR/EN dans la cour. État construit, Kamé adulte ; ne pas le présenter comme une session du prologue ni comme une évaluation tactile. Six images de menus relues (deux vues principales, Techniques et Objets FR/EN). Les deux images de raccord du décor ne sont pas incluses dans cette revue UI.

**Question de continuité matérielle vérifiée dans la configuration** : `rencontres.json / prologue_jardins / equipe` équipe déjà Kamé d’une `lance`. Or `ch1_03_lance` présente le don de la lance du père et pose `deblocage.lance`. Ce n’est pas encore déclaré anomalie visuelle : vérifier la présence réelle de l’arme dans le film et la différence éventuelle entre arme d’urgence et héritage. Si l’intention est une arme empruntée, sa provenance et sa différence doivent être lisibles ; si le premier maniement est réservé au chapitre 1, revoir la participation de Kamé au combat du prologue. Aucun remplacement improvisé de combattant ou d’arme n’est appliqué pendant le tournage de référence.

**Fenêtres de rythme à examiner** : la répétition donne environ 80,6 secondes d’introduction avant la première réplique du cache-cache ; les trois répliques retardent encore le premier déplacement. La durée du seul film d’intro respecte le plafond numérique de 90 s, mais le délai réel avant la première action reste à mesurer sur le film complet (la vision dit aussi « jouer dès la première minute »). La séquence `prologue_08` commence vers 356,8 s et sa dernière réplique vers 514,9 s dans la répétition : environ 158 s, combat inclus. Ce sont des repères de répétition pour une question de rythme, pas une mesure de performance ni encore un jugement visuel.

## Défauts UI constatés et corrections

Source : les six captures natives ci-dessus, état construit. Les constats de placement et de contenu concernent les composants réels ; ils ne sont pas présentés comme une vidéo du prologue.

| Identifiant | Gravité | Observé | Correction / état |
|---|---|---|---|
| UI-01 | Modéré | Retour placé près des fiches de gauche alors que les choix sont à droite ; annuler impose de chercher ailleurs à l’écran | `8d63d21d` le garde à droite sur une ligne sous la liste. Contrôles 1920 et 2340 × 1080 avec quatre alliés : ni recouvrement des fiches ni de la liste. Comparaison native 51571883180, source 325e3a2e : validée sur les quatre sous-menus FR/EN. |
| UI-02 | Majeur pour l’apprentissage | Baume, Sel de réveil et Tonique affichent seulement « Action rapide » : le joueur ne connaît pas leur effet avant de choisir | `f297e676` affiche les effets numériques réels, traduits, en réutilisant les descriptions du sac et les valeurs du catalogue de la bataille. Pas de changement d’équilibrage. Comparaison native 51571883180, source 325e3a2e : validée sur les quatre sous-menus FR/EN. |
| UI-03 | Modéré | Sel de réveil actif alors qu’aucun allié n’est tombé : sélection vide | `325e3a2e` désactive les objets sans cible disponible avec une raison ; le Sel redevient actif lorsqu’un allié tombe. Aucun objet consommé par la consultation du menu. Grisé et explication confirmés dans la comparaison native 51571883180. |
| DA-01 | Modéré | Portrait de garde coiffé d’un casque or/turquoise, modèle 3D de garde tête découverte ; le visage et l’équipement ne se répondent pas | Vérifié dans les captures et les assets `garde_essomba.webp` / modèle `garde_essomba`. Le portrait `soldat_lance.webp` est lui aussi casqué : ne pas le substituer arbitrairement. Harmonisation artistique à faire. |

Contrôle après les trois corrections UI : **24 tests / 427 assertions**, réussis, avec avertissements de dix objets et deux ressources retenus à la fermeture. Pas de bilan mémoire sans réserve. Les quatre scripts contrôlés recoupent les suites précédentes : ne pas additionner ces résultats comme un total unique.

Preuves avant/après et journaux conservés localement dans `build/revue-session-complete/` (ignoré par Git). Ces images complémentaires ne remplacent pas les deux films de session encore en cours de rendu.

## Sorties de combat : deux anomalies reproduites puis corrigées

- **QA-01 — bloquant pour un joueur qui ne rate aucune défense** : le premier duel de Tidiane rend l’adversaire inabattable et attend la chute de Kamé. Avec chaque coup esquivé ou paré parfaitement, aucune issue ne peut arriver. Reproduction bornée échouée avant correction (`qa-session-training-before.log`). La leçon s’arrête désormais au tour global 18 si nécessaire, sur intervention explicite de Sékou. Elle conserve l’issue d’entraînement non gagnée attendue par le récit, mais ne fabrique ni perte de PV ni KO : « EXERCICE TERMINÉ », bilan neutre, aucun plan de chute. Le marqueur est propre à ce moment de cette rencontre ; il ne s’applique pas aux autres défaites scénarisées, notamment la fin Exil.
- **QA-02 — majeur dans la variante où Alma intervient au début du tour** : le sauvetage pouvait mettre les ennemis à terre sans clore immédiatement le combat ; une commande supplémentaire restait attendue. La fin est maintenant traitée avant toute nouvelle décision. La pause de réplique et l’effet prévus se jouent encore avant le bilan. Les épreuves « tenir jusqu’à l’aube » conservent leur tour complet : le nouveau contrôle immédiat ne s’applique qu’à une défaite scriptée ou à l’absence d’ennemi encore debout.

Après correction : **49 tests / 504 assertions**, réussis, sur les scripts, défenses, momentum, chapitre 1, fin du chapitre 14 et présentation des issues (`qa-session-training-regression.log`). Le test de présentation refuse « À TERRE » / « DÉFAITE » et le plan de chute pour l’exercice interrompu ; les autres défaites gardent leur présentation.

L’enchaînement réel des deux chapitres est rejoué après correction : **1476,85 s simulées**, réussi, aucun problème signalé, retour avec le modèle adulte. Ces variantes rares sont des contrôles fonctionnels ; les films de référence `0ad60204` restent antérieurs aux corrections.

**Point DA à vérifier dans le film** : le chemin dédié à l’éclair involontaire d’Alma appelle `StrayBolt2D.play`, qui ne dessine cet effet que sur `BattleStage2D`. Le chemin 3D conserve le bandeau, la réplique et un éclat sur l’ennemi, mais ne possède pas encore de décharge dédiée partant des mains d’Alma. Vérifier la lisibilité réelle de cette première manifestation du pouvoir ; ne pas confondre l’effet 2D et une réalisation 3D achevée.

## Résultats de la revue vidéo

En attente. Ne pas présenter ce document préparatoire comme un audit visuel terminé, et ne pas augmenter une note à partir du nombre de tests.
