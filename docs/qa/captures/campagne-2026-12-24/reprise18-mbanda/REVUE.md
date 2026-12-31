# Mbanda — soin et linge intégrés

Source finale de ce lot : `e0e0df08b3fabe16feb74f9121116bf0ca97031f`, après `60c24efe` (scène), `70925804` (témoins), `375cf502` puis `e0e0df08` (deux retours de caméra) et `898cf2e4` (marque sur les deux corps). Même branche / PR #431, aucune fusion. [Contrat du soin](../../../../tech/soin-mbanda.md).

## Résultat visible et critique

Le patient repose sur une natte, le bras sorti du torse et soutenu. Sika contourne le corps, s'agenouille, rejoint la peau avec les deux paumes, soigne avec une petite lueur, retire ses mains puis se relève. Bintou apporte ensuite un linge original ; Sika le rejoint avant que Bintou le lâche. Le même objet reste avec Sika. La didascalie vue est conservée dans l'historique mais ne raconte plus après coup le geste devant le joueur. Les descriptions restent accessibles si le geste est passé, en mouvements réduits, en 2D et dans le dispensaire historique. Le patient reste couché après le vrai achèvement et au rechargement.

![Soin, 1170 × 540](soin-1170.jpg)

![Linge au contact](linge-1170.jpg)

[Film muet complet, 94,125 s / 24 images enregistrées par seconde](soin-complet-e0e.mp4). **Parcours construit** : dialogue canonique complet, puis le conducteur intercepte la demande de voyage et engage immédiatement la vraie rencontre `terrasse_1`. Le déplacement régional n'est pas joué dans ce banc. Le combat est automatique ; ce n'est pas une évaluation humaine du menu ou de la difficulté. Le C6 réellement continu est documenté séparément.

Revue effectuée à 0 / 10 / 20 / 30 / 40 / 50 / 60 / 70 / 80 / 90 s, chaque seconde de 0 à 11 s, puis toutes les 0,25 s de 17,5 à 20,25 s. Les images natives étroites du soin et de l'alerte ont été examinées directement. Contact, retrait, relevé, transfert unique, regard libéré de Ndèye et cadrage du combat sont lisibles sur ces observations. Cette grille ne prouve pas l'absence de défaut sur toutes les images. La simulation imposée et la cadence enregistrée ne mesurent pas la fluidité humaine ou mobile.

**Limites visibles :** la préhension du linge reste schématique, les doigts et les réactions du visage sont peu fins ; tête et corps du patient restent une réutilisation. La marque sombre est discrète et les mains la masquent pendant une partie du geste. L'ouverture privilégie le patient et coupe les témoins ; le village reste trop clair et ses passants peuvent distraire. Le poteau lumineux reste encombrant dans le combat construit. Sadio n'a pas encore son corps enfant propre. Aucun 18/20 déclaré.

## Contrôles exécutés

- [Suite élargie](tests-42.log) : **42 tests / 474 assertions**, 7 scripts, 55,478 s ; aucun échec ni fuite à la fermeture. L'avertissement d'insert inconnu est volontaire dans son test. Vrai achèvement, patient couché, sauvegarde / reprise, passage rapide, mouvements réduits, 2D, peau moyen / haut, contacts et relais de caméra inclus. Une précédente suite d'intégration de six scripts passait 27 tests / 2 519 assertions avant ces retouches ; elle garde sa source historique, ce n'est pas le total du dernier run.
- Deux captures natives de **2 259 images chacune**, 1170 × 540 et 960 × 540 ; profils isolés, fenêtre minimisée dès création, audio Dummy, sans changement du volume système. **12 348 sources non documentaires** figées, empreintes vérifiées avant et après, aucune dérive. Code zéro et journaux sans erreur ni avertissement : [1170](capture-1170.log), [960](capture-960.log). Durées réelles 40,125 et 36,858 s.
- [Résultat 1170](scene-1170.json) / [960](scene-960.json) : vraie fin du dialogue et du combat, contrôle rendu, flag de soin terminé ; tête publiée du patient à 0,178878 m du support de corps. Quatre vérifications de la caméra du combat aux images 1405 / 1417 / 1447 / 1507, toutes conformes. Le premier film sur `898cf2e4` échouait ici et n'est pas admis comme vert ; [deux causes et régression](../reprise18-relais-camera/REVUE.md).
- Données : 2 131 fichiers valides. Taille : 1 942 fichiers de code ≤400 lignes. Droits : 2 935 assets / 402 motifs. Traductions : 5 037 textes complets en anglais.

## Reproduction

[Sources et SHA-256](sources.json), [conducteur](capture_impl.gd.txt), [entrée](capture.gd.txt), [recorder](recorder.gd.txt), [lanceur isolé](capture.py.txt), [exécution 1170](execution-1170.json) / [960](execution-960.json). Les chemins temporaires et sources restent explicités. Ne pas lancer ces entrées contre le profil personnel. Les données métier, choix, récompenses et règles du soin ne changent pas. Le WIP coiffure et les onze imports audio externes sont préservés.
