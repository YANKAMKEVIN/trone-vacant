# Soin de l'enfant d'Ekok

`ch8_03_soir` conserve ses textes et ses conséquences. Après la demande de la mère, la prise régionale `ekok_soin_enfant` montre Sika se tourner, contourner les corps présents, se baisser, poser les mains au front, laisser paraître une lueur puis retirer les doigts et se relever. La réplique « … J'ai soif. » retrouve le vrai panneau sur un cadre réunissant l'enfant, Sika et sa mère.

## Contrat de scène

- Actif uniquement dans `foret_region`. La 2D et l'ancien lieu `ekok` conservent leur texte. La didascalie vue reste dans l'historique et est montrée si le geste est passé ou les mouvements réduits activés.
- Aucun double : enfant `enfant_ekok` / corps `enfant_bleu`, mère régionale / corps `guerisseuse`, Sika jouée. Orientations de départ tournées vers l'échange ; identités et proportions inchangées.
- La trajectoire contourne la petite zone de l'enfant et le corps de la mère. La durée s'adapte au vrai départ avec le système existant, pic de marche 1,4 m/s. Un trajet indisponible conserve le départ et la didascalie.
- Baisse du bassin par les jambes et appuis de surface, buste modérément incliné. Les deux mains se présentent au-dessus du front avant de descendre ; elles remontent et se dégagent avant le relâchement du contact. Aucun étirement des bras ni déplacement du patient pour rapprocher les cibles.
- Repères liés à la vraie tête ; tête stabilisée pendant le contact, regard vers Sika au retour. Paume gauche proche du front et appui léger des doigts droits, pas une pression pleine paume revendiquée des deux côtés. Les tests mesurent la peau affichée et les arêtes des deux mains, pas seulement les poignets ou l'IK.
- La Source utilise le système de soin existant : lueur locale de 0,08, deux petits filaments, extinction au retrait. Aucun nouvel asset. Compagnons déjà présents attentifs sans recrutement. Coumba recule seulement si elle occupe la zone de caméra ; les témoins restent tenus jusqu’à la fin des répliques, puis sont rendus aux systèmes ordinaires.

## Reprises et effets

Le contexte `ch8_03_soir` rétablit le tableau final pour les anciennes reprises placées après le geste ; la didascalie canonique reste lisible et la prise n'est pas rejouée. Une nouvelle sauvegarde restaure aussi le repère du plan de l'enfant sans doubler les effets. La province, la notification, le foyer et le passage à `ch8.etape=couvert`, pas 4, restent aux étapes d'origine après les répliques.

`tests/integration/test_ekok_care.gd` vérifie passage normal, saut, mouvements réduits, 2D, anciennes / nouvelles reprises, quatre arrivées, attente réelle de quatre secondes avant le soin, dégagement des deux caméras, libération des témoins, vitesse bornée, appuis, contacts de peau et absence de traversée avec la tête ou l'autre main pendant le cycle échantillonné. Ces contrôles ne remplacent pas la revue des captures natives et de la scène dans le parcours continu.
