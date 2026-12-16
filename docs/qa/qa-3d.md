# QA du Trône vacant 3D (16 décembre 2026) : premier passage

Méthode : le jeu 3D lancé dans une vraie fenêtre Godot (1170 × 540, ratio S24), son coupé, sur le Mac. Outils ajoutés dans `tools/qa/` : `qa3d_parcours.gd` (le bot joue un parcours avec capture à chaque lieu, réplique et combat), `qa3d_combat.gd` (un combat 3D joué au **toucher réel** sur PARADE / ESQUIVE, avec décalage choisi), `qa3d_lieux.gd` (visite des 97 lieux, une capture d'arrivée chacun, éclairage propre au lieu), `planche.py` et `planche9.py` (planches de contact pour la relecture).

**Couverture honnête.** Vu et relu : prologue entier (22 captures), chapitre 1 entier (44 captures, combats compris), arrivée dans les 97 lieux, défense au toucher réel. Second passage : parcours bot joués avec 45 captures chacun pour les chapitres 2, 3, 4, 5, 8, 9, 12, 13 et 14, relus par échantillon (4 à 6 planches par chapitre). Les parcours des chapitres 6, 7, 10, 11 et de la fin du 14 sont lancés mais **leurs captures ne sont pas relues**. **Non fait** : lecture complète des dialogues 2 à 14, son et mixage, mesure de fluidité sur téléphone. La QA n'est donc pas exhaustive.

## 1. Bloquant

| # | Constat | État |
|---|---|---|
| B1 | **Parade et esquive au toucher réel en 3D : ça marche** après la PR 305. Mesure (`ch1_eclaireurs_1`, toucher visé +30 ms) : parade parfaite à chaque coup (écart +46 à +51 ms) ; esquive réussie à +40 / +46 ms, à −96 ms (visé −120) ; ratée à −282 ms et sans toucher à +300 ms, comme voulu | Vérifié |
| B2 | **Les lieux des chapitres 5 à 14 sont des volumes neutres lisibles comme tels** : sol plat unicolore avec une bande rouge (camp de l'Aube, camp des Déserteurs, Falaises du vent, mine profonde, plaine du siège, mines de la pente, piste des termitières), pas un bâtiment ni un décor propre ; la même herbe, le même chemin et les mêmes agaves se répètent d'un lieu à l'autre (Itôndo, mangrove, Mbanda, Kossa, piste du limon, vallée des bergers…). Contraire à la règle 10 pour une version jouée | À décider : lots de modelage par chapitre |
| B3 | **Lieux presque noirs au spawn, rien de lisible** : chambre scellée, Cœur du fourneau, grand fourneau, chambre de la foudre, grand grenier, toit de la tour à vent, geôles du palais, tour de Mvondo (le héros seul, des pieds), salle du péage, vannes, toits d'Ekondo, rizières. Une part vient de lieux de nuit sans lumière cuite, une part de l'absence d'éclairage propre ; à trier lieu par lieu avant toute validation sur téléphone | **Cause trouvée et corrigée pour dix salles** (16 déc.) : leur milieu climatique n'était pas déclaré intérieur, le climat de plein air posait la nuit dehors et ignorait l'ambiance de la salle ; test ajouté. Restent les lieux à ciel ouvert de nuit (toit de la tour, grand fourneau, tour de la chaîne, vannes, péage, toits d'Ekondo, île des palétuviers) |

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

## 2 bis. Constats des chapitres 2 à 14 (second passage)

| # | Constat | Chapitres |
|---|---|---|
| N1 | **Brouillard qui efface le combat** : Sika et les ennemis (chiens sauvages) noyés dans le blanc, plaques seules lisibles | 3, 4, 9 | 
| N1b | Correctif : brouillard à 40 % pendant un combat sur place (`COMBAT_FOG_SHARE`, test). À juger à l'œil sur téléphone | |
| N2 | **Personnages en silhouette noire** (compagnons et figurants : Tidiane, Alma, élèves, villageois) : au premier affichage, ou à contre-jour au soir/crépuscule, dans le Cercle des rois, les Portes des Veilleuses (ch12), le Grand Fleuve (ch9), la plaine du siège (ch14). Probable chargement tardif des textures ou peau noire sans lumière de remplissage | 2, 9, 12, 14 |
| N3 | **Volumes bleus (capsules) en guise de PNJ** dans Kossa : quatre pilules bleues sur le chemin | 4 |
| N4 | **Plaine du siège (ch14), camp de l'Aube, Falaises du vent** : désert de sable plat uniforme, quelques cases ; très en dessous du reste | 12, 14 |
| N5 | **Geôles du palais** : murs de planches brunes et sol d'herbe verte (texture de sol incohérente), combat très sombre | 12 |
| N6 | **Caméra de combat bouchée par le décor** : un brasero géant et surexposé couvre la moitié gauche de l'écran (salle du trône, ch13) ; compagnons coupés par le bord (ch5) | 5, 13 |
| N7 | **Triangle noir parasite** dans l'angle haut gauche d'un combat du Grand Fleuve ; **grosses bulles translucides** (gouttes) devant la caméra | 9 |
| N8 | Entrée dans le Bassin de la Source (ch4) : image presque noire avec le héros à peine visible, plusieurs secondes | 4 |
| N9 | Combat joué en nuit rouge sombre (camp rebelle, Couvert, ch8) : lisible mais la Pénombre écrase les corps | 8 |

Rendus corrects : combats du ch1, ch2 (Cour d'armes, Cercle des rois), ch8 (Forêt des Racines), ch13 salle du trône, dialogues en gros plan de Sika et de Kamé adulte, barre d'ordre, fiches d'équipe.

## 3. Cohérence du récit (prologue et chapitre 1)

- Le prologue s'enchaîne sans rupture : appartements, grande cour, salle du trône, couloir des servantes, jardins, forêt du fleuve, portes des Veilleuses, sentier des Brumes. Les lieux, répliques et combats observés collent au scénario.
- **À trancher par Kevin** : dans le combat des jardins, l'allié affiché est « FATOU » (adulte, robe bleue), alors que la scène qui précède montre Alma, enfant, qui lance l'étincelle (`etincelle_alma`). Une petite fille en bleu apparaît près d'un soldat au milieu du combat. À confirmer : qui est Fatou dans le récit, et pourquoi Alma n'est pas la coéquipière.
- Les incohérences relevées en 2D (rapport `qa-2d-ch2-14.md`) restent à rejouer en 3D chapitre par chapitre : non fait ici.

## 4. Ce que le premier passage valide

Visage de Kamé de près (scène du portail des Veilleuses) soigné ; salle du trône, grande cour, couloir des servantes, refuge des maîtres, cour d'armes, école des Monts, chemin des pèlerins, Cercle des rois et îles basses sont les lieux les plus aboutis. Combats : barre d'ordre des tours, fiches d'équipe, effets d'impact lisibles.

## 5. Suite proposée

1. Relire les captures des chapitres 6, 7, 10, 11, 14 (palais) et les dialogues (`tools/qa/qa3d_chaines.sh chapitreN…` puis `planche.py`).
2. Trier B3 lieu par lieu (lumière cuite, braseros) ; recaler les plans d'arrivée (M2).
3. Décision de Kevin sur B2 : chantier de modelage des lieux des chapitres 5 à 14 (le plus gros écart avec « le jeu que tout le monde veut »).


## 6. Relecture des chapitres 6, 7, 10, 11 et du palais (16 décembre)

- **Chapitre 7 (Collines de fer)** : combat dans le ravin lisible, mais deux alliés (Tidiane, Nafi) en **silhouettes noires** à contre-jour pendant la défense ; ennemis très loin au fond du cadre.
- **Chapitre 10 (Hautes Terres)** : sol presque noir, **piliers bruns en volumes neutres posés devant la caméra** (deux plans sur quatre masqués) ; le ciel violet est beau mais le sol ne le reçoit pas.
- **Chapitre 11 (le gué)** : combat au crépuscule, sol très sombre, le décor se lit mal ; Kamé et deux alliés bien éclairés.
- **Palais (chapitre 14)** : le plus abouti (colonnes, tapis, rayon de lumière), mais la **caméra de combat passe derrière une colonne** (plan 023 : un fût plein cadre) et le brasero masque Essomba ; un allié en silhouette noire.
- À faire : caméra de combat à l'abri des colonnes et braseros (aujourd'hui seuls les murs en corps statique comptent), éclairage de remplissage des alliés à contre-jour, sol des lieux de nuit à ciel ouvert.

## 7. Second lot de correctifs (16 décembre)

- **Silhouettes noires en combat** : le remplissage des personnages (0,25 d'énergie, 9 m de portée) ne portait pas jusqu'aux alliés du fond de scène ; la caméra de combat l'élargit (`remplissage.combat`, 0,55 et 18 m), test ajouté.
- **Caméra d'arrivée « collée au sol » (M2)** : **non reproduite** à l'arrivée dans les appartements de l'Aube, le couloir des servantes, la forêt du fleuve et la colonne du puits (héros dans le cadre ; le bras de caméra se raccourcit seulement devant un mur proche). Le constat venait sans doute d'une capture prise pendant un glissement de caméra du parcours du bot. À revérifier sur téléphone.
- **Lieux de nuit à ciel ouvert** (toit de la tour, toits d'Ekondo, grand fourneau, péage de la pointe, vannes, tour de la chaîne) : lisibles mais très sombres, surtout dos aux torches ; ce sont des volumes neutres à repeindre, le réglage de la nuit reste un choix de direction artistique.
- **Colonne du puits** : les « carrés blancs » sont les traits de pluie, durs sur l'eau ; à adoucir avec la peinture du lieu.
- **Pas traité** : triangle noir et grosses bulles du Grand Fleuve en combat (N7, non reproduits hors parcours), piliers bruns du chapitre 10 devant la caméra (volumes neutres).
