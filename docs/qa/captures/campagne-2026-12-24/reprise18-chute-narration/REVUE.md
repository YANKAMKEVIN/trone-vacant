# Chute montrée, appel de Tano conservé

Correctif **1cb6938d** : la chute entièrement jouée en 3D enchaîne directement sur « Ndèye ! Ndèye, réponds ! ». La description canonique reste intégrale dans l’historique, en 2D, en mouvements réduits et lorsque l’animation est passée. Une ancienne sauvegarde arrêtée sur cette description conserve son texte et restaure le tableau sans rejouer la morsure. Aucun texte, index d’étape, gain, choix ou durée de prise n’a changé.

## Preuves

- Avant : 7/8 tests verts ; le nouveau contrôle du raccord est rouge, la description de Sika arrive au lieu de l’appel de Tano. `avant.log`.
- Après : **9 tests / 28 assertions**, 5,286 s, dont ancienne reprise ajoutée ; sélection étendue **13 scripts / 61 tests / 1 501 assertions**, 72,793 s, verte. Assertions recoupées, pas un total à additionner. Journaux GUT finaux propres.
- Capture native construite : 1170 × 540, 260 images à 24 images/s imposées, sources figées sur a3db03d5 + candidat, **13 799 fichiers sans dérive** ; fichier de production identique à 1cb6938d. Images 198, 210, 250 relues avec vrai panneau : Tano appelle à l’image 202, l’action n’est plus racontée après coup. Arrêt volontaire après cette réplique, pas une fin de chapitre. Fermeture 4 objets / 1 ressource, non attribuée et non déclarée corrigée ; aucune erreur de script pendant la scène.
- C3 2D complet : **11,16 s**, vert, source 1cb6938d, contrôle headless / Dummy. Six objets signalés à la fermeture ; aucune correction revendiquée.
- C3 3D en **parcours continu headless** sur **1cb6938d**, vraie fin QA de C2 : code moteur 0, **122,537 s**, **13 799 fichiers figés sans dérive**, 78 repères, progression verte sans saut. Vérification fonctionnelle explicite : appel de Tano présent, didascalie non redite, fin C3 identique à 1185 hors temps joué **−21,536667 s**. Les fréquences d’exécution diffèrent aussi : ne pas attribuer tout cet écart à la seule suppression du texte. Clé / équipe / niveau 7 reconstruits par SaveEnvelope et GameState.

## Limites du conducteur et de la preuve

Le moteur du contrôle headless était lancé à 60 images/s ; le champ nominal du conducteur conserve 24 pour le film, absent ici. Les champs `seconde_film` ne servent donc à aucune analyse de mouvement. Ce parcours ne valide aucun rendu. Le premier post-traitement appelait par erreur le vérificateur de film, qui attend `film.log` et refuse explicitement le headless : échec du post-traitement, distinct du code moteur 0 et des sauvegardes valides. Une validation fonctionnelle indépendante remplace cette mauvaise étape, sans modifier `session.json` ; détail dans `headless-validation-fonctionnelle.json`.

La continuité **native** du lot précédent sur 1185cb7b est validée séparément, C3 → C4, deux sauvegardes identiques à 34be. Elle ne contient pas ce dernier changement narratif. Aucun 18/20 attribué. Profils QA isolés, tests sans fenêtre ni son, natif minimisé dès création, volume système et sauvegarde personnelle préservés.
