# C6 — pagaie de Ndèye, source 25d07221

Le geste utilisait des mains vides ; une perche restait rangée à travers le cadre. Une pagaie originale est désormais guidée par les deux paumes réelles, avec une pose de récupération plus basse. Seule la pirogue du chenal perd sa perche statique ; coque, couleurs et trois niveaux de détail sont conservés. Ni arc, ni statistiques, ni texte, choix ou conséquence changés.

## Vérifications finales

**20 tests / 499 assertions, 9,662 s**, trois scripts : contacts, rigidité, eau, vrais triangles de coque, propriétaire de l’accessoire, passage rapide, mouvements réduits et régressions des scènes. Échantillonnage du geste toutes les 0,1 s. 14 048 sources figées sans dérive. Deux lanceurs QA ont ensuite complété le gel : les natifs vérifient **14 050 sources** sans dérive ; les sources de jeu testées sont identiques à `25d07221`. Les UID générés sont livrés avec les scripts.

Deux ouvertures depuis le départ QA C6, **1170×540 / 960×540**, **943 images chacune**, 39,292 s simulées à 24 Hz, sans audio. Conducteur laissant démarrer le récit naturellement, vraie caméra, vrai panneau, rêve et carton non passés. Province ouverte et contrôle rendu. Journaux propres ; profils isolés, fenêtres minimisées dès création, pilote Dummy. Cette prise ciblée ne remplace pas le parcours continu après commit.

Film final examiné à 0/8/16/24/32 s et chaque seconde de 14 à 20 s ; images natives 400/465/660, contrôle étroit à 660 et sortie à 942. La pagaie reste reliée aux mains, sa pale entre dans l’eau pendant les coups et la hampe ne coupe plus la coque dans les contrôles géométriques. La perche rangée ne masque plus Sika ni la prise. La récupération rejoint un repos au-dessus du panneau, puis la rive rend le contrôle avec un seul corps de Ndèye.

2D : témoin 142 propre, 55 sauvegardes relues ; relance après chargement du rig à la demande propre, **56 sauvegardes relues**, 46,496 s réelles / 462,7 simulées. Ce contrôle précède l’ajout des variantes 3D haute/lointaine et la densification des tests ; les données de récit et règles sont identiques. Ne pas en déduire une sauvegarde binaire identique au témoin. Données : 2 131 valides ; taille : 1 933 fichiers ≤400 lignes ; droits : 2 932 assets couverts. Générateur des trois variantes déterministe.

## Essais rejetés et corrections

- Premier repos trop haut / horizontal ; main droite abaissée et doigts resserrés.
- Contrôle rouge de la pale : elle restait presque toujours au-dessus de l’eau ; trajectoire abaissée.
- Contact mains/eau ensuite vert, mais hampe coupant la coque dans le film : poignets déportés au-dessus du bord, contrôle ajouté sur les triangles réels.
- Premier conducteur interrompait une scène asynchrone puis la relançait. Son minutage masquait une partie du geste : films V3–V5 exclus comme preuve temporelle ; conducteur naturel utilisé depuis V6.
- Première variante de coque sans LOD lointain : erreur de ressource détectée, essais V9–V10 de tests rejetés. Trois variantes désormais importées et contrôlées.
- 2D headless : progression réussie mais 154 erreurs de matériau ; résultat refusé pour validation de rendu. Premier natif : progression réussie, 26 objets / 10 ressources signalés à la fermeture. Témoin natif propre ; après chargement du rig à la demande, relance propre. L’alerte n’est pas reproduite, sa cause complète n’est pas démontrée.

## Critique restante

Le contact est plus lisible, sans constituer une animation de pagayage définitive. La coque reste stylisée et rigide, sans déplacement dynamique ni sillage. Doigts, regard et matière du bois peuvent être affinés. La première réplique décrit encore le collier sans que sa dissimulation soit clairement jouée : ne pas masquer ce texte tant que le geste entier n’existe pas. Les surfaces d’eau et la cadence fixe ne prouvent pas la fluidité réelle sur téléphone. Aucun 18/20 automatique.

Suite : parcours continu depuis la vraie sauvegarde QA C5 sur le commit livré, puis soin de Mbanda (patient, mains, linge, témoins, caméra) et défauts prioritaires du [témoin C6](../reprise18-continuite-142-c6/REVUE.md).
