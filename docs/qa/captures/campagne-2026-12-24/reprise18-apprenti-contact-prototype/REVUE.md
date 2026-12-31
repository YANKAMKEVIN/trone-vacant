# Soin de l'apprenti — prototype refusé, hors jeu

Source de runtime `28ab55e4` (identique à 3bce), vraie [reprise de forge](../reprise18-controle-28ab-ch7/forge-entree-save.json). Essai dans une copie sous `/private/tmp`, aucun fichier de gameplay modifié. Profil QA isolé ; natives minimisées dès création, audio Dummy, volume système inchangé. Le prototype efface uniquement le repère de reprise dans son état en mémoire pour éviter de rejouer automatiquement le dialogue ; il ne réécrit pas le snapshot.

## Observations

La première IK rejoint les centres anatomiques des paumes à moins de 2 mm, mais le [gros plan v3](v3-vue-1.png) révèle une interpénétration. La distance d'un centre de paume aux triangles de peau n'est **ni une preuve de contact de surface, ni une mesure de pénétration**. L'essai v3 ferme avec quatre objets / une ressource encore retenus ; il n'est pas admis comme contrôle propre.

Le [v4](v4-vue-1.png) relève la main de 4 cm : les doigts restent schématiques et le contact n'est pas convaincant. Attente du démarrage prolongée et références locales libérées dans le conducteur ; cette exécution verbose ne présente plus la fuite, mais émet les avertissements de conversion matérielle RGB8→RGBA8. Cela ne démontre pas à lui seul la cause des fuites antérieures et ne constitue pas un journal sans avertissement.

Le [v5](v5-vue-1.png) utilise les doigts étendus et deux normales opposées. Le journal de ce dernier essai est propre, **mais la main devient visuellement trop verticale**. Le solveur converge ; le résultat artistique est refusé. L'herbe est absente, l'approche n'est pas jouée, l'UI n'est pas celle du dialogue : aucune de ces vues n'est présentée comme une scène intégrée ni une preuve de soin abouti.

## Prochaine correction avant intégration

1. Calibrer la paume droite réelle d'Abena et la gauche du modèle `mineur` (corps Yao) dans leur repère osseux, à partir de la peau déformée ; éviter de confondre axe de l'index, plan du pouce et normale réelle de paume.
2. Vérifier l'ouverture des doigts sur ces deux rigs sans modifier les contacts déjà validés de Tamo / Essomba / Mbanda. Si nécessaire, mesure opt-in par personnage dans `data/personnages/mains.json`, avec comparaison aux triangles visibles et vue de trois quarts.
3. Ajouter une petite touffe d'herbe originale comme objet réel ; elle doit se trouver entre la main soignante et celle du blessé, avant pression, et rester cohérente au relâchement.
4. Jouer présentation de la main → approche de l'herbe → pression → retrait → soulagement ; regards vers la main puis vers Abena. Ne pas utiliser une grande lueur qui cacherait un contact raté.
5. Brancher la prise avant la réplique canonique, conserver consommation de l'herbe, deux remèdes, 80 Cauris, choix suivants et textes 2D ; passage rapide / mouvements réduits / reprise vers le même tableau.
6. Revoir en mouvement avec panneau réel aux deux résolutions, puis reprendre le parcours C7 depuis le snapshot réel. Ne pas déplacer les récompenses ni marquer un geste « montré » avant cette validation.

Conducteur et dernière spécification conservés uniquement comme matériau QA ; ne pas les charger depuis le jeu. Les essais fixes n'établissent aucune fluidité réelle. Le lot Mbanda est livré ; ce soin du C7 reste ouvert.
