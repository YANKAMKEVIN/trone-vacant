# Références sur 875ae2b7 — revue indépendante après portage des modèles

380 tests / 10 801 assertions dans 57 scripts passent. Trois parcours depuis des sauvegardes QA exactes, données et ressources Git intégralement figées ; aucun profil personnel. Les trois enveloppes et reconstructions GameState sont valides. Détails et avertissements dans `validation.json`.

| Parcours | Temps joué | Preuve native muette |
|---|---:|---|
| Siège depuis fin C13 avec serment Grand Fleuve | 1 609,317 s | Porte 493 images ; jonction 828 ; préparation Kouassi 143 |
| Chapitre 10 depuis fin C9 | 5 278,550 s | Tamo 1 030 images / 42,917 s |
| Palais depuis la sortie de ce siège | 1 304,533 s | Ngono + serment 2 798 images / 116,583 s ; dernier souffle → aube 606 / 25,25 s |

Le bot joue aussi les combats entre les extraits. Les contrôles de session passent ; sept textures GPU à la fermeture du palais, avertissement Jolt de nombre de jobs au chapitre 10, aucune de ces alertes déclarée résolue. Suite GUT : quatre avertissements, quatre dépréciations, quatorze ObjectDB de fermeture. Les 24 images/s sont un temps fixé du banc, pas une mesure de fluidité humaine.

## Ce qui tient à l’image

Le soin touche les côtes de Tamo, les mains se retirent avant le relevé, puis Sika et Tamo restent face à face. Les nouveaux matériaux améliorent la cohérence des peaux. Essomba repose plus lourdement ; les deux panneaux parlés n’annoncent plus un glissement et un agenouillement déjà joués. Akissi atteint le visage et reste auprès de lui sous la fermeture des yeux, avant le raccord à l’aube. Le siège conserve les mêmes corps et Kamé quitte la victime par l’extérieur.

Revue : Tamo 0–40 s toutes les 5 s et image finale 1 029 ; Essomba 0–24 s toutes les 4 s ; Ngono / serment 0–110 s toutes les 10 s ; jonction ensemble toutes les 5 s et retrait 26–29,5 s toutes les 0,5 s. Ces échantillons ne représentent pas une inspection de chaque image.

## Ce qui interdit encore de déclarer ces scènes abouties

- **Tamo disparaît au recrutement**, malgré la notification. Il est actif dans le récit réel, mais troisième compagnon après le chef alors que deux corps seulement sont affichés. L’ordre de combat doit être préservé ; un raccord visuel suffit. La première interprétation « en réserve » était incorrecte.
- Les témoins restent trop génériques ; un habitant marche aussi derrière le soin. Les regards doivent mieux suivre le patient sans agiter tout le groupe.
- **Ngono porte une plaque rigide à la place du châle** au sol. La demande artistique précise existe dans `art/animation/ngono_chale/`. Ses avant-bras ont aussi un contraste excessif à vérifier dans les matériaux.
- À 90 s, Essomba parle dos à un mur : l’intention du départ existe, sa destination spatiale reste confuse.
- Les mains du serment se joignent, mais la finesse des doigts et des expressions reste limitée.
- Les flèches du siège restent racontées ; ne pas supprimer une description d’action non montrée.

Le chapitre 10 produit exactement le même payload final que la continuité précédente, temps / position compris. Le siège conserve équipe, sac, bestiaire, récoltes et tous les drapeaux ; pose finale et temps changent avec les nouveaux déplacements. Aucune note de 18/20 n’est attribuée.

## Correctif du raccord Tamo en cours de livraison

Le diagnostic « réserve » a été rectifié : le vrai récit le rend actif ; le plafond d’affichage de deux corps l’écartait. Le raccord reprend maintenant sa racine dans un suiveur privilégié, sans changer l’ordre de combat. V1 rejetée après revue ; V3 choisit une coupe franche et replace le groupe avant le retour. Les 180 images du retour mesurées gardent au moins 1,121 m entre racines ; les natifs critiques montrent les silhouettes séparées. Voir `tamo-raccord-v3.json`. Validation ciblée : 34 tests / 195 assertions, cinq scripts. Cela reste un banc construit tant que la nouvelle continuité n’est pas revue.
