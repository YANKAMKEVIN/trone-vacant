# QA du Trône vacant 3D (16 décembre 2026) : premier passage

Méthode : le jeu 3D lancé dans une vraie fenêtre Godot (1170 × 540, ratio S24), son coupé, sur le Mac. Outils ajoutés dans `tools/qa/` : `qa3d_parcours.gd` (le bot joue un parcours avec capture à chaque lieu, réplique et combat), `qa3d_combat.gd` (un combat 3D joué au **toucher réel** sur PARADE / ESQUIVE, avec décalage choisi), `qa3d_lieux.gd` (visite des 97 lieux, une capture d'arrivée chacun, éclairage propre au lieu), `planche.py` et `planche9.py` (planches de contact pour la relecture).

**Couverture honnête.** Vu et relu : prologue entier (22 captures), chapitre 1 entier (44 captures, combats compris), arrivée dans les 97 lieux, défense au toucher réel. **Non fait dans ce passage** : parcours joué des chapitres 2 à 14 (seule l'arrivée de chaque lieu est vue, pas les scènes), relecture des dialogues du récit 2 à 14, son et mixage, mesure de fluidité sur téléphone, visages vus de près hors prologue/ch1. Ce rapport est donc un premier passage, pas la QA exhaustive demandée.

## 1. Bloquant

| # | Constat | État |
|---|---|---|
| B1 | **Parade et esquive au toucher réel en 3D : ça marche** après la PR 305. Mesure (`ch1_eclaireurs_1`, toucher visé +30 ms) : parade parfaite à chaque coup (écart +46 à +51 ms) ; esquive réussie à +40 / +46 ms, à −96 ms (visé −120) ; ratée à −282 ms et sans toucher à +300 ms, comme voulu | Vérifié |
| B2 | **Les lieux des chapitres 5 à 14 sont des volumes neutres lisibles comme tels** : sol plat unicolore avec une bande rouge (camp de l'Aube, camp des Déserteurs, Falaises du vent, mine profonde, plaine du siège, mines de la pente, piste des termitières), pas un bâtiment ni un décor propre ; la même herbe, le même chemin et les mêmes agaves se répètent d'un lieu à l'autre (Itôndo, mangrove, Mbanda, Kossa, piste du limon, vallée des bergers…). Contraire à la règle 10 pour une version jouée | À décider : lots de modelage par chapitre |
| B3 | **Lieux presque noirs au spawn, rien de lisible** : chambre scellée, Cœur du fourneau, grand fourneau, chambre de la foudre, grand grenier, toit de la tour à vent, geôles du palais, tour de Mvondo (le héros seul, des pieds), salle du péage, vannes, toits d'Ekondo, rizières. Une part vient de lieux de nuit sans lumière cuite, une part de l'absence d'éclairage propre ; à trier lieu par lieu avant toute validation sur téléphone | À corriger lieu par lieu |

## 2. Majeur

| # | Constat | État |
|---|---|---|
| M1 | **Textes d'exploration collés sur le combat** : la réplique en marchant (« Tidiane Pas un bruit… ») et la bannière OBJECTIF restaient affichées pendant les combats sur place (forêt des Brumes). La 2D les rangeait déjà | **Corrigé** (`EncounterField._set_story_texts`, test `test_walking_texts_leave_the_screen_when_a_fight_starts`) |
| M2 | **Caméra d'arrivée collée au sol** dans plusieurs lieux (premier plan : tapis des appartements de l'Aube et sentier des Brumes dans le prologue/ch1, forêt du fleuve, couloir des servantes, colonne du puits) : l'écran d'arrivée montre un mètre carré de sol et le héros n'est pas dans le champ | À vérifier sur téléphone, plan d'arrivée à recaler |
| M3 | **Brouillard blanc total** : grand puits et chenal des roseaux (le héros devient une silhouette pâle dans le blanc). Soit voulu (brume), soit exposition à revoir | À décider |
| M4 | **Colonne du grand puits : carrés blancs** autour du héros (particules sans image, ou volumes provisoires), sous une pluie verticale | À enquêter |
| M5 | **Plaques de nom des ennemis loin au-dessus des corps** et en escalier en combat (jardins du prologue, forêt du ch1), comme en 2D (M5 du rapport 2D) | Reporté |
| M6 | **Défense : la fenêtre PARADE/ESQUIVE ne montre pas l'attaquant** à l'annonce dans certains cadrages (le rang gauche est caché derrière Kamé au début de la défense) ; le libellé « COUP · ATTENDEZ L'IMPACT » reste après la parade réussie, sans « PARÉ / PARFAIT » visible sur la capture prise à l'impact | À regarder à l'œil sur téléphone |
| M7 | **Allié absent du terrain** : en combat de la forêt (ch1) Tidiane est dans le bandeau d'équipe mais pas visible dans le cadre à plusieurs instants | À vérifier |

## 3. Cohérence du récit (prologue et chapitre 1)

- Le prologue s'enchaîne sans rupture : appartements, grande cour, salle du trône, couloir des servantes, jardins, forêt du fleuve, portes des Veilleuses, sentier des Brumes. Les lieux, répliques et combats observés collent au scénario.
- **À trancher par Kevin** : dans le combat des jardins, l'allié affiché est « FATOU » (adulte, robe bleue), alors que la scène qui précède montre Alma, enfant, qui lance l'étincelle (`etincelle_alma`). Une petite fille en bleu apparaît près d'un soldat au milieu du combat. À confirmer : qui est Fatou dans le récit, et pourquoi Alma n'est pas la coéquipière.
- Les incohérences relevées en 2D (rapport `qa-2d-ch2-14.md`) restent à rejouer en 3D chapitre par chapitre : non fait ici.

## 4. Ce que le premier passage valide

Visage de Kamé de près (scène du portail des Veilleuses) soigné ; salle du trône, grande cour, couloir des servantes, refuge des maîtres, cour d'armes, école des Monts, chemin des pèlerins, Cercle des rois et îles basses sont les lieux les plus aboutis. Combats : barre d'ordre des tours, fiches d'équipe, effets d'impact lisibles.

## 5. Suite proposée

1. Jouer chaque chapitre 2 à 14 (`tools/qa/qa3d_parcours.gd --bot=chapitreN --depart=chapitreN`) et relire les dialogues.
2. Trier B3 lieu par lieu (lumière cuite, braseros) ; recaler les plans d'arrivée (M2).
3. Décision de Kevin sur B2 : chantier de modelage des lieux des chapitres 5 à 14 (le plus gros écart avec « le jeu que tout le monde veut »).
