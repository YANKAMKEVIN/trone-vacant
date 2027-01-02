# C9 — séparer le Grand Silure de celui des Lacs

## Défaut observé

Le groupe `silure` était utilisé à la fois pour `ch6_silure` et `ch9_silure`. La vraie sauvegarde QA de fin C8 contient déjà `combat.silure=true`. Les deux moteurs de rencontres lisent ce drapeau avant de proposer un groupe : la victoire de Sika au chapitre 6 faisait donc disparaître le Grand Silure de Kamé au chapitre 9.

Le contrôle continu fbe a fini C9 avec l’acte des filets attribué, mais **zéro Grand Silure vaincu** dans le bestiaire et un avertissement « Combat silure introuvable ». Le seul drapeau attendu par l’ancien bot était déjà présent au départ. Ce parcours n’est pas admis comme validation propre malgré son indicateur final de réussite.

## Correctif de données

Le groupe C9 devient `silure_fleuve` dans le gué 2D et la région 3D ; la rencontre reste exactement `ch9_silure`. Ennemis, statistiques, équipe prévue, terrain, gains et textes restent les mêmes. Le générateur régional référence ce nouvel identifiant ; le déclencheur d’exploration `silure` et la quête conservent leurs noms.

L’événement du récit emploie le nouveau groupe avec `id: "silure"` : cet alias conserve l’identité canonique de l’étape pour les anciennes ancres de sauvegarde. Les bots complets C9 demandent maintenant `combat.silure_fleuve`, y compris le parcours 2D. La route qui laisse les quêtes optionnelles conserve ses attentes d’origine.

Aucun drapeau du chapitre 6 n’est effacé ou réattribué. Une nouvelle victoire C9 écrit sa propre progression ; elle ne prétend pas constituer une victoire dans les Lacs.

## Anciennes sauvegardes

Le mécanisme existant `encounter_legacy_victory.gd` restaure la nouvelle victoire seulement avec une preuve du combat précis : ancien drapeau, ancienne issue « victoire », quête des filets acceptée et `grand_silure` vaincu dans le bestiaire. Ce combattant n’apparaît que dans la rencontre C9. Une victoire du Silure ordinaire, un Grand Silure seulement vu, une fuite ou une défaite ne suffisent pas.

Cette restauration ajoute uniquement les identifiants techniques de victoire / issue ; elle ne réaccorde ni expérience, ni objets, ni bestiaire, ni relation. Les anciennes scènes et quêtes déjà terminées restent terminées, y compris si l’ancien défaut avait sauté le combat ; on ne les rouvre pas pour imposer un nouveau gain. Une reprise avant le combat retrouve la même étape ; après le combat elle retrouve la réplique suivante.

## Validation attendue

Les tests reproduisent d’abord le défaut sur les systèmes 3D et 2D, puis vérifient indépendance des deux victoires, preuves anciennes, absence de double gain et stabilité des ancres. Le parcours neuf depuis la vraie fin C8 doit réellement vaincre un Grand Silure et gagner son nouveau drapeau, sans avertissement de groupe absent. Le contrôle 2D doit également exiger ce combat. Ces validations restent à associer à leurs sources et résultats réels dans le dossier QA ; le vert des tests de données seul ne clôt pas ce lot.

## Audit connexe, non corrigé dans ce lot

Quatre autres identifiants sont partagés entre des rencontres de chapitres différents : `loups` (1 / 2), `sanglier` (2 / 6), `singes` (3 / 8), `bakary` (8 / 14). Ce sont des candidats à vérifier, pas quatre corrections présumées terminées. Il faut relire les conditions narratives, les parcours réellement joués et les preuves possibles des anciennes victoires avant toute migration ; ne pas effacer un ancien drapeau pour faire apparaître un combat.
