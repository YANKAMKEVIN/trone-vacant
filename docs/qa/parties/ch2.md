# QA chapitre 2 (Monts Voilés) : relecture des captures du parcours automatique

Source : `build/qa/ch2/` (117 PNG 1170x540). Environ 45 images ouvertes, plus tri de toutes les autres par poids de fichier (les images de 1 à 4 Ko sont des écrans noirs ou bleu nuit unis, sans contenu).

Limite majeure de ce lot : **aucune boîte de dialogue, aucun buste, aucun nom de locuteur n'apparaît sur les 117 captures.** Les « replique » sont des bandeaux d'objet/objectif, des fondus ou des écrans noirs. Tout le volet « dialogues » (bustes, regard, Kamé à gauche, boîte qui masque la scène) est donc **non vérifié : à vérifier** avec un autre jeu de captures.

## Bloquant

Aucun constat bloquant : les lieux et les combats vus sont lisibles et jouables.

## Majeur

1. **Dialogues jamais capturés (couverture)** : 001 à 117, aucune capture de dialogue réel (ex. 046 : Kamé devant le forgeron à la Forge du sommet, bandes noires de cinématique, mais ni texte ni buste ; 113 à 116 : Kamé seul à la Passe basse, bandes noires, pas de texte). Soit le bot capture avant l'apparition de la boîte, soit la boîte ne s'affiche pas. À vérifier : réglage du délai de capture dans `tools/bot2d.sh` / `data/deux_d/bot/`.
2. **Combat : bouton PARADE et ESQUIVE par-dessus l'ennemi de droite** (100_combat) : PARADE (cercle en bas à droite, x≈1070) masque les jambes du Chasseur archer, et son nom (« Chasseur archer », x≈1045-1160) est collé au bord droit de l'écran, à moitié sur le totem. Fichier probable : mise en page des ennemis de la rencontre de la Passe basse (`data/deux_d/` rencontres / positions de combat) ou position des boutons du combat actif.
3. **Combat de la Passe basse : camp entassé** (088, 093, 099, 100) : trois ennemis (Tchami/Poseur de pièges, Porteur de bouclier, Chasseur archer) empilés à droite, corps qui se chevauchent (le Poseur de pièges est devant le Porteur), plaques de nom serrées sur deux lignes qui se touchent (093 : « Poseur de pièges » collé à « Porteur de bouclier »). Même constat côté alliés : quatre personnages serrés dans la tente à gauche, Éla presque cachée derrière Tidiane et l'Élève aîné. À ouvrir : positions des camps dans le fond de combat de la Passe basse.
4. **Combat : noms et plaques flottant loin des corps** (032, 033 contre Ramata) : la plaque « Ramata » est à ~180 px au-dessus d'elle (032 : plaque en y≈148, corps en y≈250-420) et se déplace d'une capture à l'autre (x≈580 puis x≈900). À vérifier : ancrage de la plaque sur la tête de l'ennemi.
5. **Premier combat (Sentier des brumes) : ennemi minuscule** (003_combat) : le loup/chien roux fait ~70 px de haut contre ~190 px pour Kamé, au bord droit, noyé dans les étincelles de contre-attaque. Lisible mais disproportionné pour une cible principale. Fichier probable : échelle de la planche de l'ennemi dans `data/deux_d/` (faune/bestiaire).

## Mineur

