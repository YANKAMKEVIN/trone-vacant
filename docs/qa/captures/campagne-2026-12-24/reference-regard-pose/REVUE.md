# Regard — iris et tête réellement jouée

Dans les paroles de Tamo après le soin, la cible de Sika était correcte, mais ses iris se calculaient dans le repère de la tête avant la retouche d’animation. La lecture de pose hors du modificateur de squelette ne correspondait pas au visage finalement rendu. Le cache publié par `skeleton_updated` fournit désormais le même repère joué aux iris HD et aux visages projetés. Le cache est invalidé au repos ; la méthode publique `head_space()` conserve sa lecture directe. Cible, rotations de tête, saccades, clignements, postures et expressions restent inchangés.

## Régression et mesure indépendante

La nouvelle régression construit les vrais corps `alma_adulte` (visage HD) et `alma` (peinture projetée), applique une posture de dialogue et mesure dans un modificateur placé après celle-ci. Une correction réelle des yeux est requise ; l’écart maximal doit rester sous 0,06 en coordonnées du shader de regard. Même test sur la copie Git et assets figés **1404aa50** : **deux rouges, 8/10 assertions**, 0,223 s, maxima **0,29536 / 0,24299**. Candidat : **10/10**, 0,206 s, maxima **0,04413 / 0,00487**. Il s’agit de temps de test accéléré, pas d’une mesure de fluidité humaine.

Sonde dans la vraie scène construite depuis la sauvegarde QA C9 : **508 échantillons** pendant les paroles de Tamo, après 0,8 s de stabilisation. Cible demandée sans écart dans les deux versions. Écart des iris au regard attendu : médiane **0,13074 → 0,00456**, maximum **0,19536 → 0,03465**. Ce sont des coordonnées de shader, ni des degrés ni des pourcentages. L’angle de la tête est strictement conservé : médiane **8,06483°**, maximum **12,57139°**. Les JSON contiennent les mesures ; les empreintes des données brutes et des sources sont dans `controle.json`. Les fichiers `conducteur-*.txt` documentent le conducteur QA, pas du code de jeu chargé.

Suite élargie finale, headless / Dummy à cadence libre : **74 scripts / 465 tests / 11 797 assertions, 236,382 s**, tous réussis. Quatre avertissements GUT, quatre dépréciations et 14 ObjectDB à la fermeture restent consignés. Scènes de soin, prise de main, palais, sauvegardes, passages rapides, mouvements réduits et systèmes de visages couverts selon les tests de cette sélection ; aucune CI distante revendiquée.

## Revue native et limites

Film construit **529 images / 22,04 s à 24 i/s**, caméra et panneau réels, séquence terminée ; fenêtre minimisée dès sa création, pilote Dummy, MP4 sans audio. Secondes 10 / 11 / 12 / 13 / 14 inspectées, avant/après au même plan à 14 s. L’écoute est cohérente avec l’interlocuteur, mais le gain visible reste fin à cette distance ; les cheveux masquent une partie des yeux et les expressions demeurent sobres. `camera-jeu-14s-apres.jpg` est une image native sans recadrage ; avant : `../reference-tamo-peau/camera-jeu-000336.jpg`. La mesure indépendante étaye la correction ; le plan seul ne prouve pas une expressivité achevée.

L’avertissement du collecteur sous le panneau appartient au tribut précédant la capture, pas au soin. Aucun avertissement de ressources à la fermeture de ce film. Les parcours continus 1404 ont précédé ce changement ; le parcours livré est confirmé ci-dessous. Rien ne permet encore de déclarer les scènes de référence à 18/20. Sauvegardes personnelles et volume système jamais utilisés ou modifiés ; WIP cheveux et imports audio préservé.


## Confirmation continue e2b7cee6

Reprise de la vraie fin C9 sur une copie indépendante de **13 277 fichiers** correspondant au commit livré, assets compris ; zéro dérive après. C10 termine : **5 227,68 s bot / 300,03 s réelles**, session valide, aucune erreur du conducteur. Contenu de sauvegarde final strictement identique à 1404, durée de jeu incluse ; deux enveloppes et reconstructions valides. Détail et empreintes `continuite-e2b.json`.

Film **971 images / 40,46 s**, sans audio ; écoute relue chaque seconde 10–14, en contexte du soir. La tête et les yeux restent orientés vers l’interlocuteur ; cheveux masquants et expressions sobres demeurent. Le reste de C10 se poursuit hors de la fenêtre enregistrée. Aucun avertissement de ressources à la fermeture. Le temps réel supérieur au parcours précédent, exécuté avec d’autres diagnostics en parallèle, ne constitue pas un benchmark comparatif de performances. Les modifications d’attention pendant le soin préparées après e2b sont exclues de ce film et de cette validation.
