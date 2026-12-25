# Point de reprise — pause demandée à 04 h 00

Kevin a demandé une pause le **25 décembre 2026 à 04 h 00, Europe/Paris**. Ne pas reprendre le chantier sans sa demande explicite. Aucun 18/20 global n’est validé.

## Branche et livraison

- Dépôt : `work/trone-kelenga`, branche **codex/kelenga-arrivee-tribut**.
- Main **143ef044** intégré et conflit du couronnement résolu ; la PR **[#431](https://github.com/YANKAMKEVIN/trone-vacant/pull/431)** reste en brouillon. Aucune fusion vers main.
- Derniers commits de jeu : **01bef3da**, geste et appuis du Cercle ; **c1817f57**, reprise sauvegardée ; **2b122ac6**, portrait adulte du menu. Les preuves et ce dossier suivent dans un commit documentaire.
- Les cinq commits arrivés sur main conservent leurs changements : ralliements de Yao/Koffi/Sékou, Chroniques du palais, escalade et sortie d’eau. Les nouveaux acteurs existent aussi dans la capitale régionale.

## Résultats effectivement obtenus

- Régression finale : **26 scripts / 171 tests / 4 390 assertions**, sans erreur de script ni script ignoré. Journal local : `build/qa-campagne/monts-veine/regression-portrait-final.log`.
- **5 034 textes anglais complets** ; **1 692 fichiers de code à 400 lignes ou moins**. `ScenePerformance` atteint 397 lignes : extraire un auxiliaire avant de l’allonger encore.
- Chapitres 1 et 2 complets sur **01bef3da**, en 3D : **17,59 / 40,74 s** ; en 2D : **10,68 / 12,47 s**. Durées réelles de contrôles headless, sans fenêtre et sans audio.
- Trois fins sur **01bef3da** : 3D **20,72 / 21,25 / 12,62 s** ; 2D **6,18 / 6,09 / 5,78 s**, toutes réussies. Pas de conclusion sur leur difficulté humaine.
- Film complet du chapitre 1 depuis l’exacte sauvegarde du prologue : **8 072 images, 1 009 s à 8 images/s**, source figée **01bef3da**, session et enveloppe valides. Clé conservée, veine réveillée, fin du chapitre et modèle adulte corrects. Contact, pulsation puis reprise du déplacement relus dans ce parcours.
- Séquence rapprochée du Cercle : **331 images / 13,792 s à 24 images/s**, vraie scène depuis une entrée construite ; approche et contact relus, puis redressement échantillonné toutes les 0,25 s. Elle ne remplace pas un essai tactile humain.
- Menus : portrait enfant avant l’ellipse, portrait adulte après ; ligne de clé absente avant acquisition puis attribuée à Alma après réunion ; captures FR et EN relues. États construits uniquement pour ces champs.
- Les films et contrôles précédents du prologue et du palais restent documentés avec leur propre source dans [le dossier de campagne](qa-campagne-3d.md). Leurs validations ne s’étendent pas automatiquement à toute nouvelle tête.

## CI et limites ouvertes

La dernière CI générale entièrement verte connue est **51700671206 sur 82f9fd96** : 485 scripts, 3 019 tests, 248 270 assertions. Elle précède les reliques et le geste du Cercle. La PR lance la CI générale sur sa tête poussée ; consulter ses checks à la reprise, sans assimiler un job en cours à un succès. La suite lancée sur **661ec0ff** était encore en cours au dernier relevé ; une mise à jour de la PR peut la remplacer.

Des avertissements de fermeture restent ouverts : notamment huit instances et deux ressources dans le dernier banc rapproché du Cercle ; la dernière grande CI verte signalait aussi des objets et ressources retenus. Aucun bilan mémoire propre revendiqué.

Aucune écoute artistique, aucun test sur téléphone, aucune validation d’équilibrage humain. Les captures natives ont été tournées avec fenêtre minimisée et pilote audio Dummy ; les MP4 n’ont pas de piste sonore.

## Reprendre par des séquences complètes

1. Vérifier la tête de la PR et ses checks, puis comparer avec les derniers changements de main sans écraser d’autres travaux.
2. Chapitre 2 : reprendre la lettre du père, Ramata, Ngando et les apprentis dans le film ; choisir un geste ou une interaction concrète par moment important, avec préparation, action, réaction et retour au contrôle.
3. Chapitre 1 : le balai dédié, les doigts, la poussière fine et la finesse des volumes du Cercle restent ouverts. Réexaminer la lecture des jauges ennemies en forêt et le visage du marchand pendant l’annonce d’Alma.
4. Revoir les halos nocturnes des autres provinces après correction de leur multiplicateur d’opacité. Le Cercle a sa hauteur de halo propre, les autres gardent leur réglage historique.
5. Continuer les résolutions provinciales, les retrouvailles et les fins : clé réunie dans l’eau encore surtout racontée, gestes de lettre/épaule/couronnement non tous incarnés, fin de l’exil encore à revoir face au texte « assis sur le trône ».
6. Revoir les menus depuis de vraies sauvegardes tardives : objectifs, déblocages, équipe, armes et retour au bon lieu. Le banc de reliques ne prétend pas reconstruire toute cette progression.

L’âge de **Mariam au prologue reste demandé à Kevin** ; ne pas choisir arbitrairement son évolution physique. Les jumeaux ont bien **12 ans puis 19 ans**.

## Fichiers locaux utiles

- `build/qa-campagne/film-monts-01bef3da/chapitre1_region/` : film intégral, session, sauvegarde et métadonnées.
- `build/qa-campagne/monts-veine/` : itérations rejetées, calibration et séquence retenue `sequence-v6` ; seul le dernier état documenté constitue la preuve retenue.
- `build/qa-campagne/rejeux-monts-01bef3da/` et `rejeux-fins-01bef3da/` : rapports fonctionnels.
- `build/qa-campagne/ui-reliques/` : captures de menu construites ; les premiers relevés antérieurs au raccord du portrait sont historiques.
- `docs/qa/captures/campagne-2026-12-24/` : captures et rapports utiles versionnés, dont `monts-veine-controle.json`.
- Copies figées natives dans `/private/tmp/qa-film-snapshot-01bef3da` et `/private/tmp/qa-film-snapshot-661ec0ff` ; assets partagés, code/données copiés. Ne pas les modifier et continuer à les citer comme leur ancienne source.

Onze métadonnées d’import de musiques `.ogg.import` générées par Godot restent non versionnées ; les fichiers audio d’origine n’ont pas été modifiés. Ne pas faire de restauration globale ni supprimer des ressources appartenant à Kevin. Les fichiers `override.cfg` de QA sont exclusifs et retirés par leurs conducteurs à la fin ; vérifier qu’aucun profil n’est encore possédé avant un nouveau moteur.