1. **Fond noir de transition d'entrée/sortie de combat capturé en cours de route** (002, 004, 018, 028 à 030, 043 à 044, 047 à 049, 055, 074, 087, 092, 095 à 096, 097, 101 : unis bleu nuit ; 019, 031, 052, 058, 059, 062 (le 062 est un combat net), 074, 075 : masse sombre à bords orangés qui avance sur le décor). C'est vraisemblablement l'effet de rideau de combat, pas un bug, mais il couvre l'ennemi dans 019 (Cour des armes, « PERCÉE » visible mais pas d'adversaire), 031 (Crêtes), 045 (Forge : l'ennemi est un fantôme semi-transparent derrière les sacs). À vérifier : durée du rideau, pas de capture utile du combat sur ces rencontres.
2. **Texte de combat peu lisible** : 003 « PARFAIT ! » partiellement caché sous la frise d'ordre de tour, « CONTRE-ATTAQUE » pâle sur la brume ; 045 deux textes qui se superposent (« PARFAIT ! » et « CONTRE-ATTAQUE » à moitié transparent sur le ciel). 100 : « DÉFENDEZ-VOUS / ENCHAÎNEMENT / COUP » en blanc fin sur ciel clair, contraste faible.
3. **Titres de lieu à faible contraste sur ciel clair** (026 et 027 « LES CRÊTES », 041 à 042 « LA FORGE DU SOMMET » sur herbe dorée) : le titre et le sous-titre « Les Monts Voilés » se confondent avec le fond. Fichier probable : style du titre de lieu (ajouter ombre ou voile).
4. **Figurants coupés par le bord haut** (067, 068, 069 : élèves à moitié sortis du cadre en haut, tête cachée sous le bandeau d'objectif dans 069/072/077 ; le PNJ à gauche passe sous la bannière « OBJECTIF »). Le bandeau d'objectif occupe le haut-centre et masque des personnages. Fichier probable : `data/deux_d/lieux/ecole_monts.json` (positions des figurants) et ancrage du bandeau.
5. **Figurants collés ou alignés** (086, 089, 090) : à la Passe basse, deux figurants (Tidiane, élève aîné) restent derrière la porte, tout petits, sans interaction. Dans la Cour des armes et l'École des Monts, groupes de figurants alignés comme des mannequins (077 : trois PNJ côte à côte). À l'appréciation de Kevin.
6. **Aspect de Kamé qui change d'un lieu à l'autre** : à la Passe basse (086, 113 à 115), Kamé semble porter une tenue plus sombre avec ceinture et pièce de tête différente de celle de l'École/Crêtes (cape grise, tunique violette). Peut être un effet d'angle (planche de dos/trois-quarts). **À vérifier** : planche de marche utilisée à la Passe basse (`assets/deux_d/` planches de Kamé).
7. **Bandeau « Le berger : 1 remède »** (089, 090) : le même bandeau reste affiché sur 5 captures consécutives ; sous le bandeau, le groupe de 7 personnages (Kamé, Tidiane, élèves, bergers) est dispersé. Pas de souci de lisibilité, mais prévoir que le bandeau se ferme plus vite.
8. **Objectif répété** (069 à 077) : « Passer la soirée à l'École, puis parler à Sékou » reste affiché sur toute la séquence ; objectif clair mais Sékou n'est pas identifié à l'écran (quel PNJ ?). À vérifier : pastille/indicateur sur Sékou.
9. **Titre de chapitre/lieu absent en 086/113** (cohérence de transition) : Passe basse vue deux fois (086 puis 113), la seconde avec bandes noires de cinématique et sans la joie des mêmes figurants (Tidiane et l'élève ont disparu à la fin, 113). Cohérent avec le récit si le groupe est parti ; à vérifier.
10. **Décor vivant impossible à juger sur des images fixes** : seuls des indices visibles (brume épaisse au Sentier des brumes, bannières ondulées aux Crêtes et à la Forge, papillons à l'École, fumée de la forge en combat). À vérifier : flammes des torches du premier combat, eau absente des lieux de ce chapitre.

## Ce qui est bien

- **Aucun contour ou liseré blanc** relevé autour des personnages peints, ni en exploration ni en combat (Kamé, Ramata, Tidiane, Éla, Boué, ennemis de la Passe basse).
- **Aucune silhouette bleue neutre** (planche manquante) rencontrée : tous les personnages vus ont leur peinture.
- **Fonds de combat cohérents avec les lieux** : Sentier des brumes (pavés, brume, falaise, escalier à torches), Cour des armes (cercle de sable), Crêtes (nids et mer de nuages), Forge (four, enclume, sacs), Cercle des rois (menhirs runiques), Passe basse (canyon orangé, totem) ; le jour/nuit paraît cohérent.
- **Décors peints superbes et bien ambiancés** : brume, bannières, runes lumineuses, papillons, fumées, joystick et menu discrets.
- **Combats lisibles** : cartes d'équipe (PV/énergie), ordre des tours, états (Ralenti, Piège, Armure brisée), victoire affichée (094) sans recouvrement des personnages ; tailles de Kamé et des alliés cohérentes entre elles.
- **Fiches de chapitre et fondus** propres (écrans noirs unis).
