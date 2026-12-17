# Cour d’Ekondo — matériaux et détails

Même branche `codex/cour-ekondo-3d`, PR #340 en brouillon, sans fusion.
Kevin juge la première construction encore trop éloignée du concept.

## Passe construite

- Trois matières originales : enduit latéritique, grès sans joints peints et bronze patiné.
  Albédo, normales OpenGL et rugosité en 1024 px, avec mipmaps ; sources/prompts/recette
  archivés dans `art/environnements/cour_ekondo/matieres/`, droits au registre.
- Dallage plus calme, joints réduits à 18 mm et variation de teinte limitée à 14 % [D].
- Piers de porte adoucis, cadres et chevrons sculptés, tringles/tentures tissées,
  verrou à plusieurs niveaux avec rayons, boulons et noyau lumineux réduit.
- Fourreau de conduit et bagues de fixation, toiture cerclée et consoles modelées.
- Galerie : assemblages, lattes de toiture, deux lanternes à cage et lumières sans ombres
  supplémentaires ; poteries et petits raccords de pierre aux pieds du bâti.
- Reflet local du bronze au haut uniquement, calculé une fois ; le groupe graphique
  existant masque la sonde au moyen/bas. Intensité [D] 0,45.

## Vérification

**34 tests GUT /5 647 assertions réussis** (architecture, chapitre 1, accès, physique,
budgets aux trois niveaux, cadrage, matières et cas 2D repris de main) et **11 tests Python** des captures.
Données, taille, traduction et budget d'assets contrôlés : **365,6 Mo 3D**, +4,5 Mo,
14,5 Mo haut et 92,6 Mo 2D. Géométrie de salle : 39 appels /181 370 triangles avant
personnages, ciel et passes d'ombre. Cela ne mesure pas les FPS d'un téléphone.

Défaut rencontré : rayons verticaux de la roue colinéaires à l'axe de visée de `beam`.
Axe secondaire adapté et régression de dimensions ajoutée ; contrôles repassés sans
cet avertissement. Les avertissements de rétention GUT à la fermeture restent signalés.

Le banc de la première cour n'initialisait pas explicitement `Graphics`. La revue
artistique initialise maintenant le vrai niveau **haut** et l'applique à la scène.
La capture native est en **1920 ×1080** ; le contrat rejette un niveau vide, un contrôle
headless présenté comme un rendu, ou une mauvaise résolution. Le film du duel historique
conserve son format 1280 ×720. Pas de fenêtre locale : headless/Dummy pour les tests,
Xvfb/Dummy distant pour les images. Aucune fusion, pas de test sur téléphone.

CI complète précédente (`50115087135`, première construction) : tous les contrôles,
bots, rendus et APK réussis ; un seul test GUT échouait car il exigeait les anciens
poteaux et l’ancien modèle de cercle. Le contrôle de disposition vérifie désormais
le dallage natif et l’aire libre ; les contrôles des quatre modèles historiques restent.

Rebase sur `main` (`050ae85c`, PR #341) : uniquement les 15 fichiers de la vague 2D
repris, vérifiés par comparaison avec la sauvegarde de la branche. Dossier historique
intégralement conservé avec les deux sections de suivi.

La première vue enrichie `50129120274` est retirée : la sonde en mode
`AMBIENT_DISABLED` supprimait l’ambiance des surfaces mates à l’ombre. Mode corrigé
en `AMBIENT_ENVIRONMENT`, test de régression ajouté ; brume de sol locale ramenée à
0,08 [D] pour garder la lecture des matières. Rendu intermédiaire `50130300185` annulé.
Le rendu suivant `50130821622` est également retiré : les couleurs de sommets
des anciennes fougères restaient presque noires. Réemploi de la fougère PBR du prologue,
sans teinte supplémentaire et avec trois exemplaires par massif ; test sur relief et
proportion de couleurs de sommets noires ajouté. La galerie et les poteries reçoivent
aussi des attaches et collisions raccordées.

## Revue native finale

[Run 50132580862](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50132580862),
code `cb12151e86cc023a45a9bcb833b6c84e1e3f9d5e` : **deux PNG bruts 1920 ×1080 relus**,
vrai niveau haut, caméra/HUD du jeu, Xvfb/Dummy distant. Feuillage vert à l’ombre,
enduit et grès chauds, roue et ferrures visibles, corps entiers, menu droit dégagé.
Les volumes architecturaux et la végétation restent plus simples que le concept.
Aucun niveau de qualité artistique chiffré ni fidélité intégrale au concept annoncé.

![Vue native](../../art/environnements/cour_ekondo/native_v2/cour_menu.png)

[Avant/après](../../art/environnements/cour_ekondo/native_v2/avant-apres.jpg),
[recadrages des détails](../../art/environnements/cour_ekondo/native_v2/details.jpg),
[seconde vue brute](../../art/environnements/cour_ekondo/native_v2/cour_menu_suite.png),
[manifeste](../../art/environnements/cour_ekondo/native_v2/cour.json),
[provenance](../../art/environnements/cour_ekondo/native_v2/provenance.json),
[JUnit lot](../../art/environnements/cour_ekondo/native_v2/gut-lot.xml),
[JUnit feuillage](../../art/environnements/cour_ekondo/native_v2/gut-feuillage.xml).

La comparaison précise le passage des réglages implicites/720p au haut explicite/1080p.
Les planches recadrent/redimensionnent les captures, sans retoucher les couleurs.
Le total GUT est dédupliqué entre les deux exécutions par `(classe, nom)`.
Estimation du banc complet : **123 appels /224 883 triangles /une lumière à ombre**,
pas une mesure de temps d’image sur appareil. La CI complète de la PR reste à attendre
avant toute fusion. Aucune fusion effectuée.
