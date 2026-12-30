# Raccord entre deux prises consécutives du héros

Base : `93ea335f`. Découverte pendant le prototype (non finalisé) Aya / clé au Bassin. Le premier geste se terminait, le second était demandé depuis son signal `finished` : `ScenePerformance.play` tentait de libérer immédiatement le nœud émetteur. Godot refusait (`Object is locked`) et la seconde prise ne démarrait pas. Défaut du jeu, distinct du précédent conducteur de mesure qui chargeait ses autoloads trop tôt.

Correction : libération différée du tableau vide après restitution immédiate de la pose du héros. Le passage au geste suivant reste immédiat ; un seul contrôle du héros, aucun effet narratif ajouté.

Régression indépendante : un premier geste du héros construit dans le vrai lieu enchaîne depuis son signal sur `sika_jarre_rendre`, geste existant. Avant, sur `8123b471` (fichier moteur strictement identique à `93ea335f`) : 1 test rouge, 3/6 assertions et erreur de libération. Après : validation du lot seul, 2 scripts, 4 tests, 31 assertions, tous verts en **2,754 s**, headless / Dummy / profil QA effectivement créé. Aucun avertissement de ressources dans cette reprise. La régression rouge sur le moteur antérieur a également été relancée avec création effective du profil.

Le premier lancement avait affiché des tests verts mais le sandbox empêchait de créer le répertoire du profil QA ; son journal est conservé comme `tests-premier-profil-refuse.log`. Il ne constitue pas la preuve finale. Les quatre instances / une ressource signalées à cette fermeture ne sont pas reproduites par le lancement autorisé ; aucune attribution causale ni correction de fuite revendiquée. Le contrôle élargi précédent de six tests / soixante assertions reste un historique, remplacé par les validations suivantes du lot Aya.


Capture native minimisée / Dummy : prototype v1 rejeté (second geste absent, erreur moteur), v2 : second geste visible sur 92 images supplémentaires à 24 Hz, journal sans erreur. Conducteurs et sources de scène en chantier, donc aucune preuve de scène aboutie. Films locaux : `/private/tmp/codex-aya-contact-v1/approche/` et `/private/tmp/codex-aya-contact-v2/approche/`. Ne pas confondre ce correctif moteur avec une validation du contact ou de l’accessoire : la clé reste à mettre en scène et le cadrage de dialogue masque encore le geste.
