# Mbanda — prototype de contact, non intégré

Base de jeu `25d07221`. Ce dossier conserve une proposition **hors du runtime livré** : le soin de `ch6_03_soins` reste inchangé dans le jeu. Aucun 18/20 déclaré. Le [chapitre continu livré](../reprise18-continuite-25d-c6/REVUE.md) reste le témoin fonctionnel de référence.

## Défaut observé et itération

Dans la revue du C6, le soin n'avait ni patient lisible ni contact. Un premier prototype ajoutait un patient sur une natte, mais son avant-bras restait sur le buste : le geste se lisait comme un soin du torse. Le panneau masquait ensuite le malade. Cet essai est **refusé** : [image V6](refuse-v6-torse.jpg).

La proposition V13 déploie l'avant-bras hors du torse, ajoute un appui, place Sika agenouillée face au bras et approche ses paumes sans changer les longueurs des membres. Le plan du geste montre le malade et les mains ; l'insert de dialogue élargit et abaisse la visée pour garder le patient au-dessus du panneau. Ndèye et Bintou sont orientées vers lui.

![Contact V13, vers 5,83 s](v13-contact.jpg)

![Patient et panneau réel V13, vers 12,5 s](v13-panneau.jpg)

## Contrôles réellement effectués

- Une capture native V13 de **379 images**, 1170 × 540, 24 images enregistrées par seconde, fenêtre minimisée dès sa création, pilote audio Dummy et profil isolé. Code zéro, sources figées sans dérive ; aucun avertissement ou erreur dans le [journal](capture-v13.log). [Résultat du conducteur](capture-v13.json) : contrôle rendu. Ce parcours construit est limité au soin et au premier panneau ; ce n'est pas le chapitre continu.
- Dix mesures de pose entre 3,9 et 7 s, après remise à zéro du clip avant chaque application. Distance du centre de paume aux triangles déformés de l'avant-bras : **1,9993–2,0000 mm à gauche, 2,0004–2,0014 mm à droite**, correspondant à la marge de 2 mm prévue. [Mesures](mesures.json), [journal brut](contacts-dix-instants.log). Ce n'est pas une mesure de tous les doigts, des intersections entre toutes les surfaces, ni de chaque image native.
- V11 : film muet de 15,792 s revu aux temps 0, 2, 4, 6, 8, 10, 12 et 14 s ; approche, agenouillement, tenue et récupération observés par échantillonnage. V13 : images natives 140 et 300 examinées directement pour les mains, la lueur et le panneau. La fluidité de toutes les transitions n'est pas encore validée.
- Le premier conducteur ne donnait pas à son état construit le déblocage `deblocage.voie.soin`, acquis dans `ch3_04_soin` : la lueur était correctement refusée par le moteur. Le conducteur V12/V13 a été corrigé, **sans retirer le verrou narratif du jeu**. En V13, le centre lumineux est aussi remonté au-dessus de la peau ; un signe doré devient visible près des mains.

## Limites qui empêchent l'intégration

1. Aucun signe de brûlure propre au patient : ne pas considérer la texture usée de sa tunique comme une blessure.
2. Bintou ne transmet pas encore le linge mouillé. Ses mains et sa position ne constituent pas une action achevée ; son reflet doré attire excessivement le regard.
3. La réaction du patient, le regard des témoins, les doigts, le soutien de la tête et tous les appuis doivent être contrôlés en mouvement, puis aux deux formats.
4. Le conducteur présente encore la didascalie après l'action. L'intégration devra employer la mécanique de geste visualisé seulement lorsque l'action complète est montrée ; conserver les descriptions en 2D et lorsqu'elle n'a pas été vue.
5. Reprises, passage rapide, mouvements réduits, retour au dialogue suivant, sauvegardes et vrai parcours continu restent à tester pour cette proposition. Aucun test GUT de cette scène n'est annoncé comme livré.

## Reproductibilité et suite

Le [patch candidat](interpretation-candidate.patch) s'applique à `data/recit/interpretation_3d.json` de la base `25d07221` **dans une copie QA seulement**. Il ajoute deux prises et une distribution locale du patient ; aucune scène canonique n'est modifiée. Son SHA est conservé dans `mesures.json`. Les conducteurs de [capture](mbanda_capture_impl.gd.txt) et de [mesure](mbanda_measure_impl.gd.txt), ainsi que leurs entrées, sont joints. Ils supposent les autoloads du projet et le recorder QA existant ; lancer avec le compilateur et les profils isolés, jamais avec le profil personnel.

Prochaine étape : blessure sobre et lisible, linge original et transmission physique, puis déroulement canonique complet. Le [brief Sadio](../../../../art/brief-sadio-mbanda.md) couvre séparément le corps enfant manquant ; il ne remplace pas le travail de mise en scène du soin.
