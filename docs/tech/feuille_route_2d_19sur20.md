# Trône vacant 2D : 50 actions vers le « 19/20 »

Liste établie le 2026-12-19 après la fusion des chapitres 12 à 14 (PR 316, 331). Estimation de Claude, sans relecture complète de `etat-projet.md` : à croiser avec les « Reportés ». Aucune action ne dépend de Kevin. Priorité proposée : 1, 2, 13, 25, 28, 45.

## Personnages et art
1. **[fait, visages carrés]** Visages (`personnages`) peints pour les 4, découpés des planches ; restent les grands bustes à expressions. Grands bustes de dialogue pour Ebongué, Ngono, Issa et la fille de la sage-femme.
2. **[fait]** Planches de marche d'Essomba, Awa, Koffi et Yao (Kling, identité gardée depuis leurs anciennes planches). Soldat à lance de Kossa : modèle de garde.
2b. **[fait]** Peints avec Kling (PR suivante) ; **[trouvé au point 16]** 13 acteurs des chapitres 3 à 6 n'avaient aucune planche (silhouette bleue) : assiatou, bile, cheffe_kossa, enfant_kelenga, femme_puits, kadi, lamine, massamba, nene, owona, pelerin, tiemoko, veilleuse (+ soldat_lance, masqué : modèle de garde à choisir). Les 13 sont peints. Test `test_every_story_actor_is_painted_or_masked` sur tous les chapitres.
3. Passe de cohérence de style sur les 4 planches Kling (proportions, lumière, liseré).
4. Poses de combat et de coups reçus pour les personnages récents.
5. Clignement et expressions (colère, peur, joie) pour les bustes.
6. Corriger le disque noir sur la fronde de Nafi en combat.
7. Audit de tous les personnages : planche, yeux, bustes, hauteur cohérente.
8. Ombres au sol cohérentes selon la lumière du lieu.
9. Reprendre les lieux ternes de la planche de luminosité.
10. Contrôle automatique : chaque lieu a des zones vivantes (règle « environnement vivant »).
11. Effets de sorts, coups et soins peints dans la même main.
12. Audit des icônes d'objets, techniques et états de combat (manquantes ou provisoires).

## Parcours et contenu
13. **[couvert par segments]** La CI joue chaque chapitre (prologue à 14) avec un bot ; un enchaînement d'un seul tenant demanderait un moteur de reprise d'état entre chapitres.
14. Bots pour toutes les voies des chapitres 5, 7, 9 et 10.
15. Test de chaque quête secondaire jusqu'à sa récompense.
16. Chaque PNJ nommé dans les textes existe dans un lieu.
17. Chaque lieu cité est atteignable depuis la carte, sans cul-de-sac.
18. Équilibrage des combats au simulateur sur tous les chapitres.
19. Équilibrage de l'économie (prix, butin, artisanat, récolte).
20. Contrôle des textes : fautes, noms propres, cohérence entre chapitres.
21. Traduction anglaise relue en contexte (longueurs dans les boîtes).
22. Test des drapeaux de récit : chronologie et continuité entre chapitres.
23. Relecture des trois fins et de leurs épilogues, et des drapeaux qui les déclenchent.
24. Journal, bestiaire, lexique : tout ce que le récit débloque est consultable.

## Technique et robustesse
25. Tests de sauvegarde et reprise à chaque étape clé de chaque chapitre.
26. Tests de migration avec des témoins de chaque ancienne version.
27. Mise en arrière-plan et retour en plein combat et en plein dialogue.
28. Mesure de performance de chaque lieu au niveau « moyen » (S21), en CI.
29. Mesure de mémoire et temps de chargement des lieux les plus lourds.
30. Enchaînement de nombreux changements de lieu (fuites mémoire).
31. Taille de l'appli : élaguer les ressources inutiles, compresser les planches.
32. Découper les fichiers proches de 400 lignes avant qu'ils bloquent la CI.
33. Seuil de couverture bloquant sur la logique pure.
34. Test de bout en bout des menus à la manette et au toucher.
35. Donnée absente : message clair, jamais de plantage.
36. Journal de plantage et rapport automatique pour les bots en CI.

## Interface et confort
37. Lisibilité des textes sur petits écrans et selon la taille choisie.
38. Mode daltonien et contrastes (barres, icônes, alertes).
39. Zones tactiles : taille et espacement minimums vérifiés.
40. Aides et tutoriels contextuels pour chaque mécanique introduite après le prologue.
41. Écran de réglages complet : son, langue, graphismes, sous-titres, vibration.
42. Menu de pause fiable partout (combat, cinématique, dialogue).
43. Passer les scènes déjà vues, avec historique des répliques.
44. Récapitulatif « où en suis-je » à la reprise d'une partie.

## Son et finition
45. Musique et ambiances pour tous les lieux des chapitres 12 à 14.
46. Bruitages manquants : pas selon le sol, portes, coups, sorts.
47. Passe de mixage mesurée sur les nouveaux sons (`check_audio`).
48. Transitions et fondus homogènes entre lieux, combats et cinématiques.
49. Trailer et captures de boutique tirés du jeu, description en deux langues.
50. **[fait pour les 17 planches Kling]** Registre des droits à jour pour chaque nouvel asset (dont les images Kling) avant toute version vendue.
