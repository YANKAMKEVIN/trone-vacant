# Essomba — fermeture des yeux et retrait d’Akissi

## Défauts corrigés et contrôles

L’ancienne main ne permettait pas un contact indépendant de deux doigts. Régression avant dérivé : **1/5 tests, 137/157 assertions**, 19,029 s. Après dérivé, le mode joué conservait encore 31 / 40 mm de distance ; passage rapide, mouvements réduits et reprise étaient meilleurs. Cause réelle : phase variable du repos, corrigée avec `repos_fixe.akissi=0` sur les deux prises. Contrôle exhaustif : **5 tests / 157 assertions**, 64,116 s, vert ; pulpes à **4,08 / 3,35 mm**, talon de paume à **17,29 mm**, pénétration locale minimale **−2,913 mm** pour les quatre modes.

La recherche de plus proche triangle a été accélérée dans les outils QA seulement. Trois tests / 363 assertions la comparent à la recherche exhaustive sur 180 requêtes courbes / dégénérées, égalités et entrée vide. Ensemble geste + arbre : **8 tests / 520 assertions**, 7,532 s, mêmes mesures physiques. Les pulpes et os n’ont pas changé lors de la fermeture des deux petits trous du poignet.

La revue de mouvement a révélé des défauts que le tableau tenu ne montrait pas : chaussures à −32 mm pendant l’approche et main jusqu’à −26 mm dans le visage au retrait. La main est maintenant dégagée avant le relâchement des doigts ; une enveloppe verticale opt-in mesure 16 vrais points de chaussure. Contrôle final sur **81 instants / 877 assertions**, 22,744 s, vert, avec sonde indépendante du mesh complet. L’état hérité des yeux reste à 0,2 jusqu’au contact puis se ferme progressivement ; le premier test qui attendait zéro avait une mauvaise attente, ce n’était pas un défaut du jeu.

Le modèle livré et les outils sont documentés dans `art/animation/akissi_mains/LIVRAISON.md`. `integrite.json` vérifie le corps préservé, l’atlas et le raccord fermé ; aucune texture nouvelle. Les archives `avant.log`, `cible-exhaustive.log`, `cible-arbre.log`, `mouvement-81.log` identifient les contrôles réellement passés.

## Revue native

Film cible : **472 images / 19,667 s / 960 × 540**, pilote Dummy, fenêtre minimisée dès sa création, profil QA isolé. Vidéo muette : `/private/tmp/essomba-reference-final.mp4`. Revue à 0,5 s sur la totalité, plus images natives aux contacts et au retrait. Départ / témoins 0–5,4 s ; répliques réelles 5,4–12,8 s ; approche / agenouillement 12,8–14,8 s ; doigts / fermeture 14,8–16,4 s ; retrait / recueillement 16,4–19,667 s. Le geste se déroule sans texte : sa compréhension n’est pas portée par une phrase affichée.

Le plan latéral permet de distinguer les doigts et le visage, le retrait quitte le visage avant de revenir aux genoux ; le plan commun conserve Kamé, Akissi et le corps. Sept textures GPU sont signalées à la fermeture de cette capture, comme dans la référence précédente ; ce défaut de nettoyage n’est pas déclaré corrigé. Les silhouettes restent stylisées, le coude paraît encore anguleux et le grain de peau reste limité. Aucune conclusion de fluidité humaine tirée d’un enregistrement construit à cadence fixe. La capture cible seule ne remplace pas le parcours continu figé par commit, consigné séparément après son exécution.

## Première suite élargie

**86 scripts / 499 tests**, 498 verts, **13 945/13 949 assertions**, 315,540 s. Les quatre assertions rouges appartiennent au même ancien test : il attendait le contact dès 1,7 s et la paume centrée sur les yeux. Le geste utilise maintenant une approche dégagée puis les pulpes à partir de 2,05 s. Le test a été adapté à 2,4 / 3,6 s et au centre des deux pulpes (15 mm au lieu des anciens 35 mm pour le repère). Les contrôles physiques de chaque doigt et de pénétration restent plus précis dans les deux autres scripts. Ce passage initial n’est pas présenté comme entièrement vert ; la reprise complète après adaptation est consignée ensuite. Quatre avertissements / quatre dépréciations GUT, 15 ObjectDB signalés à la fermeture de cette première suite.

