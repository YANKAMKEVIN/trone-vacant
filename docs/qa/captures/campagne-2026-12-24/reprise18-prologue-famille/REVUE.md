# Reprise 18 — prologue, mains et accueil

## Défauts et corrections

**Aya absente de la 3D.** Le film réel `5d6cbaac`, vers 520–525 s, faisait parler Mère Aya sans aucun corps visible pour elle ; le moteur filmait Alma et coupait une partie de Fatou sur le bord. La distribution exclusivement 3D ajoute le modèle canonique disponible. Aya reste cachée pendant l’appel « Ouvrez… », puis est révélée à sa première prise de parole. Ce seuil se déduit de l’index de scène et du locuteur, sans nouveau drapeau sauvegardé ; une reprise sur sa question ou la nomination la restaure. Les deux questions ont un plan partagé avec la vraie enfant. Le héros interne reste `sika` avec le corps d’Alma, 12 ans ; le premier prototype de test utilisait à tort `alma` comme identifiant de héros et a été corrigé.

**Mains traversantes malgré la proximité des repères.** Les peaux se coupaient entre elles (jusqu’à 14 croisements relevés dans le premier sondage). Repos de base stabilisé pendant le geste, doigts préparés, réglages propres aux deux prises, alignement au-dessus / du côté du partenaire avant contact, puis dégagement avant de rendre le poignet. Les durées de 2,5 s, positions finales du héros, choix et conséquences restent identiques. Une préparation plus haute de l’avant-bras de Nalé évite que la main recoupe celle de Kamé au relâchement. Aucun GLB ni réglage global de paume modifié.

**Raccord vers la clé.** Après la main d’Alma, Fatou dominait le premier plan pendant les mots de Nalé. Cette réplique cadre maintenant Nalé en rapproché. Le premier recadrage coupait le haut réel de sa tête en 16:9 (99–106 px contre une limite à 143 px) : composition locale réglée à 0,15, tête maintenant vers 183–190 px. Le reste des plans garde exactement son calcul précédent ; le nouveau réglage n’est présent que sur cette réplique. Les tests contrôlent la tête réelle dans les deux formats et sa lisibilité, avec le vrai panneau, après les deux choix. Les reprises anciennes donnaient une tête d’environ 189 px de haut sur 1080 ; la cible est désormais d’environ 380 px. Le seuil de lisibilité de ce portrait est fixé à 18 % de hauteur, pas présenté comme une règle universelle du jeu.

Les textes, étapes, choix, effets et gains des scènes 07 et 09 ont été comparés avant/après hors métadonnées de caméra : identiques. Les ancres de sauvegarde dépendent des répliques canoniques, pas du cadrage.

## Contrôles réellement exécutés

- Régression sur 5d6cbaac : Aya **0/2 tests, 5/10 assertions** ; mains **0/1, 250/327** ; raccord **0/1, 28/32**. Ces scripts exécutent bien la scène, sans erreur de parseur ou de chargement.
- Cible finale normale : **9 scripts / 68 tests / 856 assertions**, verts, **57,959 s**.
- Cible haute : **3 scripts / 7 tests / 471 assertions**, verts, **17,833 s**. Ces comptes recoupent la cible normale.
- Les mains sont mesurées à **33 instants par choix**, de 0,85 à 2,45 s : zéro traversée d’arête détectée dans les deux sens ; maintien à moins de 12 mm sur plusieurs points de peau, poignet naturel et reconstruction de peau à moins de 1 mm d’erreur au repos. Tolérance de l’outil : arêtes de moins de 6 mm et extrémités à moins de 3 mm ignorées ; ce n’est pas une preuve mathématique d’absence de toute intersection.
- L’ancienne borne de 4 cm des repères IK est conservée, après prise en compte du décalage de peau ; ce n’est plus elle qui prouve le contact. Un essai à 8 mm a été rejeté car il imposait une précision du repère atteignable qui ne décrivait pas la peau. La preuve stricte de contact vient des triangles rendus et du contrôle des arêtes.
- Prologue **2D complet, 7,85 s**, code 0, progression et sauvegardes du bot contrôlées. La distribution d’Aya ne s’ajoute pas aux acteurs communs 2D.
- Données 2 131, code 1 888 fichiers ≤ 400 lignes, traductions 5 035, onze tests Python : contrôlés.

## Revue native

Captures minimisées dès création, profils QA isolés, Dummy, MP4 sans audio. Films construits, pas encore parcours continus du nouveau commit :

- Main de Nalé v4 : 121 images / 5,042 s ; `sediment://file_00000000e9249210afecd367483e3061`.
- Main d’Alma v4 : 121 images / 5,042 s ; `sediment://file_00000000719491f4bd5fdc8be4520fde`.
- Aya v3 : 383 images / 15,958 s ; `sediment://file_0000000013909210bc5e11702717728c`.

Mains finales relues de 0 à 5 s à 1 image/s ; versions précédentes examinées à 2 images/s sur les mêmes gestes. Le raccord final montre Nalé et le début de la réplique suivante, pas sa lecture intégrale. Un axe intermédiaire masqué par la coiffure d’Alma a été rejeté. Aya relue de 0 à 14 s à 0,5 image/s : absence pendant l’appel, révélation sur la question, maintien des deux visages dans le plan de nomination. Les SHA disponibles et les scènes exactes sont joints. La capture d’Aya précède les derniers changements de caméra de Nalé ; ses propres réglages et sa distribution sont inchangés. Le parcours continu figé reste requis avant d’étendre ces preuves au chapitre entier.

## Limites ouvertes

Ni les mains ni les visages ne sont une performance d’acteur. Nalé reste principalement de profil pendant son court geste, puis est montrée de face au dialogue ; sa faiblesse / sa mort, l’épuisement de Fatou et les réactions dans toute la séquence demandent encore une revue en contexte. La porte n’a pas reçu d’animation d’ouverture et Aya n’a pas d’arrivée à pied : sa présence est révélée par la coupe. Blancs des vêtements / pierres très forts aux Portes, coiffures et géométrie des doigts encore stylisées. Sept textures à la fermeture des captures ; quatre ObjectDB / une ressource sur certains sondages. Les tests et la cadence imposée ne valident ni émotion humaine, ni fluidité sur téléphone, ni son. Aucune note 18/20 automatique.
