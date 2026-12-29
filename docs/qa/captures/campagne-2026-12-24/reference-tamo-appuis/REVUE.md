# Tamo — appuis réels et préparation du geste

Base : `6d64e08314379613d2325d254bab7cc89fe8fb38`. Même branche, aucune fusion.

## Défauts et correction

Les repères d’os ne détectaient pas les vrais orteils suspendus : 109/102 mm pour Sika, 67/53 mm pour Tamo dans la pose tenue. Seules les chevilles sont recalibrées ; jambes, genoux et cibles des mains conservés. Une correction des chevilles seule faisait traverser les chaussures jusqu’à 164 mm pendant le mouvement : essai rejeté. Une enveloppe de 52 véritables sommets pondérés, activée seulement pour ces deux prises, relève le bassin uniquement lorsqu’un pied entre dans le terrain. Correction avant les cibles de bras et de regard. Pas de modification de la marche générale.

La descente tendait aussi trop tôt les mains vers le visage de Tamo. La nouvelle pose intermédiaire garde les mains près du corps jusqu’à l’agenouillement, puis atteint la blessure entre 1,5 et 2 s. Durée, texte, choix et conséquences inchangés.

## Vérification

Régression avant : **6 tests rouges, 261/314 assertions**, 11,592 s. Candidat : **6/6 tests, 314 assertions**, 11,620 s. Suite ciblée : **9 scripts / 28 tests / 673 assertions**, 51,490 s, verte. Joué, passé, mouvements réduits et reprise contrôlés. Les vrais sommets des chaussures sont mesurés indépendamment du correcteur ; la séparation des enveloppes des triangles de mains / tête vérifie la préparation, sans prétendre mesurer un contact précis. Contrôles de paumes sur la blessure conservés dans la suite existante.

Pose tenue : Sika 8,28/1,80 mm, Tamo 3,87/1,62 mm au-dessus du terrain, plusieurs points de soutien par pied. Échantillonnage exploratoire du mouvement : 46 états, minimum −0,53 mm ; les instants de la régression sont différents. Le test lit les textures JPEG en CPU pour distinguer tissu et chaussures, aucun chargement d’image dans le correcteur du jeu.

Film construit `tamo-pieds-v3.mp4` : 529 images / 22,042 s, 1170×540, 24 images/s fixes, sans audio. Relu de 0 à 21 s par pas de 1 s, toutes les pages, avec examen antérieur de la descente à 1 / 1,5 / 2 s. Copie indépendante contenant les mêmes réglages d’appuis et de préparation ; ce film n’est pas une nouvelle continuité figée identifiée par commit. Le bandeau d’objectif initial appartient au départ artificiel du conducteur ; ne suffit pas à conclure à un défaut de campagne. La cadence fixe ne prouve pas la fluidité mobile.

## Limites

La robe traverse encore le terrain : correction géométrique séparée en cours, non incluse dans ce lot. Ce résultat ne suffit pas à déclarer le soin achevé artistiquement. La main d’Akissi reste également ouverte sur Essomba. Tous les tests sont headless / Dummy ; capture minimisée dès sa création, aucun changement de volume système. Aucune sauvegarde personnelle utilisée.