## Continuité du palais sur 415ff467

Depuis la sauvegarde QA exacte de sortie du siège, **13 448 fichiers / assets figés**, aucune dérive du contenu suivi après parcours. Bot réussi, aucun problème, **1 295,67 s bot / 102,49 s réelles** ; session valide. Les deux enveloppes et reconstructions sont valides. Tous les champs de partie sont strictement identiques à la continuité 2b0, sauf le temps : **+0,783333 s**, soit la prise allongée de 0,8 s moins un pas de simulation de 1/60 s. Aucun choix, gain, résultat de combat ou conséquence ne varie.

Film continu : **541 images / 22,542 s / 1170 × 540**, sans audio ; revue à 1 s sur toute la séquence, complétée par la revue cible à 0,5 s et les natifs critiques. Fermeture, retrait et recueillement restent visibles dans le parcours réel. Le raccord termine sur le dialogue de l’aube ; le corps extérieur à 22 s est celui de la branche narrative déjà établie, pas une téléportation nouvelle d’Essomba. Sept textures GPU à la fermeture comme précédemment. `continuite-415f.json` contient les empreintes / comparaisons et les quatre images `continuite-*.jpg` montrent les étapes. Le test du palais adapté est vert : **5 tests / 117 assertions**, 9,509 s.

## Blocage intermittent pendant la dernière régression

La reprise monolithique a été interrompue après plusieurs minutes sans progression dans `test_the_last_dog_follows_the_first_pack_without_celebration_or_lost_rewards`, hors des deux scènes. Aucun échec d’assertion n’était remonté ; un échantillonnage constatait une activité CPU du processus, pas un processus dormant. Une première copie instrumentée s’est aussi bloquée ; une seconde a terminé en 3,981 s. Le fichier original a ensuite passé **trois reprises isolées, 5 tests / 50 assertions chacune** (3,909 / 3,913 / 3,818 s GUT ; temps des processus dans `combat-isole-reprises.json`). Il s’agit d’une intermittence observée du banc ou du code de cette fin de combat ; la cause n’est pas démontrée et aucune correction n’est revendiquée. Le passage interrompu ne compte pas comme vert. Les 85 autres scripts sont relancés en trois processus séparés pour conserver une couverture complète sans masquer ce constat.

## Validation finale sur le commit livré

Couverture exacte des **86 scripts / 499 tests / 13 949 assertions**, verte **par processus séparés** : 29 scripts / 200 tests / 6 998 assertions (105,374 s), 28 / 201 / 3 926 (70,289 s), 28 / 93 / 2 975 (102,705 s), et fichier original du combat isolé 1 / 5 / 50 (3,909 s, trois reprises vertes). Total d’une couverture unique : 282,277 s GUT. Aucun script de la sélection initiale omis ou compté deux fois. Les configurations exactes, journaux et réserves sont conservés dans `validation*.json` / `validation*.log`. Ce bilan ne transforme pas le passage monolithique interrompu en réussite.

La trajectoire finale `trajectoire-81.json` relève 81 instants sur le modèle fermé réellement livré ; les mêmes seuils physiques passent. Contrôles de données (2 130 fichiers), taille (1 874 fichiers ≤400 lignes), droits (2 924 assets), modèles / clips, traductions (5 035 textes anglais) et 11 tests Python i18n verts. Cache d’import vérifié contre le MD5 du GLB livré. Quatre avertissements / quatre dépréciations GUT et 15 ObjectDB à la fermeture du deuxième lot ; ils ne sont pas déclarés corrigés. Les modifications préexistantes de cheveux et les onze imports audio sont restés identiques.
