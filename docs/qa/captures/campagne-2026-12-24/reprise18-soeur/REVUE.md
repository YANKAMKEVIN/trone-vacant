# Kossa — tisane, contact et réveil de la sœur

Source jeu : `954c766ede0424e74bae8ddaa6e6eeab2286a2f2`. Même branche et PR #431, aucune fusion. Les captures sont des scènes construites dans des profils QA isolés ; la traversée continue sur cette source est lancée séparément et n’est pas encore déclarée terminée.

## Résultat

Patiente adulte distincte du frère ; natte dégagée, appui de tête ajusté, tisane déjà préparée au chevet. Sika contourne le lit et les témoins depuis sa position réelle, s’agenouille, pose les deux mains, accompagne l’ouverture des yeux et retire ses mains avant de pivoter puis de se relever. La sœur reste couchée, un bras légèrement replié ; son repos persiste au rechargement. Le frère passe de l’inquiétude au soulagement. Le retour par le nord déclenche un pas de recul de Tano seulement s’il occupe l’appui prévu. Si aucun chemin sûr n’existe, le récit conserve la description au lieu de traverser un corps.

Le texte canonique, les gains, le compteur et la mémoire de Ndèye sont conservés. La description reste dans l’historique ; elle est lisible en 2D, passage rapide, mouvements réduits et ancienne reprise. Aucun liquide n’est versé dans la bouche d’une personne inconsciente.

## Vérifications réellement exécutées

- **51 tests / 3 247 assertions**, 8 scripts, 170,267 s, tous verts. [Journal brut](tests.log), [source vérifiée](validation-source.json). 14 032 fichiers figés, aucune dérive ; candidats identiques au commit et base vérifiée avant exécution.
- Quatre arrivées × 24 moments : vrais corps, doigts / paumes, coussin, tasse et appuis. Sonde corrigée pour inclure les blendshapes actifs, avec test synthétique des modes relatif / normalisé. Les deux sens des traversées sont contrôlés lorsque les volumes sont voisins.
- Écart paume / surface de tête au contact : environ 6,63 mm à gauche, 4 mm à droite ; cette surface inclut cheveux / bandeau, ce n’est pas une preuve de contact de peau nue des deux mains. Appui de tête à environ 0,594 mm du chevet, sans traversée mesurée.
- Les appuis tenus et la récupération passent le seuil de −3 mm ; la marche n’est pas déclarée parfaite : certaines images d’approche descendent à −6,2 mm.
- Deux captures natives de 645 images, 1170×540 et 960×540 ; variante nord de 667 images. Dummy, minimisées dès création, aucune sauvegarde personnelle. Compteur 3, Ndèye +3 dans cette variante construite où la sœur est soignée en dernier, retour au contrôle confirmé.
- [Film silencieux](soin-soeur-954c.mp4), 26,875 s, 24 images/s enregistrées. Revue échantillonnée : 0–2,5 s à 2 images/s, puis 3–25 s toutes les 2 s, complétée par les images critiques du contact et de la récupération. Cela ne démontre ni une fluidité humaine perçue ni un résultat sur téléphone.

## Critique et corrections rejetées

Le grand coussin initial traversait la robe ; il a été remplacé par un chevet plus petit. La première transition de redressement traversait la tête entre deux poses pourtant correctes : pivot et remontée ont été séparés. Le repos animé déplaçait la main droite de plusieurs centimètres : il est stabilisé pendant le contact. Un ancien détour pouvait finir dans Tano : le vrai témoin est désormais pris en compte et le départ nord libère l’appui.

Les cheveux de Sika dominent encore le plan de soin ; le visage de la patiente et son réveil restent peu expressifs à cette échelle. La tasse est volontairement simple et la marche garde des appuis perfectibles. Les marqueurs d’interaction restent visibles au fond. Ce lot ne justifie aucune note de 18/20.

Fermeture : grand format en mode verbeux sans erreur de script ni fuite signalée, avec avertissements de conversion RGB8 vers RGBA8. Format étroit : 4 objets / 1 ressource encore utilisés. Variante nord : 34 objets / 12 ressources encore utilisés. Ces anomalies restent à attribuer au jeu ou au conducteur ; un code de sortie 0 ne les efface pas. Journaux joints sans les présenter comme des tests propres.

Suite : finir le contrôle continu C4 et l’attribution de ces avertissements, puis incarner le tissu et le départ d’Aya au tombeau en conservant son identité et le mystère du nom de la pèlerine. Continuer ensuite les chapitres par gravité des défauts visibles, pas par volume d’animations ajouté.
