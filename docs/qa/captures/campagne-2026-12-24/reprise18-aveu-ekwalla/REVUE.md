# Aveu : couteau, interposition et renoncement

Source intégrée : **a6474d47921beeb3de06b75ab3de8e0bffd18b50**, même branche et PR #431, sans fusion. Ekwalla sort le couteau, Kamé se place entre lui et Étondè, puis Ekwalla le ramène à sa ceinture. La même arme passe de la main au bassin. Les témoins déjà présents reculent au lieu de traverser le geste ; aucun recrutement ni corps supplémentaire. Tous les textes, choix, effets et objectifs sont strictement conservés, vérification sémantique du JSON avant intégration.

## Contacts et méthode de contrôle

La prise est calibrée sur la vraie main de Tchami, modèle d’Ekwalla. Les doigts repartent de leur repos réel avant la fermeture : le clip de marche ne peut leur imposer une autre courbure. La torsion supplémentaire du poignet a été supprimée pour simplifier le geste. Le passage au bassin utilise une orientation normalisée, indépendante de l’échelle du squelette. Les anciens index retrouvent les mêmes répliques canoniques et leur tableau final sans rejouer les gestes ni attribuer de récompense.

Le prototype P passe **5 tests / 371 assertions** en profil haut : contacts aux instants intermédiaires, ceinture, interposition, cadres, reprises avec mouvements réduits et anciens index. Ce résultat de prototype reste distinct des validations du commit intégré.

Le contrôle natif Q mesure les surfaces **après le rendu effectif**, et vérifie que les sondes passent après la pose de chaque prise : **243 images contrôlées**, 243 ordres de modificateurs corrects, **aucun croisement main / couteau ni vêtement / couteau**. L’attache suit son repère de main sur toutes ces images. Les contrôles statiques mesurent environ **3,1 mm** entre la peau et le couteau tenu. Les 3 mm de marge d’intersection sont conservés.

## Refus et défauts du banc

Les premiers essais gardaient la main trop haute au retour à la ceinture et laissaient un témoin masquer Étondè. La prise de combat standard traversait la main. Le guidage vertical utilisé pour une longue perche ne convenait pas au couteau : refusé. Les corrections restent propres à cette scène, sans modifier la prise de toutes les armes du jeu.

Une première série de poses statiques verte ne révélait pas les doigts refermés par le clip de marche. Les contrôles ont donc été étendus aux instants intermédiaires et aux surfaces après rendu. Une seconde erreur concernait le banc : ses sondes, créées lors de la première prise, passaient avant la nouvelle pose après un changement de tableau. Les relevés N/P de la fin de geste sont refusés comme mesure du jeu ; sondes renouvelées après chaque pose, ordre contrôlé dans Q. Le premier test d’anciens index oubliait aussi le mode de reprise du runner : défaut du test corrigé, aucune migration du jeu revendiquée pour ce refus.

## Revue visuelle

Prototype Q : **974 images / 40,583 s, 24 i/s**, minimisé dès la création, audio Dummy, profil isolé. Phase construite explicitement depuis un vrai checkpoint post-combat C9 a36 ; le film ne vaut pas traversée continue. Revue à 15/17/19/21/23/25/27/29/31 s : menace, entrée de Kamé, mains ouvertes, abaissement du couteau, pose de lecture finale et vrais panneaux de dialogue. Le temps de lecture est imposé par le conducteur ; il ne constitue pas un essai humain du rythme des textes.

![Menace, prototype Q](aveu1170q-trace-420.jpg)
![Interposition, prototype Q](aveu1170q-trace-575.jpg)
![Renoncement, prototype Q](aveu1170q-trace-740.jpg)

## Limites artistiques

La première arrivée en pirogue d’Étondè demeure racontée plutôt que jouée. Les mains et les vêtements de Tchami restent peu détaillés ; le couteau à la ceinture n’a pas de fourreau détaillé. Un fragment de témoin subsiste au bord gauche du cadre. La finesse des expressions et le cadrage de toute la confession peuvent encore progresser. Les funérailles et l’agenouillement d’Étondè restent un lot distinct. Aucun 18/20 automatique.

## Validation sur source intégrée

**81 tests / 3 408 assertions par profil haut et moyen**, 15 scripts, réussis sur le commit intégré. Temps moteur haut **106,620 s**, moyen **120,252 s** ; temps réel **111,942 / 125,356 s**. Quatre avertissements numériques GUT connus, aucune erreur moteur ni fuite.

C9 continu depuis la vraie fin QA C8 paix a897 : **268,117 s réelles / 5 885,150 s moteur / 87 repères**, Grand Silure effectivement vaincu, bot réussi, **12 382 sources sans dérive**, fermeture propre. Comparaison exhaustive des sauvegardes avec 5651f150 : seuls **+4,345 s de temps de jeu** et le checksum dérivé diffèrent ; choix, inventaire, statistiques et tous les autres champs sont identiques.

Deux captures ciblées sur le commit intégré : **1170 × 540, 32,260 s réelles**, **960 × 540, 32,134 s**, 974 images / 40,583 s chacune à 24 i/s. Aucun patch QA, aucune dérive, fermeture propre ; **243 images contrôlées après rendu par format**, ordre des modificateurs correct et aucun croisement main / couteau ou vêtement / couteau. Le format 960 est relu aux images 420/575/740/754 ; la récupération du film final 1170 de 29,5 à 31 s à 4 i/s.

Le film continu de 588 images / 147 s à 4 i/s enregistre rive, aveu et funérailles ; le reste du chapitre est joué et rendu sans être enregistré. Revue à 40/50/60/70/80/90/100/110 s, puis 120/130/140 s : la confrontation reste présente dans le parcours réel et le retour aux propositions de Ndjock / du pêcheur fonctionne. Les funérailles montrent encore les gestes manquants du lot suivant. Film ciblé complet et extrait continu 73–93 s dans ce dossier ; film continu complet référencé avec empreinte dans `films.json`. Aucune déduction de fluidité réelle depuis une cadence forcée ou un film continu à faible cadence.

Réserve 2D en cours de diagnostic : la première passe termine la progression et les 74 relectures de sauvegarde, mais signale 16 objets / 6 ressources retenus à la fermeture. Le mode verbeux ne reproduit pas ces fuites ; son assertion stricte est néanmoins refusée par les avertissements de conversion matérielle RGB8 → RGBA8 propres à ce diagnostic. Les journaux des deux refus sont conservés. Une fermeture QA avec drainage prolongé est contrôlée séparément ; aucune correction de fuite du jeu n’est revendiquée.

Le troisième passage normal, avec attente de fermeture du conducteur portée de 12 à 240 images physiques, termine proprement : **57,219 s réelles**, **74 sauvegardes relues**, 12 382 sources sans dérive, audio Dummy, fenêtre minimisée dès sa création. Aucune erreur ni fuite signalée sur cette exécution. Cette modification concerne le banc QA seulement ; elle ne prouve pas l'absence de fuite intermittente dans le jeu. Les trois résultats restent conservés séparément.
