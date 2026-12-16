# QA du Trône vacant 2D : rapport unique, prologue et chapitres 1 à 14 (16 décembre 2026)

Un seul document : synthèse transversale (section 1), puis une section par chapitre (section 2). Exigence de Kevin : relever **toutes** les incohérences, aussi fines sur l'interface et l'expérience que sur le récit, au niveau du jeu que tout le monde veut avoir. Chaque constat porte son état (corrigé, à corriger, décision de Kevin).

**Couverture réelle, sans maquillage**
- Prologue : **pas de passage propre dans ce rapport** (traité par le fil de la PR 304, retours de jeu). Rien n'a été fusionné ici pour lui.
- Chapitre 1 : relecture du code et des données seulement, **rien joué à l'écran**. Le chapitre 1 est à rejouer à la main.
- Chapitres 2 à 11 et 14 (plaine, brèche) : jeu 2D lancé pour de vrai, captures relues.
- Chapitres 12, 13 et fin du 14 (conseil, palais, duel, fins) : **n'existent pas en 2D**, donc non jouables et non vérifiables. C'est un constat **bloquant** (B2).

## 1. Synthèse transversale

Méthode : le jeu 2D lancé pour de vrai dans Godot (fenêtre 1170 × 540, ratio S24), pas seulement les bots de parcours. Outils ajoutés : `tools/qa/qa_parcours.gd` (le bot joue un parcours, capture à chaque lieu, combat et boîte de dialogue), `tools/qa/qa_combat_2d.gd` (un combat 2D joué au **toucher réel**, avec défense au doigt à un décalage choisi), `tools/qa/qa_chaines.sh`. Captures relues par chapitre : rapports détaillés dans `docs/qa/parties/chN.md` (une cinquantaine d'images relues par chapitre ; les captures sont dans `build/qa/`, non versionnées).

Limites : les combats des parcours sont joués par l'IA (la défense est vérifiée à part, ci-dessous) ; les boîtes de dialogue passent trop vite sous le bot, elles sont vérifiées par données et par `capture_dialogue_2d` ; un parcours s'arrête à 110 captures ou 25 minutes, certains chapitres ne sont donc vus qu'en partie (ch7, ch9, ch10). Les masques bleu nuit à liseré orange vus dans les captures sont le rideau d'encre des combats saisi en transition : ce n'est pas un défaut.

### 1. Bloquant

| # | Constat | Détail | État |
|---|---|---|---|
| B1 | **PARADE et ESQUIVE impossibles au toucher** (tous chapitres, 2D et 3D) | `DefenseWindow` restait à 0 × 0 sous la `CanvasLayer` du combat : aucun toucher ne lui arrivait. Explique « Kevin n'a jamais réussi la parade ni l'esquive ». Les tests appelaient `_gui_input` à la main. Fichier : `game/battle/defense_window.gd` | **Corrigé, PR 305 fusionnée** (test `test_window_under_canvas_layer_covers_the_screen`) |
| B2 | **Chapitres 12 et 13 et fin du 14 absents en 2D** | Aucun lieu peint ni bot pour le camp de l'Aube, la chambre scellée, le conseil, le palais, le duel et les fins (`data/deux_d/lieux`, `data/deux_d/bot`). Un voyage vers ces lieux s'arrête | Hors périmètre de correction, voir « Décisions » |
| B3 | Ennemis ou boss sans planche en combat (rectangle ou poteau bleu neutre) | Colosse de fer (ch7, chambre de la foudre), nuée de moustiques (ch9), essaim de fourmis rouges et épileuse (ch8). Règle 10 : pas de provisoire dans une version jouée | À peindre (liste connue de `etat-projet.md`) |

### 2. Majeur

| # | Constat | Chapitres | Fichier / piste | État |
|---|---|---|---|---|
| M1 | **Aucun visage de dialogue** pour Sika (≈230 répliques), Ndèye, Nanga, Mère Aya, Nafi, Abena, Tamo, Yandé, Ahou, Owona, Coumba, Assiatou… : la boîte reste seule, sans buste (vérifié par `capture_dialogue_2d`). Répliques sans buste par chapitre : ch2 25/85, ch3 85/85, ch4 102/102, ch5 80/112, ch6 112/112, ch7 56/93, ch8 114/114, ch9 65/96, ch10 112/113, ch11 26/43, ch12 116/163, ch13 36/63, ch14 48/115 | 2 à 14 | `data/deux_d/portraits.json` | Peinture à faire, décision de Kevin |
| M2 | **PARADE/ESQUIVE masquent l'ennemi du rang de droite**, sa plaque est collée au bord | tous les combats | `game/deux_d/battle_stage_2d.gd` | **Corrigé** : le rang de droite reste sous 70 % de la demi-largeur (`UI_RIGHT_SHARE`), test `test_enemies_stay_clear_of_defense_buttons` |
| M3 | Silhouettes bleues neutres de PNJ (planches de marche manquantes) : Kossa, Kélenga, Falaises du vent, Mbanda, Cour des novices, pont de la Gorge, Chemin des pèlerins | 3 à 6 | `data/deux_d/figures.json` | Décision de Kevin du 15/12 (silhouette jusqu'au modèle 3D) ; contraire à la règle 10, à rappeler |
| M15 | **Planches 2D manquantes ou incomplètes (chapitres 12 à 14)** : Ebongué, Ngono, Issa et la fille de la sage-femme n'ont aucune planche (Ebongué et Ngono sont masqués dans l'antichambre en attendant) ; Essomba, Awa, Koffi et Yao n'ont qu'une pose fixe, sans marche (signalé par le fil des chapitres 12 à 14, PR 316) | 12 à 14 | `data/deux_d/figures.json` | À peindre, lots 3 et 7 du plan |
| M16 | **Prologue, scène 8 (combat des jardins) : l'« Étincelle d'Alma » au 2e tour** (retour de Kevin du 16/12 : Alma ne sait pas encore utiliser les éclairs au prologue, elle l'apprend plus tard). Les données la présentent comme un premier éclat involontaire (« C'est sorti de mes mains, tout seul »), mais l'effet de combat (paralysie, éclair, réplique « Laissez-le ! » avant le coup) peut se lire comme un sort maîtrisé. Règle précisée par Kevin : Alma ne maîtrise aucun éclair volontaire avant d'arriver chez les Veilleuses de la Source (chapitre 3). À vérifier partout : `combattants.json` donne déjà `foudre` à Alma (équipe des rencontres d'essai avec Alma), alors que `docs/tech/chapitre3.md` dit que la Foudre de Sika reste fermée jusqu'au chapitre 11 (contradiction possible avec la règle). À préciser avec Kevin : garder l'éclat involontaire (retirer l'incantation et l'éclair visé, réplique de peur) ou le remplacer par autre chose | prologue | `data/battle/rencontres.json` (`prologue_jardins`, `script`), `data/recit/scenes/prologue_08.json` | Décision de Kevin |
| M4 | Ennemis humains tous au même corps rouge (« archer » à la lance), collecteurs du clan identiques | 8, 9, 10 | `data/deux_d/figures.json` | Peinture / variantes à décider |
| M5 | Ennemis en file, clonés (même sprite, même pose), parfois superposés ; plaques de nom en escalier très au-dessus des corps | 5 à 10 | `game/battle/battle_hud.gd`, `PlateLayout` | Reporté, à regarder avec un nouvel agencement |
| M6 | Héros d'exploration minuscule, grisé ou translucide, tenue différente de celle du combat (Sika) | 3, 4 | `data/deux_d/figures.json` | À vérifier sur téléphone |
| M7 | La crue du ch9 ne se voit pas (« la crue monte » mais gué sec) ; la Pénombre du ch8 n'a aucun marquage visuel (combats en plein jour) | 8, 9 | `data/deux_d/ambiances`, lumière | À décider |
| M8 | Taches noires opaques sur Mbéhla, Ekok (séchoir), camp rebelle : testé, ni `feu` ni `souffles` n'en sont la cause ; peut être une porte sombre peinte | 8, 10 | `assets/deux_d/lieux/mbehla/fond.webp` | À vérifier à l'œil sur téléphone |
| M9 | Zones rouges ou orange translucides sur le décor : ce sont les cônes de vision des postes (« regard en éventail BRAISE », voulu, `docs/tech/deux_d.md`). Non fiables à lire sur un décor clair ; à juger sur téléphone | 3 à 10 | `game/deux_d/guard_posts_2d.gd` | Voulu, pas un défaut |
| M10 | Mine profonde : grands vides noirs de chaque côté de l'échelle : ce sont les gouffres peints (vérifié sur la capture), pas des bandes de cadre | 7 | `assets/deux_d/lieux/mine_profonde/fond.webp` | Pas un défaut |
| M11 | Neige à l'intérieur de la Tour de Mvondo ; Sentier peint de nuit alors que le retour du ch2 est au matin ; Campement des sauniers de jour alors que le récit est de nuit ; rizières de jour puis combat de nuit | 2, 6, 9, 10 | lieux concernés | À corriger (version « matin » déjà au plan) |

| M12 | **Armée du ch14 (ArmyLayer)** : deux blocs pleins par couloir sans icône, chiffre ni légende ; aucun objectif, compteur de tours ni bouton Valider visible ; cadre mal centré recouvrant le titre du lieu (« LA PLAINE » en double) ; ordre actif signalé par un seul liseré vert. Les boutons AVANCER / TENIR / CHARGER / SOUTENIR sont corrects | 14 | `game/deux_d/` (ArmyLayer), `docs/tech/chapitre14.md` | À corriger (lot 3) |
| M13 | Disque noir parasite (projectiles) et pointes noires au sol en combat ; allié coupé par un bord vertical (ch11) ; « archère du sanctuaire » en silhouette bleue (ch11, à ajouter à B3) | 9, 11, 14 | planches de projectiles, `data/deux_d/figures.json` | À vérifier / corriger |

| M14 | **Personnages minuscules face au décor, dans beaucoup de lieux** (retour de jeu de Kevin du 16/12, déjà vu dans les chapitres 3 et 4 : Sika de 25 à 35 px à la Gorge et au Chemin des pèlerins, héros de 70 à 85 px sur 540 px d'écran) | tous | taille à l'écran = `hauteur_m` (`data/deux_d/figures.json`) × `echelle.x` de la carte (`data/deux_d/lieux/<lieu>.json`) | À corriger : mesurer la hauteur à l'écran du héros dans chaque lieu sur capture, fixer une cible (part de la hauteur d'écran) et ajuster `echelle` ou le zoom de caméra par lieu ; test qui échoue sous le seuil |

### 3. Mineur

Textes de combat pâles ou superposés (« VICTOIRE », « PERCÉE », « DÉFENDEZ-VOUS »), titres de lieu peu lisibles sur ciel clair, figurants coupés par le haut ou masqués par le bandeau d'objectif (École des Monts), personnages d'exploration très petits sur écran de 540 px et en file indienne, bouton PRENDRE quasi invisible (ch5), lieux presque vides (Mbanda, Grand Puits), étiquettes « NALÉ » / « FATOU » sans corps (ch3), disque noir parasite sur certains projectiles (fronde de Ndèye), PV de Yandé incohérents d'un combat à l'autre (ch8), didascalie attribuée au buste de Kamé (ch9, « (Au campement de… »), monolithe de la Pierre du serment hors écran à l'arrivée (ch10, à vérifier).

### 4. Défense : parade et esquive jouées au toucher réel

Mesure avec `qa_combat_2d.gd`, combat `ch2_loups`, machine non chargée :

- Avant correctif : 100 % des touchers perdus (résultat « raté », aucun toucher reçu).
- Après : un toucher visé sur la fermeture du cercle (+30 ms après l'impact prévu) donne une **parade parfaite** à chaque coup (écart mesuré +46 à +54 ms de l'impact réel) ; l'esquive passe de −200 à 0 ms.
- Fenêtres actuelles (`data/battle/defense.json`) : esquive ±160 ms, parade ±100 ms, parade parfaite ±45 ms, toutes décalées de +30 ms de latence. La parfaite demande donc un toucher entre −15 et +75 ms de l'impact réel : serrée pour un doigt, à juger sur téléphone ; les modes Large / Très large existent.
- Retours : « PARÉ », « ESQUIVÉ », « PARFAIT ! » et ralenti s'affichent bien ; « Trop tôt / trop tard » seulement si un toucher a eu lieu.
- Aucune annonce sonore mesurée ici (son coupé).

### 5. Décisions de Kevin (16 décembre)

1. **Visages de dialogue** (M1) : à peindre sur Higgsfield, « voie sûre » : on rend d'abord les têtes de référence 3D de Sika, Ndèye, Nanga, Mère Aya, Nafi, Abena, Tamo et Yandé, puis on les envoie à Higgsfield.
2. **Silhouettes bleues** (M3, B3) : à peindre maintenant (après les visages), plus de provisoire dans la version jouée.
3. **Chapitres 12, 13 et fin du 14 en 2D** (B2) : après les corrections de cette QA, en jalon à part.
4. **Parade parfaite ±45 ms** : valeur gardée par défaut [D], à juger par Kevin sur téléphone.

### 6. Prochaines corrections

Déjà faites : B1, M2. Lot 3 : lisibilité de l'armée (M12). Prévues par lots : alignement des plaques (M5), puis jour/nuit des lieux de M11. M9 et M10 vérifiés : voulus. Chaque correction apporte son test (règle 3) et ses traductions (règle 14).

## 2. Chapitre par chapitre

### Prologue

Non couvert ici : voir la PR 304 (« Corriger la 2D d'après les retours de jeu »). À rejouer à la main dans la même grille que les autres chapitres.

### Chapitre 1 (École des Monts, sentier, Cercle des Rois, forêt) : relecture code et données

Source : QA profonde du chapitre 1 (relecture du code et des données ; **rien joué à l'écran**). Aucun point bloquant technique ; objectifs périmés, PNJ mal placés, moments où le joueur ne sait pas quoi faire.

#### Cohérence

| # | Gravité | Constat | Correctif proposé |
|---|---|---|---|
| 1 | Gênant | Tidiane crie « Kamé ! Reviens ! » mais n'est pas sur scène à l'École (`ch1_04_depart`). | Acteur Tidiane près du sentier pendant `desobeir`. |
| 2 | Gênant | Sékou apparaît en double sur la falaise après le chapitre 1, car `ch1.etape` reste à `fin`. | Condition `ch1.etape=saut` seulement. |
| 3 | Gênant | Sékou est au Refuge alors qu'il parle dans la cour : condition `!ch1.etape=cour` presque toujours vraie. | Condition `foyer` ou `lance`. |
| 4 | Gênant | Objectifs périmés (« Monter le Sentier », « Chasser les éclaireurs », « Balayer le Cercle », « Tenir jusqu'à l'aube ») restent affichés ; foyer, lance et cour n'en ont aucun. | Un objectif par étape, effacé en fin de scène. |
| 5 | Gênant | Le marchand parle de « Tambour Noir », nom défini nulle part (le reste dit Essomba ou la Lance). | Écrire « Essomba », ou fixer le surnom avec Kevin. |
| 6 | Mineur | Tidiane dit « Tu m'as couvert. Tout le long. » et gagne +5 d'Allégeance même si Kamé a évité les éclaireurs. | Conditionner à leur défaite, sinon réplique neutre. |
| 7 | Mineur | « Demain, tu balaieras » : saut de temps vers le Cercle puis retour « soir » sans carton. | Carton « Le lendemain. ». |
| 8 | Mineur | La forêt de nuit passe à l'École du matin sans transition après le léopard. | Fondu ou carton d'aube. |
| 9 | Mineur | Sékou connaît Kamé et son père sans que personne le dise. | Réplique de reconnaissance, à valider avec Kevin. |
| 10 | Mineur | La route de la forêt cite « Comme il a dit », phrase jamais prononcée. | Ajouter la phrase à Sékou ou la retirer. |
| 11 | Mineur | Tidiane blessé, personne ne le remarque dans la scène d'aveu. | Réplique conditionnelle. |
| 12 | Mineur | Berger et marchand sans buste peint ; éclaireurs de la Lance sur la figure `garde_essomba` alors que `garde_lance` existe. | Bustes à repeindre ; corriger la figure. |

Toutes les répliques hors dossier 01 restent marquées [D] : à valider par Kevin.

#### Expérience de jeu

| # | Gravité | Moment | Constat | Correctif proposé |
|---|---|---|---|---|
| 1 | Gênant | Cercle des Rois | L'objectif dit « Balayer » alors qu'il faut examiner la veine puis une inscription au rayon de 0,6 m, sans indice ni sortie. | Objectifs « Examiner le Cercle » puis « Chercher l'inscription » ; rayon 1 m et scintillement. |
| 2 | Gênant | Épreuve de la brume | « Tenir jusqu'à l'aube » suggère d'attendre ; il faut marcher environ 38 m jusqu'à la clairière, sans repère. | Objectif « Traverser la forêt jusqu'à la clairière » + marqueur. |
| 3 | Gênant | Après la leçon | Téléportation en haut de l'École, sans objectif ; le berger est 13 m plus bas et ne propose pas PARLER. | Réapparition près du berger ou objectif « Rejoindre la cour ». |
| 4 | Gênant | Interdit de la forêt | L'objectif est un constat (« Sékou a interdit… ») ; rien n'invite à descendre au sentier. | « Descendre au sentier de la Forêt, malgré l'interdit ». |
| 5 | Gênant | Forêt de jour | La discrétion (hautes herbes, cône de vue) n'est expliquée que par une notification ; premiers éclaireurs à 13 m. | Aide « Contourne par les hautes herbes ». |
| 6 | Gênant | Combats du léopard et des loups | Kamé seul, 3 baumes ; une défaite recharge la dernière sauvegarde, avant 38 m de marche. Parade et esquive jamais pratiquées en vrai combat avant (cause réelle : B1, corrigée par la PR 305). | Sauvegarde avant la clairière ; vérifier le taux de victoire d'un débutant. |
| 7 | Mineur | Tidiane inabattable | Le joueur croit devoir gagner et recommence. | Notification « observe, garde ton souffle ». |
| 8 | Mineur | Fabrication et course | Rien n'invite à fabriquer des torches avant l'épreuve ; l'aide « courir » n'existe que dans le prologue ; le sentier fait 33 s à pied. | Aide « Fabrique des torches » ; aide de course ; consigne de direction. |
| 9 | Mineur | Aveu ou mensonge | Aucun retour immédiat sur les conséquences. | Courte réaction de Sékou ou de Tidiane. |

Rythme : au plus 8 répliques d'affilée sans jouer (scène du marchand), à confirmer sur téléphone.

#### Interface

| # | Gravité | Constat | Correctif proposé |
|---|---|---|---|
| 1 | Gênant | Le réglage « taille du texte » n'est appliqué que par les aides ; dialogue, boutons, combat et résultats restent à 32 ou 34 px. | Appliquer le facteur dans les jetons de police et agrandir le cadre de dialogue. |
| 2 | Gênant | En combat, une action impossible a le même aspect qu'une action possible. | Style grisé distinct et raison visible. |
| 3 | Gênant | Listes de techniques et objets grisés : texte ivoire doux presque identique à l'actif ; fiches forge et foyer : texte à 45 % sous 3:1 de contraste, sans dire pourquoi. | Couleur grisée dédiée et phrase « Il manque… ». |
| 4 | Gênant | Bilan de combat sans défilement : avec quatre compagnons, le bouton Continuer peut sortir de l'écran. | Défilement borné et bouton ancré en bas. |
| 5 | Gênant | Fenêtre de défense en positions fixes ; en mode gaucher, la parade tombe sur l'anneau du joystick ; zones parade et esquive à 1 ou 2 px l'une de l'autre. | Positions par jetons, tests gaucher et 4:3. |
| 6 | Gênant | Cartes de choix longues : la colonne peut sortir par le haut ; rien ne dit « touche encore pour confirmer ». | Défilement ou hauteur limitée, légende de confirmation. |
| 7 | Mineur | Aides d'attaque dessinées sans contour sur décor clair ; le toucher d'attaque ne vibre pas (seul le parfait vibre). | Contour partout ; pulsation et vibration au toucher. |
| 8 | Mineur | Nom du lieu sans contour sur ciel ou brume clairs ; joystick au repos à 35 % d'opacité. | Contour ou dégradé sombre ; opacité 55 %. |
| 9 | Mineur | Bouton d'action : verbe long rogné (« TRAVERSER » en espagnol), pas de clic souris. | Réducteur de taille et `UiStyle.is_tap`. |
| 10 | Mineur | Pluriels en dur (« En %d tour%s », « %d nouveautés »), faux en anglais. | Clés singulier et pluriel. |
| 11 | Mineur | Couleurs hors jetons (plaque de nom, buste, pastilles, voile du tutoriel de combat). | Trois jetons à ajouter. |

Sans test : nom du lieu, bustes, cartes de choix, bilan de combat, panneau d'actions, HUD de combat, menu du royaume, bouton d'action, joystick gaucher ; aucun test de mise en page aux ratios 2340×1080, 16:9 et 4:3.

### Chapitre 2 (Monts Voilés) : relecture des captures du parcours automatique

Source : `build/qa/ch2/` (117 PNG 1170x540). Environ 45 images ouvertes, plus tri de toutes les autres par poids de fichier (les images de 1 à 4 Ko sont des écrans noirs ou bleu nuit unis, sans contenu).

Limite majeure de ce lot : **aucune boîte de dialogue, aucun buste, aucun nom de locuteur n'apparaît sur les 117 captures.** Les « replique » sont des bandeaux d'objet/objectif, des fondus ou des écrans noirs. Tout le volet « dialogues » (bustes, regard, Kamé à gauche, boîte qui masque la scène) est donc **non vérifié : à vérifier** avec un autre jeu de captures.

#### Bloquant

Aucun constat bloquant : les lieux et les combats vus sont lisibles et jouables.

#### Majeur

1. **Dialogues jamais capturés (couverture)** : 001 à 117, aucune capture de dialogue réel (ex. 046 : Kamé devant le forgeron à la Forge du sommet, bandes noires de cinématique, mais ni texte ni buste ; 113 à 116 : Kamé seul à la Passe basse, bandes noires, pas de texte). Soit le bot capture avant l'apparition de la boîte, soit la boîte ne s'affiche pas. À vérifier : réglage du délai de capture dans `tools/bot2d.sh` / `data/deux_d/bot/`.
2. **Combat : bouton PARADE et ESQUIVE par-dessus l'ennemi de droite** (100_combat) : PARADE (cercle en bas à droite, x≈1070) masque les jambes du Chasseur archer, et son nom (« Chasseur archer », x≈1045-1160) est collé au bord droit de l'écran, à moitié sur le totem. Fichier probable : mise en page des ennemis de la rencontre de la Passe basse (`data/deux_d/` rencontres / positions de combat) ou position des boutons du combat actif.
3. **Combat de la Passe basse : camp entassé** (088, 093, 099, 100) : trois ennemis (Tchami/Poseur de pièges, Porteur de bouclier, Chasseur archer) empilés à droite, corps qui se chevauchent (le Poseur de pièges est devant le Porteur), plaques de nom serrées sur deux lignes qui se touchent (093 : « Poseur de pièges » collé à « Porteur de bouclier »). Même constat côté alliés : quatre personnages serrés dans la tente à gauche, Éla presque cachée derrière Tidiane et l'Élève aîné. À ouvrir : positions des camps dans le fond de combat de la Passe basse.
4. **Combat : noms et plaques flottant loin des corps** (032, 033 contre Ramata) : la plaque « Ramata » est à ~180 px au-dessus d'elle (032 : plaque en y≈148, corps en y≈250-420) et se déplace d'une capture à l'autre (x≈580 puis x≈900). À vérifier : ancrage de la plaque sur la tête de l'ennemi.
5. **Premier combat (Sentier des brumes) : ennemi minuscule** (003_combat) : le loup/chien roux fait ~70 px de haut contre ~190 px pour Kamé, au bord droit, noyé dans les étincelles de contre-attaque. Lisible mais disproportionné pour une cible principale. Fichier probable : échelle de la planche de l'ennemi dans `data/deux_d/` (faune/bestiaire).

#### Mineur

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

#### Ce qui est bien

- **Aucun contour ou liseré blanc** relevé autour des personnages peints, ni en exploration ni en combat (Kamé, Ramata, Tidiane, Éla, Boué, ennemis de la Passe basse).
- **Aucune silhouette bleue neutre** (planche manquante) rencontrée : tous les personnages vus ont leur peinture.
- **Fonds de combat cohérents avec les lieux** : Sentier des brumes (pavés, brume, falaise, escalier à torches), Cour des armes (cercle de sable), Crêtes (nids et mer de nuages), Forge (four, enclume, sacs), Cercle des rois (menhirs runiques), Passe basse (canyon orangé, totem) ; le jour/nuit paraît cohérent.
- **Décors peints superbes et bien ambiancés** : brume, bannières, runes lumineuses, papillons, fumées, joystick et menu discrets.
- **Combats lisibles** : cartes d'équipe (PV/énergie), ordre des tours, états (Ralenti, Piège, Armure brisée), victoire affichée (094) sans recouvrement des personnages ; tailles de Kamé et des alliés cohérentes entre elles.
- **Fiches de chapitre et fondus** propres (écrans noirs unis).

### Chapitre 3 (Sika, sanctuaire de la Source) : relecture des captures du parcours automatique

Source : `build/qa/chapitre3/` (82 PNG 1170x540). 38 images ouvertes (toutes les plus lourdes : lieux, dialogues, combats, plus quelques fondus). Les 40 images de 1 à 5 Ko (000, 010 à 012, 014, 018, 027 à 029, 034, 043, 044, 052 à 055, 062, 070, 077 à 079…) sont des écrans noirs ou bleu nuit : ignorées. Les combats ont été jugés sans les défenses (jouées par l'IA).

Limite : une seule boîte de dialogue lisible (005, 006, Sœur Ahou, texte en cours de frappe : « O », « Nd »). Les autres « replique » sont des bandeaux d'objectif ou des plans d'exploration sans boîte. Le volet bustes est donc surtout **à vérifier**.

#### Bloquant

Aucun constat bloquant : le chapitre reste lisible et jouable sur les captures utiles.

#### Majeur

1. **Silhouettes bleues neutres (planche manquante) dans le premier combat** (013, 015, 016, 017 : adversaires « Ndeye » puis « Tano » rendus par une capsule bleu marine unie, tête ronde et corps rectangulaire, alors que Sœur Ahou au combat suivant, 019 à 022, est peinte). Le décor de cour est superbe, le contraste est brutal. Fichier probable : planche de combat de Ndèye (adversaire d'entraînement) et de Tano dans `assets/deux_d/` / bestiaire et `data/deux_d/` rencontre du duel d'entraînement ; la version « adversaire » n'a pas de planche. À vérifier : même id que les alliés Ndèye et Tano vus dans 021 et 042.
2. **Silhouette bleue neutre en exploration, Cour des novices** (056 : rectangle bleu cassé par le haut de l'écran en x≈855, y≈0-60 ; 066, 067, 068 : rectangle bleu de ~30x70 px en x≈150, y≈180-250, planté dans la cour). C'est un PNJ sans planche. Fichier probable : `data/deux_d/lieux/cour_novices.json` (figurant de la cour) et sa planche manquante.
3. **Silhouette bleue neutre sur le pont de la Gorge, sous la pluie** (063, 064 : rectangle bleu à côté du héros, x≈450, y≈230-275, devant le pont brisé). Probablement le compagnon ou Nalé : planche manquante. Fichier probable : `data/deux_d/lieux/` du lieu du pont (id du lieu non lisible dans le nom : fichier `063_replique`).
4. **Boîte de dialogue : le buste du locuteur est quasi invisible** (005, 006 : le buste de Sœur Ahou n'est qu'un petit fragment gris de ~25 px en bas à gauche, coupé par la boîte et caché derrière la pastille du nom ; la boîte occupe ~28 % de la hauteur et couvre le bas de la cour). Il n'y a aucun grand buste lisible, ni côté héros. À vérifier : taille/position du buste dans le panneau de dialogue 2D (les captures étant prises pendant la frappe, il peut apparaître après).
5. **Nom flottant sans personnage** (035, Gorge aux échos de nuit : étiquette « NALÉ » en x≈585, y≈260, posée sur le rebord de falaise, mais aucun corps visible à cet endroit ; le seul personnage est un héros minuscule à x≈410, y≈175). Soit Nalé n'est pas affichée (planche absente), soit l'étiquette est décalée de ~80 px. Même motif en 069 : étiquette « FATOU » à ~80 px sous le personnage de la Cour la nuit (personnage à y≈140-225, étiquette en y≈260). Fichier probable : ancrage des étiquettes de PNJ (`Ambience2D` / noeud de nom), à vérifier.
6. **Taille et tenue du héros incohérentes entre exploration et combat** : en exploration (001, 003, 056, 066, 080), Sika est une petite silhouette en tunique blanche d'environ 70 à 85 px de haut, sans identité reconnaissable ; en combat (015, 021, 075) elle porte un sari violet et mesure ~150 px. À la Gorge (026) et au Chemin des pèlerins (057), elle ne fait que ~25-35 px et se perd dans la peinture. À vérifier : planche de marche utilisée, échelle de la planche d'exploration dans `data/deux_d/` (personnages) et échelle par lieu.

#### Mineur

1. **Zone rouge semi-transparente sur le décor** (026 et 025 : grand triangle orangé à droite du chemin, x≈780-1000, y≈250-440 ; 057 : triangle rouge pâle en haut ; 065 : triangle rose pâle sur les dalles, x≈540-760). Ressemble à une zone de rencontre ou de sortie visualisée, ou à un résidu de débogage. À vérifier : `data/deux_d/lieux/gorge_echos.json` et zones de transition.
2. **Disque noir parasite en combat** (021, 022 : cercle noir plein d'environ 25 px en x≈612, y≈256, collé au chaudron ; 030 et 042 : disque noir sur le torse de Ndèye, x≈210, y≈300). Probablement le projectile de la fronde de Ndèye rendu sans texture. À vérifier : effet de projectile « Fronde ».
3. **Texte flottant « VICTOIRE » et le nombre « 48 » à peine lisibles** (042 : « VICTOIRE » ocre transparent sur la cascade, quasi invisible ; 042 « 48 » gris à droite, sans légende ; 059 idem sur la pluie ; 075 « 40 » et 076 « 30 » dans les arbres). Contraste faible, signification peu claire (gain ? score ? tours ?). À vérifier : style des textes de fin de combat.
4. **Combat contre Owona : ordre des personnages incohérent avec les cartes** (075, 076 : de gauche à droite Ahou, Tano, Ndèye, Sika, tandis que les cartes du bas sont SIKA, NDÈYE, TANO, SŒUR AHOU). En 042 et 059, l'homme musclé à gauche porte l'identité visuelle de Tano (269 PV) mais se trouve en première place, avant Ndèye et la fille en sari, alors que la carte SIKA est en tête. À vérifier : correspondance planche / personnage dans l'équipe de chapitre 3 (Sika à gauche, comme demandé pour le héros).
5. **Combat d'ouverture : ennemi tout seul, camp allié réduit** (019 à 022) : Sœur Ahou seule contre Sika et Ndèye, bien lisible ; mais Ndèye (archère) entre dans l'écran en marchant sans se placer, et Sika est à 34/180 PV avec Ndèye à 93/170, ce qui fait un combat d'entraînement tendu. Gameplay, pas affichage : à l'appréciation de Kevin.
6. **Éclairage de la Gorge de nuit trop sombre sur les bords** (035 : bandes noires nettes en haut et en bas de ~20 px, bordure de cinématique ; héros minuscule et peu visible, seule la luciole le trahit). Cohérent avec le récit, mais le héros disparaît.
7. **Titre de lieu peu contrasté sur le sable clair** (000-006, 056, 066 : « LA COUR DES NOVICES » doré sur sable beige, le sous-titre « Le sanctuaire de la Source » est minuscule et se confond avec le décor ; 080/081 : le titre est traversé par le PNJ en haut à gauche). Fichier probable : style du titre de lieu.
8. **Objectif inchangé pendant plusieurs captures** (001, 003 : « Rejoindre Mère Aya au Bassin de la Source » alors que Mère Aya n'est pas identifiable à l'écran ; le PNJ en tunique blanche à gauche est probablement Ndèye ; 023 : « Cueillir les herbes de fièvre au fond de la Gorge aux échos » sans indicateur de direction). Clair, mais pas d'indice sur la carte.
9. **Figurants rares dans la Cour des novices** (003, 005, 023, 056) : au plus 3 PNJ (Ahou, un homme en pagne, une femme en blanc) dans une cour censée accueillir des novices ; hors des dialogues, la cour est surtout vide, sans novices à l'entraînement. Fichier probable : `data/deux_d/lieux/cour_novices.json`.
10. **Jour/nuit** : 080/081 (Cour des novices, sépia, pluie fine, bandes noires) sont cohérents avec l'orage de 059 ; 069 (cour de nuit avec lucioles) est cohérent avec une veillée. **À vérifier** : 056 et 066 montrent la cour en plein jour alors que 059/060 (même moment du récit) sont sous la pluie ; selon l'ordre du récit, il manque peut-être la pluie en 056/066.

#### Ce qui est bien

- **Aucun contour ou liseré blanc** relevé autour des personnages peints (Ahou, Ndèye, Tano, Sika, Owona) ni en exploration ni en combat.
- **Décors peints superbes et variés** : cour de sable et tuiles, Gorge aux échos (fougères, lucioles, renards qui courent), cascade de la victoire, sanctuaire en pierre avec offrandes (060, 063), village brumeux dans la brume. Titres de lieu élégants, joystick discret.
- **Eau et pluie vivantes** : pluie fine en 059, 063, 080, torrent en crue (063), brume sur la cascade, fumée du chaudron, flammes du foyer, lucioles de nuit : l'environnement vivant est bien présent.
- **Combats lisibles** : cartes d'équipe (PV, énergie, Fronde), file d'ordre de tour en haut, plaques d'ennemi à proximité des corps (Sœur Ahou 019 à 022, Owona 075/076), taille de l'ennemi cohérente avec les héros, fond de combat cohérent avec le lieu (cour pour l'entraînement, cascade pour la victoire).
- **Aucun personnage coupé par le bord** en combat ; personnages de bonne taille et bien espacés.
- **Fondus, rideaux de combat et bandes de cinématique** propres.

### Chapitre 4 (Kossa, la digue, le siège) : relecture des captures du parcours automatique

Source : `build/qa/chapitre4/` (104 PNG 1170x540). 35 images ouvertes (les plus lourdes : lieux, répliques, combats ; plusieurs sont des doublons quasi identiques d'un même plan fixe : 053-056, 073-075, 097-100…). Les 36 images de 1 à 5 Ko sont des écrans noirs ou bleu nuit, ignorées. Les combats ont été jugés sans les défenses (jouées par l'IA).

Limite : **aucune boîte de dialogue avec buste visible** sur les captures ouvertes (seul un carton de transition « À l'aube, Sika descend le Chemin des pèlerins. » en 097/098/100). Le volet bustes (absent, carré générique, regard, héros à gauche, boîte qui masque la scène) est donc **à vérifier** avec un autre jeu de captures. Aucune capture du siège lui-même ni de la digue fermée n'a été vue (les combats vus sont : marais de la digue, village de Kossa, Chemin des pèlerins contre le capitaine Ewané).

#### Bloquant

Aucun constat bloquant : les combats sont lisibles et jouables.

#### Majeur

1. **Village de Kossa : cinq silhouettes bleues neutres (planches manquantes)** (021 : 4 rectangles bleu marine, x≈270, 550, 555, 520 ; 022 : 4 rectangles x≈60, 20, 270 ; 026 : 4 ; 027 : 4 ; 028 : 3 à 4 ; 030 et 031 : 2 rectangles ; 044 : un nom « FATOU » sans corps ; 018/019/020 : 2 à 3). Ce sont les villageois de Kossa. Fichier probable : `data/deux_d/lieux/kossa.json` (liste des figurants) et leurs planches dans `assets/deux_d/`. Le seul figurant peint est l'homme en orange (022/023, x≈720, y≈160-240).
2. **Silhouette bleue neutre au Chemin des pèlerins et dans la cour** (073, 074, 075 : un rectangle bleu à x≈676, y≈465-510, au bas du chemin, à côté de Mère Aya ; 097, 098, 100 : un rectangle bleu de ~32x80 px, x≈489, y≈228-307, planté devant le groupe de PNJ de la Cour des novices, sous le carton de transition). Fichier probable : `data/deux_d/lieux/chemin_pelerins.json` et `cour_novices.json` ; même planche manquante qu'au village.
3. **Combat : bouton PARADE par-dessus l'ennemi de droite** (049 : PARADE, grand cercle en x≈1070, y≈425, masque les jambes de l'Archer de la Lance, lui-même déjà coupé par le bord droit ; 078 : PARADE x≈1055, y≈420 sur les jambes de l'Archer et ESQUIVE x≈950, y≈470 devant les dalles). Au village (049), le troisième soldat est collé au bord droit, sa plaque « Archer de la Lance » est tronquée et à demi transparente (x≈1030-1135, y≈245-270). Fichiers probables : position de l'ennemi de droite dans `data/deux_d/` (rencontres, positions de combat) et position des boutons PARADE/ESQUIVE.
4. **Combat : ennemis entassés et enlignés à droite** (080 : Soldats d'Ewané A et B et Archer de la Lance sur trois colonnes de ~100 px, le dernier à x≈1080 au bord ; 088 : quatre ennemis dont Porte-bouclier, Soldat d'Ewané, Archers A et B alignés en rang serré, lances qui se croisent, les corps se recouvrent à ~50 % ; 077 : Soldat B et Archer de la Lance superposés, éclats de contre-attaque sur les deux). Les plaques de nom sont alignées sur une ligne haute mais deux à trois sont séparées de leur corps de 70 à 90 px (088 : « Porte-bouclier » en y≈128-158 pour un corps dont la tête est en y≈205 ; « Archer de la Lance A » en x≈940-1060 pour un corps en x≈900-990). Fichier probable : positions des ennemis dans la rencontre du siège / Pèlerins, et ancrage des plaques.
5. **Chambre d'Aya et Cour des novices : le héros d'exploration est illisible** (065, 066 : Sika est une petite figure grise hachurée ou dessinée au trait, sans couleur ni visage lisible, x≈445, y≈150-210 ; 031 : même aspect noir, brouillon, sur la boue du marais ; 097 : corps quasi transparent, seuls cheveux et pieds visibles ; 053-056 : aux Portes des Veilleuses elle est pâle, translucide dans la brume rose, alors que Mère Aya est bien peinte). En combat, Sika (robe blanche et bleue, bandeau, bâton) est superbe : l'écart est énorme. Fichier probable : planche de marche d'exploration de Sika (`assets/deux_d/` personnages) et son échelle dans `data/deux_d/`. À vérifier : si c'est un effet de brouillard/lumière ou la planche elle-même.

#### Mineur

1. **Zone rouge semi-transparente sur le décor** (031 : grand triangle rouge pâle à x≈460-730, y≈25-185 au Marais de la digue ; 073-075 : zone rose pâle sur les dalles du chemin, x≈330-560, y≈100-260). Ressemble à un secteur de rencontre/danger ou à un résidu de débogage. À vérifier : zones de rencontre dans `data/deux_d/lieux/marais_digue.json` et `chemin_pelerins.json`.
2. **Étiquette « FATOU » flottant sans corps** (044, Kossa de nuit : nom en x≈585, y≈260 au milieu du chemin de boue ; le seul personnage est un petit héros presque sorti du cadre par le haut, x≈580, y≈25-60). L'étiquette est décalée ou le PNJ n'est pas affiché. À vérifier : ancrage des noms de PNJ la nuit.
3. **Texte de combat à faible contraste et qui se superpose** (078 : « PARFAIT ! » recouvre « ENCHAÎNEMENT 1/1 », « CONTRE-ATTAQUE » pâle sur la brume ; 089 : « PARFAIT » est partiellement caché sous la frise d'ordre de tour ; « DÉFENDEZ-VOUS » en blanc fin sur la brume, 078/049). Le texte tient, mais peu lisible. Fichier probable : style des textes de combat actif.
4. **« VICTOIRE » et nombre flottant presque invisibles** (033, 035 : « VICTOIRE » doré transparent sur le fond, chiffre « 28 » gris dans les papyrus, sans légende). Le même nombre apparaît partout (089 « 25 », 090 « 27 », 077 « 28 », 088 « 21 » en haut à droite) ; signification peu claire. À vérifier : style de l'affichage de fin de combat.
5. **Plaque d'ennemi décalée du corps** (038 : « Grand varan » en x≈815-940, y≈203-232, alors que le varan est en x≈760-1000, y≈345-415, à ~120 px plus bas, sous un bord de digue ; 090 : « Capitaine Ewané » alignée mais trop haut, à ~70 px au-dessus de la tête). Fichier probable : ancrage vertical des plaques d'ennemi, notamment pour les grands corps horizontaux.
6. **Personnages alliés qui changent de nombre sans explication** (077, 038, 033 : Sika, Ndèye (Arc), Tano seulement ; 088-090 : Sœur Ahou apparaît en plus, à gauche sur la pierre d'autel). Cohérent avec le récit si Ahou rejoint au Chemin des pèlerins ; à vérifier. En combat 077 (village), le camp allié est regroupé à gauche, bien plus petit que l'espace.
7. **Éclairage jour/nuit** : 044 (Kossa de nuit sous la pluie, lucioles) est cohérent avec le récit, mais 018-031 (Kossa de jour sous la pluie, ciel orange) suivent immédiatement ; 097-098 : « À l'aube » alors que la Cour est dans une teinte bleu nuit, plutôt crépuscule que lever de soleil. À vérifier : teinte du carton « À l'aube » (`data/deux_d/lieux/cour_novices.json`, moment du jour).
8. **Titre de lieu sur fond clair ou chargé** (018-031 « KOSSA » blanc cassé sur la boue claire et le toit, sous-titre « La vallée de la Source » minuscule ; 053-056 « LES PORTES DES VEILLEUSES » doré sur les pavés roses ; 073 : le titre « LE CHEMIN DES PÈLERINS » est traversé par une rangée de soldats rouges à x≈345-430, y≈0-100, qui masquent le « S » final).
9. **Objectif en haut, parfois sans repère** (019/020/023 « Fermer la brèche de la digue, au nord du village » : bien lisible, mais rien n'indique la direction ; 058-060 « Regarder la pierre près des Portes », capture trop sombre pour juger l'objet à regarder). Le bandeau d'objectif et la mention « +1 Feuilles de nim » se chevauchent en haut (023, y≈10-20).
10. **Ambiance de rencontre au bord haut** (073-075 : trois soldats d'Ewané, 45 px de haut, alignés en file au bord supérieur gauche, collés au bord et coupés en haut, x≈345-430 ; ils paraissent minuscules par rapport aux deux PNJ en tunique blanche au milieu, 90 px). À l'appréciation de Kevin : échelle des soldats sur le chemin.
11. **Chambre d'Aya et Bassin de la source** : chambre peinte vivante mais vide (aucun autre personnage que le héros ; 065-066) ; le Bassin de la source (010, 058, 059) est trop sombre pour juger la composition (écran de fondu).

#### Ce qui est bien

- **Aucun contour ou liseré blanc** relevé autour des personnages peints (Sika, Ndèye, Tano, Ahou, Ewané, soldats, Mère Aya, varan).
- **Combats superbes et cohérents avec le lieu** : le fond du Chemin des pèlerins sous la pluie avec le pont brisé et le torrent en crue (089, 090, 078, 088, 080, 081), le village sur pilotis sous la pluie orangée (049, 077), le marais de la digue avec papyrus et chenal (038, 033, 035). Sika est très belle en combat (robe blanche et bleue, bandeau, bâton), bien plus grande et lisible que le héros d'exploration.
- **Aucune silhouette bleue neutre en combat** : tous les ennemis (Capitaine Ewané, Soldats d'Ewané, Porte-bouclier, Archers de la Lance, Grand varan) sont peints.
- **Cartes d'équipe lisibles** (PV/énergie, Arc), frise d'ordre de tour, plaques d'ennemi dans la plupart des cas à proximité du corps, victoire affichée sans recouvrement des personnages.
- **Décor vivant et ambiance forte** : pluie, flaques qui reflètent le ciel, rizières, filets qui pendent, mousse sur le grand arbre, oiseaux, lucioles de nuit, colombes et papillons aux Portes des Veilleuses, brume rose qui dérive.
- **Aucun personnage coupé par les bords du cadre en combat**, sauf l'Archer de la Lance de droite (voir Majeur 3).
- **Cartons de transition propres** (« À l'aube, Sika descend le Chemin des pèlerins. »), bandes de cinématique nettes.

### Chapitre 5 (Hautes Savanes : Kélenga, Falaises du vent, grand grenier) : relecture des captures du parcours automatique

Source : `build/qa/chapitre5_justice/` (99 PNG 1170x540 : 53 répliques, 36 combats, 7 lieux, 3 autres). 40 images ouvertes (toutes les `lieu_*`, les plus lourdes en combat et un échantillon étalé de répliques). Combats jugés sans les défenses (IA).

Constat de méthode important : **aucune des 20 images « replique » ouvertes ne montre la boîte de dialogue ni le buste** (007, 010-014, 016, 019, 021, 027, 048, 053, 055, 062, 068, 078, 094, 095, 097). On y voit seulement le décor, le bandeau « OBJECTIF » et, parfois, un toast (« Les Serments s'ouvrent dans le menu du royaume », 021 ; 053 et 078 : « Les Serments sont ouverts… »). Le volet bustes (présent / carré générique, regard, héros à gauche, boîte qui masque la scène, lisibilité) **n'a donc pas pu être jugé** : soit la boîte n'est pas dessinée à l'instant de la capture, soit l'outil corrigé ne la prend toujours pas. À vérifier côté `tools/capture/` pour ce parcours, avant de conclure sur les dialogues.

#### Bloquant

Aucun constat bloquant : tous les combats vus sont lisibles et jouables, aucun écran noir en lieu.

#### Majeur

1. **Silhouettes bleues neutres (planches manquantes) dans tout Kélenga** : rectangle bleu marine avec tête ronde, sans visage ni corps peint. 009 (x≈915, y≈445-495), 010-013 (x≈680, y≈190-245, à côté de la grande case), 014 (2 : x≈910, y≈365-420 et x≈980, y≈495-540), 019/021 (5 : x≈678 y≈130-180, x≈750 y≈260-315, x≈0 y≈340-390, x≈178 y≈365-415, devant le héros à x≈740), 039 (x≈100 y≈20-70, x≈293 y≈170-220, x≈463 y≈195-240, x≈955 y≈0-15), 062 (x≈563 y≈310-370 et x≈742 y≈335-390), 068, 087, 095, 096 (1 à 2 chacun). Ce sont les villageois/figurants de Kélenga. Fichier probable : `data/deux_d/lieux/kelenga.json` (liste des figurants) et leurs planches dans `assets/deux_d/`. La planche existe pour les alliés et les gardes mais pas pour ces villageois.
2. **Silhouette bleue neutre aux Falaises du vent** (049 : x≈860, y≈210-245 au milieu du chemin ; 053 : x≈1120, y≈220-255, collée au bord droit ; 094 : même rectangle x≈848). Fichier probable : `data/deux_d/lieux/falaises_vent.json`.
3. **Zone semi-transparente orange visible sur le décor** (049 et 094 : secteur orange en éventail à x≈270-450, y≈90-240, au-dessus du groupe de soldats rouges en haut à gauche). Ressemble à un cône de vision/danger de ces sentinelles laissé visible (ou résidu de débogage). Le même type de secteur existe sur les autres chapitres. Fichier probable : zones de rencontre/vision dans `data/deux_d/lieux/falaises_vent.json`. À vérifier : intentionnel ou non.
4. **Combat : bouton PARADE (grand cercle) par-dessus l'ennemi de droite** (034 : PARADE à x≈1070, y≈425 masque les jambes de l'Archer/Déserteur de droite déjà coupé par le bord ; 072/077 au grenier : PARADE sur les jambes du Tambour de guerre, x≈1010-1130, y≈370-470 ; 005 en bas à droite libre). Les plaques d'ennemi du bord droit sont par ailleurs tronquées (034 : « Déserteur affamé B » x≈1045-1170 coupée par le bord, y≈170-200). Fichiers probables : position de l'ennemi de droite dans la rencontre (`data/` combats) et zone des boutons PARADE/ESQUIVE.
5. **Combat : plaques d'ennemis très éloignées de leur corps ou sans corps proche** (034 : « Déserteur affamé A/B » en x≈880-1170, y≈170-200, à 100-130 px au-dessus de têtes en y≈215-270 ; « Hyène A/B » x≈665-785, y≈250-280, corps en y≈340-420 ; 042 : plaque « Déserteur affamé C » en y≈145-175 pour une tête en y≈215 ; 071 : « Tambour de guerre » en y≈208-240 pour un corps dont la tête est y≈245, mais « Lancier A/B/C » en y≈110-160 pour des têtes en y≈200, soit 60-90 px d'écart). Au grenier (083, 089) idem : plaques en y≈110-165 au-dessus du toit des corps. Le nom flotte donc, parfois entre deux ennemis (083 : « Garde au bouclier » est centré entre Lancier B et C). Fichier probable : ancrage vertical des plaques d'ennemi (hauteur calculée à partir de la taille du sprite).
6. **Combat : ennemis alignés en file et recouverts** (071, 083 : 4 lanciers/gardes sur une ligne, chevauchement de ~20 % ; 072 : 3 ennemis dont 2 superposés à x≈920-1090 ; 077 : trois lanciers superposés à 35 % avec le Tambour de guerre, un cinquième ennemi apparaît à x≈480-560 au milieu de l'équipe alliée, devant les escaliers). La rangée de lanciers identiques (même sprite, même pose) fait « cloné ».

#### Mineur

1. **Soldats d'Essomba entassés en haut à gauche, minuscules** (049, 094 : 4 petits soldats rouges, ~45 px de haut, alignés au bord gauche autour de la lance brisée ; le groupe de PNJ à droite fait ~40 px). L'échelle des PNJ par rapport au décor (os, bouclier, lance de 300 px) est tout autre que celle des héros de combat ; sensation de « fourmis » dans un décor géant. À l'appréciation de Kevin.
2. **Groupe du héros en file indienne, corps superposés** : à Kélenga (009, 062, 068) le groupe du héros fait une file de 4 à 5 sprites superposés dans la rue (x≈580, y≈190-340), les corps se recouvrent (068 : 4 corps en pile sur 150 px, sans espace). Impossible de distinguer qui est qui. Fichier probable : espacement des suiveurs dans le groupe d'exploration (`data/deux_d/` compagnons).
3. **Hyènes de la savane identiques et sans variation** (026, 034, 005 : deux hyènes du même sprite côte à côte, parfois superposées, 034 à x≈665-905). Mineur de variété.
4. **Titre de lieu sur fond clair/chargé** (049, 094 « LES FALAISES DU VENT » blanc cassé sur la roche claire, partiellement traversé par le sommet d'un bouclier, y≈40-65 ; 024 « LA PISTE DES TERMITIÈRES » mince, orange sur orange). Sous-titre « Les Hautes Savanes » minuscule (≈10 px) et peu contrasté.
5. **Textes de combat peu lisibles** (003 : « PARFAIT ! » doré sur roche orangée à x≈175-300, y≈85-110 ; 083 : « PARFAIT ! » presque invisible sur les jarres, x≈175-300, y≈85-110 ; « DÉFENDEZ-VOUS / ENCHAÎNEMENT » en blanc fin sur ciel clair 034). Plaques d'ennemis en 034/083 à demi transparentes (en cours d'attaque) : lisibles mais pâles.
6. **Toast et bandeau d'objectif partiellement hors cadre ou superposés** (010 : bandeau « OBJECTIF — Trouver l'envoyé d'Essomba » coupé par le haut de l'écran, y<30, seul « Objectif » visible ; 011 : idem ; 019 : toast « Les Serments s'ouvrent dans le menu du royaume » coupé en haut, y≈0-20). Animation d'entrée sans doute, mais capturée à mi-course sur plusieurs images consécutives. 053 : un toast « Secret du roi : la lance brisée » et un second « Les Serments sont ouverts… » côte à côte, collés (x≈365-800 et x≈750-1075), se chevauchent de 50 px.
7. **Bouton « PRENDRE » presque invisible** (053 : bouton rond fantôme à x≈1090, y≈465, opacité ~20 %). Peu lisible, alors qu'il porte l'action du lieu.
8. **Pas de joystick virtuel cohérent** : le joystick (cercle + bille verte/bleue à x≈95, y≈440) est parfois sur l'image, parfois absent (010-014 oui, 049 petit, 097 oui, 087 absent). Probablement une variation de la capture : à vérifier.
9. **Moment du jour** : 095 (Kélenga au soleil couchant, 1 h avant) puis 097 avec carton « Cette nuit-là, Kamé rêve. » sur un décor encore orange et jour, sans nuit installée ; le carton et la bande noire s'affichent mais la scène ne s'assombrit pas assez. Fichier probable : moment/éclairage de `kelenga.json`.
10. **Heure du jour des combats de savane** : 003/005/026/034 au couchant, 060/081 en plein jour bleu (Falaises du vent) puis 071/072 de nuit : plausible si le chapitre avance dans la journée. À vérifier : cohérence avec le récit.
11. **Alliés de combat qui changent** : Kamé, Tidiane, Éla + Boué (003, 005, 026, 042-ex : homme en orange) puis + Nafi (femme en tenue claire, 034, 040, 042, 058, 071…). Cohérent si Nafi remplace Boué dans le récit (à vérifier) : les deux n'apparaissent jamais ensemble, aucune réplique relue ne l'explique.

#### Ce qui est bien

- **Aucun contour ou liseré blanc** relevé autour des personnages (alliés, soldats, hyènes, Massamba).
- **Aucun écran noir, aucune bande noire inutile** ; les bandes de cinématique (047, 087, 095, 097) sont propres et nettes.
- **Décors de combat superbes et très variés** : savane au coucher du soleil avec termitières et baobabs (026, 034), camp des déserteurs avec tentes et feu (039, 040, 042, 058), place de nuit sous la lune avec torches (071, 072), grenier aux jarres et escalier lumineux (076, 077, 083), toit de la tour avec moulin à vent lumineux (088, 089, 090), falaises de jour (081). Le fond change bien avec le lieu.
- **Personnages de combat très lisibles**, jamais coupés par les bords, avec cartes d'équipe PV/énergie nettes, frise d'ordre de tour et indicateurs d'état (« Ralenti », « Faible : Vent »). Le boss Massamba est distinct des gardes (armure, cimeterre).
- **Kélenga est vivant** : poussière, lucioles, fumée de feu, soleil couchant orangé qui évolue de 009 à 095, baobab, puits, jarres, greniers à pointe ; les lieux sont peints avec soin (Falaises du vent, grenier avec lampes à huile, toit de la tour).
- **Objectif clair** (« Trouver l'envoyé d'Essomba ») lisible en haut, quand il est entièrement affiché.

### Chapitre 6 (Lacs de Brume : chenal des Roseaux, Mbanda, Puits éteints, Grand Puits) : relecture des captures du parcours automatique

Source : `build/qa/chapitre6/` (104 PNG 1170x540 : 64 répliques, 33 combats, 7 lieux). 41 images ouvertes (tous les lieux, les combats les plus lourds, un échantillon étalé de répliques). Combats jugés sans les défenses (IA).

Constat de méthode important : **aucune image « replique » ouverte ne montre la boîte de dialogue ni le buste** (000, 002, 022, 023, 036, 052, 056, 057, 059, 063, 066, 067, 086, 087, 098, 101). On voit le décor, le bandeau « OBJECTIF » ou un toast (« Trouvé : Tonique », 022/023), jamais de texte de réplique ni de portrait. Les points « buste présent ou carré générique », « regard », « héros à gauche », « boîte qui masque la scène » et « texte lisible » **n'ont donc pas pu être jugés**. À vérifier : l'outil de capture (la boîte est peut-être fermée à l'instant du cliché) avant de conclure sur les dialogues.

#### Bloquant

Aucun constat bloquant : lieux et combats sont lisibles, aucun écran noir.

#### Majeur

1. **Silhouettes bleues neutres (planche manquante) à Mbanda** (052 : x≈1040-1065, y≈425-480, au pied du grand arbre ; 053 : x≈930-955, y≈225-280, sous la frondaison ; 057 : x≈1030-1050, y≈430-485 ; 059 : x≈1040-1065, y≈410-465 ; 063 : x≈515-535, y≈200-255, entre les jarres). Un seul rectangle à chaque fois, tantôt visible, tantôt non selon l'angle. C'est le seul villageois posé dans la place ; le reste du village de pilotis est vide (voir Mineur 1). Fichier probable : `data/deux_d/lieux/mbanda.json` (figurants) et leur planche dans `assets/deux_d/`.
2. **Zone rouge ou orange semi-transparente sur le décor** (000 et 002 : grand triangle orange sur les roseaux au chenal, x≈245-465, y≈105-275 ; 014 : triangle orange à x≈640-840, y≈0-150 sur la rizière ; 036 et 037 : grand triangle rose sur les dalles des Puits éteints, x≈685-980, y≈0-235). Ressemble à un cône de rencontre ou de vision laissé visible. Apparaît dans les lieux extérieurs à chaque capture. Fichiers probables : zones de rencontre dans `data/deux_d/lieux/chenal_roseaux.json`, `rizieres_terrasses.json`, `puits_eteints.json`. À vérifier : intentionnel ou non.
3. **Combat : bouton PARADE (et ESQUIVE) par-dessus les ennemis de droite** (019 : PARADE x≈1010-1130, y≈370-480 recouvre complètement le sanglier à x≈960-1090 ; 025 : PARADE sur le Sanglier à droite, plaque « Sanglier des roseaux » à demi cachée ; 046 : PARADE + SAUTER sur l'anguille de vase B, plaque « Anguille de vase B » à x≈1000-1120 coupée par SAUTER ; 071/073 : PARADE sur les jambes du Porteur de torche ; 080/084 : PARADE sur Archer sur pirogue). Les combats de Mbanda et du Grand Puits ont cinq ennemis dont certains à x>1000, forcément sous les boutons. Fichiers probables : position de l'ennemi de droite dans les rencontres et position des boutons.
4. **Combat : ennemis entassés/alignés, corps superposés** (025 : les deux « Chercheur de la Lance » se recouvrent à ~70 % (x≈855-990), l'un est un clone exact de l'autre, plaques tronquées « Chercheur de la Lanc… » ; 071 : quatre soldats rouges identiques en rang serré (même sprite, même pose) x≈680-1090 ; 073 : idem, trois soldats avec des lances qui se croisent ; 080/084 : trois soldats en file, plaques à y≈145-170 au-dessus des têtes y≈200-240, un quatrième « Soldat B » attaque au milieu de l'équipe alliée, superposé à Ndèye, x≈330-490). Au Puits éteint, trois anguilles sont superposées (039, 046). Fichier probable : positions des ennemis dans les rencontres, `data/` combat.
5. **Combat : héroïne de gauche passe de bleue à rouge/translucide** (080 : Coumba (robe verte) est rouge vif, comme tintée par le coup, x≈100-135 ; 084 : idem) : c'est l'effet de coup reçu, mais la teinte est très saturée et recouvre aussi le fond ; peut dérouter. À vérifier : effet de dégât voulu.

#### Mineur

1. **Mbanda et Grand Puits très vides** (014, 049, 052, 056, 063, 087, 096, 101 : à part le groupe du héros, un à deux figurants peints à demi cachés derrière un arbre ou un toit, aucun habitant sur le ponton, les cabanes ou le long des filets ; 066, 067 le camp du Grand Puits n'a aucun soldat dans les tentes, seul le groupe en haut du chemin à x≈455, y≈185-240 ; 065 l'entrée du Grand Puits avec ses braseros n'a aucun garde). Cela manque de vie, alors qu'un camp militaire et un village sont censés être occupés. Fichiers probables : `mbanda.json`, `grand_puits.json`, `camp_grand_puits.json` (figurants).
2. **Groupe du héros en file indienne, tout petit** (049 : 3 figures de 60 px sur un ponton large de 130 px, Sika, Ndèye et Coumba, presque superposées ; 052/056/057/059/063 : 3 à 4 figures de 40-60 px au milieu de grands décors ; 014, 065, 066, 067 : silhouettes de 40 px sur un fond de 1170 px). Échelle des persos d'exploration très petite face au décor (au moins 1/12 de la hauteur d'écran). Fichier probable : échelle des suiveurs dans `data/deux_d/`.
3. **Personnage d'exploration seul, perdu** (017 : Sika est une figurine de 40 px tout en bas de la rizière, en x≈440, y≈445-495, sans Ndèye visible, et un 2e perso à peine visible x≈436, y≈355-375, dans l'ombre ; 076 : trois figurines dans l'angle bas gauche à x≈345-395, y≈395-475, sur un très grand décor. Les titres de lieu occupent plus de place que les personnages). À l'appréciation de Kevin.
4. **Titre de lieu sur fond chargé ou pâle** (014 : le titre « Lacs de Brume » est un fantôme à peine lisible sur les planches ; 037 : « LES PUITS DE BRUME ÉTEINTS » doré sur fond sombre, lisible ; 065 « LE GRAND PUITS » doré sur les planches et la plante, x≈30-280, y≈40-65 ; 076 « LA COLONNE DU GRAND PUITS » sur le ciel clair et une cloche ; 096 « MBANDA » sur toit de chaume). Sous-titres « Les Lacs de Brume » minuscules (≈10 px). À 014, un fondu en cours rend le titre quasi invisible.
5. **Bandeau d'objectif coupé par le haut ou superposé** (052 : « OBJECTIF » + « La nuit à Mbanda : préparer l'équipe, puis partir vers le Grand Puits (au nord) » collé en haut, y≈10-70, transparent à 50 % ; 063 : bandeau coupé, seul « Au Grand Puits, trouver Ébène » visible à y≈15-25). Texte d'objectif long et peu lisible sur la frondaison de l'arbre en 052.
6. **Objectif peu clair sur le terrain** : « Traverser le chenal des Roseaux jusqu'à Mbanda » (000, 002) : lisible, mais le héros est au bord de l'eau avec une pirogue amarrée sans indice qu'il faut la prendre. « (au nord) » est la seule direction en 052. Pas de flèche de direction relevée.
7. **Combat : plaques d'ennemis décalées ou tronquées** (005/019 : « Sanglier des roseaux » correct ; 025 : « Chercheur de la Lanc… » tronquée deux fois, x≈835-950 et 960-1085 ; 039 : « Anguille de vase C » et « D » superposées en x≈885-1115, y≈255-300, bien au-dessus des corps en y≈375-410 (70-100 px d'écart) ; 046 : « Silure des profondeurs » à y≈230-260 pour un corps en y≈355-410 ; 071 : « Soldat de la Lance », « Chercheur… » etc. en y≈125-170 pour des têtes en y≈200). Fichier probable : ancrage vertical des plaques d'ennemi.
8. **Texte de combat peu lisible ou qui se chevauche** (019 : « PARFAIT ! » + « CONTRE-ATTAQUE » doré pâle sur la nuit bleue, « CONTRE-ATTAQUE » traversé par la lance de Sika ; 046 : « SAUTÉ » ×3 doré sur le ciel clair, x≈100-420, y≈80-130 ; 078 : « PARFAIT ! » presque invisible sur le ciel, x≈65-195, y≈115-145 ; 080/084 idem sur nuages). Textes blancs minces (« DÉFENDEZ-VOUS », « ENCHAÎNEMENT ») sur ciel clair, peu lisibles (073, 080).
9. **Écran flou au pied des alliés lors d'attaque** (078 : un « Soldat de la Lance B » traverse l'équipe alliée en transparence rouge à x≈330-490 ; 080 : superposition de plaques « Soldat de la Lance A » à x≈280-400 au-dessus de Ndèye, hors de son corps). L'ennemi qui attaque se téléporte devant l'équipe : lisible mais confus.
10. **Héros d'exploration illisible / sans couleur dans la nuit** (000, 002 : Sika et Ndèye sont deux figurines claires de 40 px ; 037 : trois figurines bleu-gris presque invisibles sur les dalles, x≈1040-1120, y≈120-235, perdues entre le cône rose et la bordure). Les alliés de combat (robe blanche et bleue, Coumba verte) sont superbes en comparaison. À vérifier : planche de marche et échelle dans `data/deux_d/`.
11. **Écran noir/bordures** (087, 101 : fondu sombre avec bandes noires y<20 et y>520 sur Mbanda, ok ; 000 et 002 : deux captures identiques à 2 images d'intervalle, sans avancée du héros).
12. **Éclairage jour/nuit** : 017 (rizières, ciel ensoleillé) puis combat de nuit à la pleine lune au même endroit (019, 021, 025, 005) ; 022/023 (la rizière de nuit, lune, brume) à l'inverse de 017. Le chapitre passe du jour à la nuit : à vérifier que 017 n'est pas un oubli de teinte `nuit` dans `data/deux_d/lieux/rizieres_terrasses.json`. De même, 049 (Mbanda sous la pluie, bleu froid) puis 056 (Mbanda de jour ensoleillé sans pluie, x≈0-1170) puis 096 (bleu-vert) : trois moments très différents pour un même lieu.

#### Ce qui est bien

- **Aucun contour ou liseré blanc** relevé autour des personnages (Sika, Ndèye, Coumba, soldats, Owona, Ébène).
- **Aucune silhouette bleue neutre en combat** : tous les ennemis (Sanglier, Chercheurs de la Lance, Soldats, Porteur de torche, Archers sur pirogue, anguilles, silure, Owona le Traqueur) sont peints, et les alliés aussi.
- **Combats magnifiques et très variés** : chenal des Roseaux de nuit sous la lune (005), rizières en terrasses au clair de lune (019, 021, 025), puits en ruines dans la brume rose au lever du soleil avec anguilles et silure (039, 046, 047), camp avec grande colonne et tentes (071, 073), plateau flottant dans les nuages (078, 080, 084, 089, 090). Sika est très lisible, bien plus grande et plus belle qu'en exploration.
- **Cartes d'équipe et frise d'ordre de tour lisibles** (PV, énergie, Arc), états affichés (« Ralenti », « Brouillé », « Voilé »), boss Owona le Traqueur bien distinct (armure, sabre).
- **Lieux d'exploration très soignés et vivants** : pluie et ondulations à Mbanda (049, 052), reflets et pirogues (000, 002, 056), brume des Puits éteints avec colonne luisante (036, 037), rizières en terrasses (014, 017, 022), camp du Grand Puits aux bannières (066, 067), colonne du Grand Puits et cascade turquoise (076), éperon avec île flottante (087, 099, 101).
- **Cohérence du récit lisible par les lieux** : la route chenal, Mbanda, Puits éteints, Grand Puits, colonne puis retour à Mbanda se suit bien ; les objectifs (« Au Grand Puits, trouver Ébène ») sont clairs.

### Chapitre 7 (Collines de fer : piste des scories, Sombe, mines, crête des paratonnerres, grand fourneau, cœur du fourneau, chambre de la foudre) : relecture des captures du parcours automatique

Source : `build/qa/chapitre7/` (111 fichiers : ≈54 répliques, ≈40 combats, 9 lieux + `journal.txt`). 44 images ouvertes (toutes les `lieu_*`, 000, 009, 033, 045, 053, 082, 087, 091, 109 et les combats les plus lourds 024-030, 036, 042-043, 048, 052, 057, 078-079, 086, 096, 099-100, 105, 108). Combats jugés sans les défenses (IA). Boîtes de dialogue non jugées (limite connue : aucune des répliques ouvertes ne les montre). 17 combats d'environ 3 Ko (003, 004, 023, 025, 028, 035, 040, 047, 050, 075, 083, 093, 097, 103…) et 031/032/039/044/080/081 sont des écrans vides ou quasi vides (transitions) : non jugés.

#### Bloquant

1. **Le Colosse de fer est un rectangle bleu-gris neutre (planche manquante) et un énorme masque bleu nuit à contour orange recouvre l'écran dans la chambre de la foudre.** 104_combat et 105_combat : une silhouette plate (tête ronde + colonne, x≈865-945, y≈25-420) tient lieu de « Le Colosse de fer », avec sa plaque ; sur 104_combat, un voile bleu nuit liseré d'orange couvre toute la moitié droite (x>840 à 1100, y 0-540) et masque l'ennemi de droite (la plaque de l'« Intendant Gile » dépasse à peine). 106-108 (même combat) à relire : 108 montre encore le rectangle seul, sans le voile. Hors combat, la même masse sombre à contour orange apparaît en plein écran : 056 (écran presque entièrement bleu nuit, seul le coin bas gauche montre le sol et la carte de Kamé « KAM »), 082 (aplat bleu nuit, liseré orange à gauche) et 109 (lieu : l'escalier avec le globe lumineux, tout le côté droit x>560 est une masse bleu nuit). Interprétation : soit le Colosse est dessiné en gros plan comme une silhouette géante (intentionnel mais illisible, sans corps peint), soit la planche du boss manque et un masque d'ombre s'affiche à la place. À vérifier. Fichiers probables : planche du Colosse dans `assets/deux_d/` (ennemi « colosse_de_fer »), rencontre de la chambre dans `data/deux_d/` (combats) et `data/deux_d/lieux/chambre_foudre.json`. Injouable en l'état pour 105 (un ennemi non visible) : à corriger avant livraison.

#### Majeur

1. **Silhouette bleue neutre dans le combat de la chambre de la foudre** : voir Bloquant 1 (même planche manquante, rappel de la règle « bleu neutre = planche manquante »).
2. **Zone rouge translucide parasite en éventail dans les lieux de mines** : 034 (La mine profonde : triangle rosé x≈520-780, y≈10-175, au-dessus de l'échelle, à côté d'une chauve-souris à demi cachée en haut x≈530-630) ; 048 (même zone en y≈10-100, x≈430-730) ; 092 (Cœur du fourneau : deux secteurs gris-rosés, x≈750-960 y≈300-430 et x≈250-520 y≈200-400). C'est le cône de vision d'un ennemi laissé visible. Idem ch5 (Majeur 3). À vérifier : intentionnel (avertissement de rencontre) ou résidu de débogage. Fichier probable : zones de rencontre dans `data/deux_d/lieux/mine_profonde.json` et `coeur_fourneau.json`.
3. **Mine profonde : bandes noires et fond hors carte** (034 et 048 : à gauche et à droite de l'échelle, deux grands aplats noirs de 300 px, bas de l'écran noir sous y≈490 sur 048). Le décor y est « une fosse » mais la caméra montre du noir pur : bande de cadre ou carte trop petite. À vérifier. Fichier : `data/deux_d/lieux/mine_profonde.json` (taille de la carte / cadrage).
4. **Combat : ennemi de droite masqué ou coupé par PARADE / ESQUIVE** : 105 (PARADE x≈1010-1130, y≈370-470 sur les jambes de l'Intendant Gile, déjà coupé par le bord droit) ; 036 (PARADE sur la chauve-souris de droite et sa plaque « Chauve-souris des g… » coupée à x≈1037-1150) ; 029 (le 2e lézard de braise B de x≈990-1050 est à moitié sous PARADE, plaque « Lézard de braise B » presque invisible). Idem ch5 (Majeur 4). Fichiers : position du dernier ennemi dans la rencontre, zone des boutons de défense.
5. **Combat : plaques de nom flottant loin du corps ou entre deux ennemis** : 076 (« Garde de forge » x≈785-905 y≈105-150 au-dessus de la mêlée, plaque « Porteur de foudre » flottante au-dessus du mur, y≈135-165, et « Arbalétrier » y≈190-235 à droite d'une silhouette mal identifiable) ; 099 (3 gardes alignés, plaques y≈110-165 pour des têtes en y≈200-230) ; 057/078/086 (plaques en y≈105-150 pour des têtes en y≈205-215) ; 100 (plaque « Garde de forge A/B » à 90 px au-dessus). Idem ch5 (Majeur 5). Fichier : ancrage vertical des plaques d'ennemi.
6. **Combat : ennemis en file superposés et semi-transparents** : 076 (3 gardes + arbalétrier en file, recouvrement 20 à 30 %, un 4e corps violet/noir derrière le premier garde ; deux gardes en fantôme, opacité ~70 %), 078 (gardes A/B superposés à 40 %, Nafi et Kamé presque collés), 099 (3 gardes identiques alignés, effet « clone »), 057 (A/B superposés à 30 %). Idem ch5 (Majeur 6).

#### Mineur

1. **Personnages minuscules dans les lieux** : 022 (Mines de la pente : groupe de 4 sprites de ~45 px devant la porte, un 5e personnage gris à x≈668 y≈60-120 collé au linteau, hors de portée) ; 046 (crête : groupe x≈1020-1110 y≈160-260, ~50 px) ; 000 (sur la piste : héros ~55 px dans un décor énorme). Échelle PNJ vs décor, déjà notée au ch5 (Mineur 1).
2. **Groupe du héros en file superposée** : 034/048 (3 sprites en file verticale sur l'échelle, légitime), 053 (file de 6 sur l'escalier, corps recouverts), 087 et 091 (4 personnages en grappe, 091 : 3 villageois + héros côte à côte sans espace). Idem ch5 (Mineur 2).
3. **Personnages sans ombre ni ancrage dans 022** : le héros violet à x≈700 y≈205-270 flotte à mi-hauteur sur le chemin (échelle du chemin discutable), à vérifier.
4. **Titre de lieu peu lisible sur fond clair/chargé** : 022 (« LES MINES DE LA PENTE » doré fin sur pierre orange, traversé par le toit de chaume), 011/009 (« SOMBE » blanc cassé sur fond de ciel jaune, sous-titre « Les Collines de Fer » ≈10 px illisible), 046/048 (bien lisible). Idem ch5 (Mineur 4).
5. **Textes de combat peu lisibles** : 029, 036, 105 (« DÉFENDEZ-VOUS / ENCHAÎNEMENT / COUP · ATTENDEZ L'IMPACT » blanc fin sur ciel clair ou sur pierre) ; « PERCÉE » et « VICTOIRE » (086, 100, 105) doré pâle sur la porte de forge ou le mur, presque invisible ; plaques d'ennemis du bord droit à 40 % d'opacité (029, 036, 099 « Porteur de foudre » coupé à droite à x≈1045-1170).
6. **Toasts superposés ou collés** : 087 (toast « Secret du roi : la lance longue » à x≈370-800 collé au toast « Les Serments sont ouverts… » x≈750-1075, chevauchement 50 px) ; 091 (« Le registre de la dette est pris » à x≈370-800 avec un 2e toast fantôme en transparence derrière, x≈750-1075). Idem ch5 (Mineur 6).
7. **Barre d'ordre de tour partiellement invisible** : 052, 078, 086 (frise d'ordre à ~20 % d'opacité, y≈20-40) en début d'action ; probable animation.
8. **Chiffre de dégâts / compteur flottant en haut à droite** (024 « 44 », 043 « 125 », 052 « 46 », 078 « 51 », 086 « 56 ») posé sur le ciel sans lien visible avec un ennemi ; mineur de lisibilité, à vérifier (compteur de score ou dégâts ?).
9. **Étiquette de nom sans corps** : 029 (« Lézard de braise B » : le 2e lézard est coupé par le bord droit et masqué par PARADE, x≈985-1050, y≈370-395) ; 099 (« Porteur de foudre » à droite, corps à moitié hors cadre) ; 105 (plaque « Le Colosse de fer » pour un rectangle).
10. **Un allié apparaît puis disparaît selon le combat** : Abena présent à 076/078/086/100 (4 cartes) mais absent en 029/036/043 (3 cartes : Kamé, Tidiane, Nafi). Cohérent si Abena rejoint à la crête (récit à vérifier : 052, première apparition avec 4 cartes). 
11. **Jour/nuit** : 076/078/086/099 : nuit au grand fourneau ; 029/030 : plein jour à la mine à ciel ouvert ; 052 : orage violet de crépuscule. Cohérent avec la progression du chapitre (jour → mine → nuit au fourneau), mais 065 (Sombe « La nuit. », carton + noir) est bon alors que 009/011 (Sombe, soleil couchant) et 000 (piste, plein jour) n'ont pas de transition lumineuse. À vérifier.
12. **Zone orange ténue en bas de l'écran** 048 (secteur orange sur le sol du premier plan en bas à gauche, x≈0-100, y≈380-540) : probablement le vignettage de la carte, à vérifier.

#### Ce qui est bien

- **Aucun contour ou liseré blanc** autour des personnages dans tous les combats et lieux relus (le seul liseré, orange, est celui du masque du Colosse : voir Bloquant 1).
- **Décors de combat superbes et variés** : mine à ciel ouvert rouge avec termitières et feux (024-030), galerie de mine éclairée aux lanternes avec wagonnets et filon d'or (036, 042, 043), crête des paratonnerres sous l'orage violet (052, 057, 099), grande cour de forge de nuit avec porte de feu (076-078, 086), fonderie en fusion (094-100), chambre de la foudre aux conduits lumineux (105). Le fond change bien avec le lieu.
- **Personnages de combat très lisibles**, tous entiers et sans bleu neutre (Kamé, Tidiane, Nafi, Abena, gardes de forge, lézards de braise, chauve-souris, hyène des scories, Mère des galeries) ; cartes d'équipe PV/énergie nettes, frise d'ordre de tour et indicateurs d'état (« Faible : Foudre », « Armure brisée 3 », « Brûlure 3 »).
- **Lieux très vivants et soignés** : Sombe de nuit (065) avec forges allumées, fumée, gibet, carton « La nuit. » propre ; grand fourneau (087, 091) avec torches, enclumes, rails ; crête (053) avec éclairs animés entre paratonnerres ; cœur du fourneau (092) avec veines lumineuses. Bandes de cinématique (009, 053, 065) nettes.
- **Pas d'écran noir en lieu** (hors fosse de la mine profonde, voir Majeur 3).

#### Résumé

1. Un bloquant : le Colosse de fer n'a pas de planche (rectangle bleu neutre) et un grand masque bleu nuit à contour orange couvre la chambre de la foudre (056, 082, 104, 105, 109) : à vérifier si c'est un gros plan voulu ou une planche manquante.
2. Majeurs récurrents : zones rouges de vision laissées visibles (034, 048, 092), PARADE/ESQUIVE par-dessus l'ennemi de droite (029, 036, 105), plaques de nom très au-dessus des corps (076, 099, 057, 078), ennemis alignés et superposés.
3. Mine profonde : grandes bandes noires à gauche et à droite de l'échelle (034, 048) : cadrage ou taille de carte à vérifier.
4. Mineurs : échelle des personnages minuscule, textes de combat pâles (PERCÉE/VICTOIRE), toasts collés (087, 091), titres sur fond clair.
5. Aucun contour blanc, aucune coupure par les bords en combat hors boss, décors de combat superbes, lieux très vivants.
6. Dialogues non jugés (boîtes absentes des captures) : à relire côté `tools/capture/` comme au ch5.

### Chapitre 8 (Forêt des Racines : Ekok, le Couvert, le Camp rebelle, le Vieux Fromager, le Ravin rouge, la Montée, le Bois sacré, la Lisière brûlée ; Pénombre) : relecture des captures du parcours automatique

Source : `build/qa/chapitre8_bois/` (103 PNG : ≈75 « replique », ≈20 combats, quelques lieux ; pas de `journal.txt`). Les fichiers s'appellent `NNN_replique` (pas `dialogue`) ; le suffixe `lieu_<id>` indique le lieu courant et peut porter sur un combat (077 `lieu_bois_sacre` est un combat). 48 images ouvertes : toutes les `lieu_*` (011, 021, 035, 042, 046, 053, 059, 061, 067, 068, 077, 102), combats 004, 006, 025, 031, 032, 044, 063, 064, 070, 071, 073, 074, 078, 079, 080, 089, et vues d'exploration 000, 007, 009, 015, 029, 033, 036, 049, 054, 057, 058, 065, 075, 084, 085, 086, 096, 098, 100, 101. Combats jugés sans les défenses (IA). Une vingtaine d'images de 3 Ko (003, 005, 024, 030, 043, 050, 062, 069, 072, 076, 081-083, 087, 088, 090-091…) sont des écrans vides de transition : non jugées. Aucune vraie boîte de dialogue ni buste dans les captures relues (seulement bandeaux d'objectif, toasts, carton « Cette nuit-là, Sika rêve. ») : dialogues non jugés.

#### Bloquant

1. **Planches ennemies manquantes : silhouettes neutres grises/bleues en combat.** 006 et 044 : « Essaim de fourmis rouges » (deux plaques) = deux petits poteaux bleu nuit à tête ronde (x≈850 et 955, y≈360-420 en 006 ; x≈1045, y≈355-410 en 044, collé sous PARADE), aucune fourmi peinte. 025 : « L'épilaireuse » (plaque x≈550-675, y≈170-200) = grande silhouette plate gris-brun avec tête ronde (x≈558-600, y≈220-420), clairement la forme neutre de repli. Règle : bleu/gris neutre = planche manquante. Fichiers probables : `assets/deux_d/` (planches « essaim_fourmis_rouges », « epilaireuse »), `data/deux_d/` (ennemis du chapitre 8). Injouable à la lecture : l'ennemi n'est pas identifiable.
2. **Grand masque bleu nuit à liseré orange qui dévore l'écran en exploration** (même défaut que ch7 Bloquant 1, ici clairement lié au récit « Pénombre/feu » : le masque grandit de 075 [Bois sacré, bord gauche, ~230 px, masque le titre « BOIS SACRÉ »] à 084/085/086 [Lisière brûlée, 85 → 290 px, mange le titre « LA LISIÈRE BRÛLÉE » et le coin du bandeau], puis 096 [moitié droite], 098 [bord droit], 036 [x<600, y 0-540] ; 029 et 084 : écran quasi entièrement bleu nuit uni, seul le coin bas gauche montre la forêt). Intentionnel (ombre qui avance ?) mais : aplat sans texture ni fumée, contour orange fin façon découpe, recouvre titre, HUD et alliés ; 2 captures sont inexploitables. À vérifier. Fichiers probables : calque de Pénombre dans `Ambience2D` / `data/deux_d/ambiances/<lieu>.json` et lieux `bois_sacre`, `lisiere_brulee`.
3. **Taches noires opaques posées sur le décor** (zones d'ambiance non peintes ou masque d'ombre) : Camp rebelle 035 (trois ellipses noires : x≈0-300 y≈290-400 sur la tente de gauche, x≈0-60 y≈140-170, x≈1040-1170 y≈140-250 sur la tente de droite, avec un rectangle plus clair net sur le bord x≈993, y 0-320 : bord de calque visible), 033 (x≈0-330 y≈390-510 et x≈1060-1170 y≈240-320), 015/057/059/058 à Ekok (tache noire x≈615-880 y≈30-90 sur le séchoir à tissus, avec un halo jaune/bleu vif derrière : le linge est surexposé et coupé net). Visuellement « trous » dans l'image. Fichier probable : zones vivantes (ombres, tissus qui flottent) dans `data/deux_d/ambiances/camp_rebelle.json` et `ekok.json` ; calque de lumière du feu / tissu mal masqué. À corriger avant livraison.

#### Majeur

1. **Tous les ennemis humains partagent la même silhouette** (garde rouge en tunique à bandoulière) : « Homme de Bakary », « Traqueur à torche », « Garde du barrage », « Archer de la Lance », « Soldat de la Lance », « Éclaireur de la Lance » (031, 063, 064, 070, 071, 073, 074, 078, 080) : mêmes corps, mêmes lances, y compris l'« Archer » avec une lance à la main. Rend l'identification des rôles impossible (archer/soldat/torche) ; seul le capitaine Zoa (077-080) est distinct. Fichier probable : planches ennemis humains dans `assets/deux_d/ennemis/`.
2. **Combat : ennemi de droite masqué ou coupé par PARADE / ESQUIVE** : 064 (PARADE sur la jambe de l'archer de droite, x≈1010-1130), 025/006 (singe de droite sous PARADE, plaque coupée au bord), 004 (3e singe sous ESQUIVE/PARADE), 031 (archer de la Lance de droite à moitié sous PARADE). Idem ch5/ch7 (« déjà corrigé » : à confirmer, les boutons sont encore recouverts en 004, 006, 031, 064 ; peut-être captures antérieures au correctif).
3. **Plaques de nom à 100-150 px au-dessus des têtes, décalées en escalier et parfois à l'écart** : 070, 073, 074 (plaques y≈135-240 pour des têtes en y≈215-245, 4 plaques en marches), 063/064 (plaques en y≈115-240 à côté d'un mur), 077/078/080 (« Éclaireur de la Lance B » x≈1000-1125, y≈215-275, collée au bord droit et coupée). Idem ch5/ch7. Fichier : ancrage vertical des plaques ennemies.
4. **Rangs d'ennemis alignés en file avec poses identiques (effet clones)** : 070 (4 gardes en ligne, mêmes poses), 063, 073, 078. Idem ch7 (Majeur 6).
5. **Obscurité de la Pénombre quasi absente des combats et des lieux** : combats de forêt (004-006, 025, 031-032, 044) en plein jour vert/orange, torches allumées mais décor éclairé (070-074), Ravin rouge (063-064) en plein soleil. La mécanique « Pénombre » (annoncée par le toast de 000 : « une faiblesse ne se montre qu'au deuxième coup, ou par la Vision ») n'a aucun marquage visuel dans l'arène ni dans l'exploration (pas de filtre sombre, pas d'icône d'état Pénombre). À vérifier : intentionnel ou voile non appliqué. Fichier : `data/climat/` / ambiance « penombre » de la région.
5b. **Obscurité excessive par endroits (fondu de nuit trop sombre)** : 059 et 058 (Ekok presque noir : luminosité ≈ 8 %, seul le titre « EKOK » et la silhouette du grand arbre devinés), 015 et 057 (sombres à ≈ 35 %, avec les taches du Majeur/Bloquant 3). Si 059 est un fondu entre le crépuscule et le carton « Cette nuit-là, Sika rêve. » (102), c'est normal ; sinon trop sombre, à vérifier.

#### Mineur

1. **Personnages minuscules dans les lieux** : 000, 007, 009, 011, 046, 067, 068, 100 (groupe de 3 sprites de ~50-90 px, ≈ 1/6 de la hauteur d'écran) ; 021/042/053 (3 sprites de 40-60 px sur le grand sentier du Couvert, parfois à moitié cachés par un feuillage : 021 x≈25-200, 042 x≈1060-1130 collés au bord droit). Idem ch5 (Mineur 1).
2. **Groupe du héros en colonne superposée** : 000, 007, 009, 046, 068, 075, 085, 098, 100, 101 (Sika, Ndèye, Coumba en file verticale, corps qui se recouvrent). Légitime en suivi, mais Coumba (derrière) cache Ndèye. Idem ch5 (Mineur 2).
3. **Barres noires de cinématique irrégulières** : 007, 009, 033, 036, 054, 075, 085, 086, 100, 101 (bande noire de ~10-20 px en haut/bas) mais 011, 046, 053, 061, 067, 068 sans bandes ; 100/101 bande de 20 px. Probablement le même cadrage que pour une cinématique ; à vérifier que les bandes ne sont pas conservées après la fin.
4. **Bandeau d'objectif coupé en haut** : 065 (« OBJECTIF » coupé sous la barre noire, texte « Remonter à Ekok, puis prendre la montée, au sud » partiellement sous l'en-tête y≈10-60) ; 096 (carte du bandeau dépassant en haut à gauche). Idem ch7.
5. **Titre de lieu peu lisible ou masqué** : « EKOK » blanc cassé fin sur sol orange clair (011, 007, 009, 054, 057), « BOIS SACRÉ » coupé par le masque (075), « LA LISIÈRE BRÛLÉE » partiellement masqué (085) ; sous-titre « La Forêt des Racines » ≈ 10 px illisible. Idem ch5/ch7.
6. **Flocons/étoiles blancs de particules en combat très fournis** : 031 (≈ 150 étincelles blanches sur tout le groupe, « PARFAIT » x4 superposés x≈85-490 y≈100-145), 004, 077 (étoiles sur les ennemis), 080. Lisibilité du combat réduite pendant les contre-attaques ; « PARFAIT ! » répété en quadruple illisible.
7. **Textes de combat peu lisibles** : « DÉFENDEZ-VOUS / ENCHAÎNEMENT / COUP · ATTENDEZ L'IMPACT » blanc fin sur feuillage (004, 025, 044, 064, 071, 074) ; « PARFAIT ! » et « VICTOIRE » (032) doré pâle sur la forêt, presque invisibles.
8. **Frise d'ordre de tour à opacité variable ou coupée** : 071 (≈ 15 %), 080 (≈ 25 %, chiffre « 56 » flottant), 089 (≈ 25 %), 077 (≈ 30 %), 025 (absente). Idem ch7 (Mineur 7), probablement animation.
9. **Chiffres de dégâts flottants en haut à droite sans lien visible** (077 « 57 », 080 « 56 », 089 « 47 », 079 « 29 / 34 / 36 ») : idem ch7 (Mineur 8). 079 : le mot « Ralenti » gros et blanc au-dessus du ciel est en plus peu clair.
10. **Écran sans vie / décor vide** : 021, 042, 053 (le Couvert : grands aplats de sol orange sans PNJ, ni faune, ni objet, seulement des lucioles) ; 046 (Vieux Fromager : sentier vide, aucun fromager) ; 068 (La Montée) sans PNJ ; 007/009/011 (Ekok) : village sans habitants visibles (PNJ de 054/057 minuscules). Les lieux sont peints mais sans âme vivante à l'écran. À vérifier avec `data/deux_d/lieux/*.json` (PNJ placés).
11. **Cohérence du récit / décors** : le Camp rebelle (035) est en plein jour orangé alors que 102/101 racontent la nuit d'Ekok juste après (carton « Cette nuit-là, Sika rêve. ») ; la suite jour → feu → nuit n'est pas annoncée dans le chapitre (000 matin, 007 midi, 029/036 navy, 054 jour, 101 jour avec carton nuit). À vérifier : les transitions de lumière, et que « Cette nuit-là » s'affiche sur un fond de nuit (ici 102 est assombri à ≈ 50 %, pas vraiment nuit).
12. **Effets de feu étranges en combat** (078 : flammes orange flottantes en l'air à x≈395-545 y≈230-310 ; 079 : flaque lumineuse bleue au sol sous les ennemis) : probablement effets de technique, à vérifier.
13. **Allié Yandé à PV bas persistant** (166/348 dès 077 puis 166/166 en 031 : valeurs incohérentes entre combats, 166 sur 166 ; 031) : à vérifier côté données de l'équipe.

#### Ce qui est bien

- **Aucun contour ou liseré blanc** autour des personnages dans tous les combats et lieux relus ; aucun personnage coupé par le bord hors ennemis de droite et plaques.
- **Fonds de combat superbes et variés** : clairière sacrée aux totems et stèle gravée (077-080), Ravin rouge avec barrage et cascade (063-064), village sur pilotis (025, 031-032, 044), grand tronc moussu (004-006), escalier de pierre aux torches (070-074), lisière en feu avec fumée (089). Les couleurs vont bien avec le lieu.
- **Lieux très soignés et chauds** : Ekok (village, tissus, calebasses, grand baobab avec ombres animées), Le Couvert et Le Vieux Fromager (racines, lucioles), Le Ravin rouge (cascade et falaise, lueur dorée), La Montée, Le Camp rebelle (feu, tentes, lanternes), la Lisière brûlée (fumée, braises, souches : très forte atmosphère en 084/085/098).
- **Personnages de combat lisibles et entiers** (Sika, Ndèye, Coumba, Yandé, capitaine Zoa, Bakary) ; cartes d'équipe PV/énergie nettes, états (Brouille, Ralenti), cercle de défense, jauge « TENIR 15/25 » du combat de la lisière.
- **Bandeaux et objectifs propres** (« Pénombre : une faiblesse… », « Soigner les blessés du camp », « Tenir »), carton de rêve sobre.
- Pas d'écran noir en lieu (hors fondus 059/058).

#### Résumé

1. Trois bloquants : planches manquantes (essaim de fourmis rouges 006/044, « L'épilaireuse » 025 = silhouettes neutres), masque bleu nuit à liseré orange qui avale titre et HUD (075-086, 096, 098, 036, 029), taches noires opaques sur les tentes et le séchoir (035, 033, 015, 057, 059).
2. Majeurs : tous les ennemis humains sont le même corps rouge, PARADE/ESQUIVE couvre encore l'ennemi de droite (004, 006, 031, 064), plaques en escalier loin des têtes, files de clones.
3. La Pénombre n'a aucune marque visuelle (forêt en plein jour dans les combats) alors que 058/059 sont presque noirs : à vérifier.
4. Mineurs : sprites minuscules en colonne, barres noires irrégulières, titres peu lisibles, particules et « PARFAIT » x4 trop denses, lieux sans PNJ visibles, incohérence de lumière nuit/jour.
5. Aucun contour blanc, aucun personnage coupé hors ennemis de bord ; fonds de combat et lieux superbes (Ekok, Ravin rouge, Lisière brûlée).
6. Dialogues non jugés (aucune boîte avec buste dans les captures) : à relire côté `tools/capture/` comme ch5/ch7.

### Chapitre 9 (Grand Fleuve, crue : Itôndo, la Mangrove, les Îles basses, le Gué des hippopotames, l'île aux Palétuviers, le Campement des sauniers, les Vannes) : relecture des captures du parcours automatique

Source : `build/qa/chapitre9/` (66 PNG + `journal.txt` : ≈ 17 écrans vides de 3 Ko = rideau de transition, non jugés ; ≈ 49 images utiles). 46 images ouvertes : lieux 005, 008, 021, 031, 043, 051, 054 ; vues d'exploration/« dialogue » 004, 006, 007, 020, 030, 042, 044, 045, 050, 052, 053 ; combats 001, 003, 010, 011, 013, 014, 016, 017, 018, 019, 023, 024, 025, 027, 028, 029, 033, 034, 035, 037, 039, 040, 041, 048, 056, 057, 059 ; vraie boîte de dialogue : 049 seule. Les noms de fichier « dialogue » sont presque tous des vues d'exploration sans boîte. Combats jugés sans les défenses (IA). Le masque bleu nuit à liseré orange de 045 est le rideau d'encre : pas un défaut.

#### Bloquant

1. **Planche manquante : « Nuée de moustiques » = silhouette bleu nuit neutre (poteau à tête ronde).** 003 (A, B, C : trois poteaux, B et C sous le bouton PARADE/ESQUIVE), 013 (une nuée à x≈835, y≈335-415), 037 (« Nuée de moustiques B », x≈1065, y≈335-415). Aucun insecte peint. Fichiers probables : `assets/deux_d/` (planche « nuee_moustiques »), `data/deux_d/` (ennemis du chapitre 9). Ennemi illisible : à corriger avant livraison.

#### Majeur

1. **Tous les humains hostiles partagent le même corps** (tunique rouge à bandoulière, lance) : « Harponneur de la Lance » (010, 011, 013), « Archer de la Lance A/B » (013, 014, 056-059), « Garde de Modou » (048, 056, 059). Un archer tient une lance ; seul Modou (048) est distinct. Idem ch8 (Majeur 1). Fichier : planches ennemis humains.
2. **Ennemi de droite caché ou coupé par PARADE/ESQUIVE** : 003 (nuées B et C), 016 (crocodiles sous PARADE), 017 (crocodile sous PARADE), 027 (grand crocodile et plaque sous les boutons). Idem ch5/ch7/ch8 (« déjà corrigé » : à confirmer).
3. **Plaques de nom éloignées des ennemis et en escalier** : 010 (plaques à y≈135-160 pour des têtes à y≈210-240), 013 (4 plaques en marches, une collée sur la nuée), 016 (plaque « Hippopotame furieux » à x≈815-935, bien au-dessus et à droite du corps ; « Crocodile A/B » flottent loin de leurs bêtes), 023 (plaque « Crocodile C » à x≈1005-1125, y≈220 pour un crocodile à y≈400), 027/029 (« Le Grand Crocodile d… » tronquée, loin de l'animal). Idem ch8 (Majeur 3).
4. **Crocodiles minuscules** (001, 003-025 : ≈ 100 px de long, ≈ 25 px de haut, contre ≈ 220 px pour un héros ; 001, 018, 023, 024) : à peine visibles, plaques disproportionnées. Le « Grand Crocodile » (027-029) est correct. Taille d'ennemi incohérente d'un animal à l'autre (hippopotame énorme en 016/034). Fichier : échelle des planches « crocodile ».
5. **Éclats noirs parasites dans l'arène** : petit triangle/éclat noir posé au sol à x≈278, y≈320-400 devant Tidiane, présent de 037 à 059 (039 : deux éclats ; 048-059 : un seul) ; 017 : disque noir plein x≈475, y≈290 plus trois éclats noirs entre les alliés (x≈210-285, y≈300-400). Ressemble à des restes de projectile ou de planche d'arme (lance de Pa Eboa/Ekwalla ?). À vérifier ; fichiers probables : planche d'attaque de Tidiane ou de Pa Eboa, effets `data/deux_d/` de contre-attaque.
6. **Crue peu ou pas visible** : 030 (« Le gué. La crue monte. ») mais 031 et tous les combats de gué (033-041) montrent un sol sec et sablonneux, un gué à pierres bien dégagées et un petit bassin de boue ; les Îles basses (021) ont de l'eau mais pas de montée visible entre captures ; les Vannes (053/054) montrent une cascade, pas de crue. La mécanique « crue » (annoncée par 007 : « Si l'eau monte, tu recules d'un pas ») n'a aucune marque visuelle (niveau d'eau, flaque qui avance, état de terrain). À vérifier : intentionnel ou voile non appliqué. Fichier : `data/climat/` (grand_fleuve), `data/deux_d/ambiances/gue_hippopotames.json`.

#### Mineur

1. **Zones rouges de vision visibles** : 053, 054 (Les Vannes : grand triangle/éclat rouge translucide autour de la tête de colonne, x≈460-790, y≈20-200 ; en plus un rectangle d'eau plus clair à bord net x>815, y≈170 : bord de calque d'écume visible). Idem ch8.
2. **Plaque « Garde de Modou » et plaque de l'Archer en escalier et collées au bord** (056 : « Archer de la Lance B » x≈980-1105 y≈200 coupée par le bord droit ; 059 : « Harponneur de la Lan… » tronquée, x≈1040-1165). Idem.
3. **Texte de narration attribué au buste de Kamé** : 049 (seule vraie boîte : buste de Kamé à gauche, nom « Kamé », texte « (Au campement de… » en cours de frappe). Le texte entre parenthèses est une didascalie du narrateur, pas une réplique de Kamé ; l'autre côté du journal montre la même chose en 004 (« (Au bout du marché, Sahko… »). Boîte : buste lisible, regard vers la droite, héros à gauche non gênés, boîte haute ≈ 130 px, scène encore visible : mise en scène correcte, à part l'attribution.
4. **Incohérence jour/nuit** : 045 et 048 sont de nuit (île aux Palétuviers, rideau puis combat nocturne), mais 050-052 (Campement des sauniers) sont en plein jour orangé alors que le journal parle de « ce soir » (050) et de « de nuit, sans lanterne » (053, Vannes en jour bleu). 056-059 (Vannes) sont au crépuscule. La suite jour → nuit → jour → crépuscule n'est pas annoncée. À vérifier : moment réglé par lieu.
5. **Personnages minuscules en exploration** (004-008, 020, 021, 031, 043, 050-054 : trois sprites de ≈ 60-90 px, 1/6 de la hauteur d'écran) et colonne verticale superposée (corps qui se recouvrent, 005, 007, 021, 031, 043). 053/054 : seule la tête de colonne est lisible. Idem ch5/ch8.
6. **Barre noire en bas sur l'exploration** : 004 (≈ 50 px noirs sous l'image, y>487) ; barres de cinématique irrégulières (005, 006 sans barre). Idem ch8 (Mineur 3). Vérifier qu'elles disparaissent en fin de scène.
7. **Titre de lieu peu lisible** : « ITÔNDO » blanc fin sur planches claires (004, 005), « LA MANGROVE » sur feuillage (007, 008), « LE CAMPEMENT DES SAUNIERS » sur sel et pierres (050-052), sous-titre « Le Grand Fleuve » ≈ 10 px illisible. Idem ch5/ch8.
8. **Étincelles et « PARFAIT ! » trop fournis ou flous en combat** : 033 (≈ 40 étincelles sur les hippopotames), 039, 056 (≈ 30), 019 ; « PARFAIT ! » et « CONTRE-ATTAQUE » en blanc transparent sur le ponton (013, 017). Idem ch8 (Mineur 6/7).
9. **Frise d'ordre de tour et boutons PARADE/ESQUIVE à opacité variable** (013, 014, 016, 017 : PARADE à ≈ 30 %) : probablement animation. Idem ch7/ch8.
10. **Rangs d'ennemis en file, mêmes poses (effet clones)** : 010/011 (deux harponneurs identiques), 056/059 (trois gardes alignés), 034 (deux hippopotames collés, un cache à moitié l'autre), 023/024 (trois crocodiles en file). Idem ch8 (Majeur 4).
11. **Hippopotame rouge brique en 037** (teinte rouge pleine) : peut être l'état « furie » ; à vérifier, rien ne l'explique à l'écran.
12. **Lieux sans vie** : Îles basses (021, 020), Gué (031), Campement des sauniers (050-052), Les Vannes (053-054) : aucun PNJ, tas de sel ou activité visibles en dehors du groupe ; la fumée/lucioles légères sont présentes. 005 Itôndo : 4 PNJ minuscules (dont un sans visage lisible) sur un grand marché. À vérifier : `data/deux_d/lieux/*.json` (PNJ placés).
13. **Journal vs captures** : `journal.txt` annonce 042 « dialogue » alors que 042-044 sont le fondu vers la nuit d'Itôndo (pas de boîte) ; les dialogues jugés se limitent à 049.

#### Ce qui est bien

- **Aucun contour ou liseré blanc** autour des personnages ni des ennemis peints (humains, hippopotames, silure, crocodiles) ; aucun héros coupé.
- **Fonds de combat superbes et cohérents avec le lieu** : ponton et mangrove verte (010-019), village de pêcheurs sur pilotis avec marigot (023-029), gué doré aux pierres plates et baobab (033-041), mangrove de nuit aux lucioles (048), vannes en pierre et cascades au crépuscule (056-059).
- **Lieux très soignés** : Itôndo (marché sur pilotis, filets, pirogues, tissus, reflets animés), La Mangrove, Les Îles basses (nénuphars, roseaux), Le Campement des sauniers (carrés de sel, pierres, eau animée) et Les Vannes (cascade, vannes en bois).
- **Bestiaire grand format réussi** : hippopotame (016, 033-034), Grand Crocodile (027-029), Grand Silure (039-041) bien peints et lisibles.
- **Interface de combat nette** : cartes Kamé/Tidiane/Nafi/Abena (puis Pa Eboa et Ekwalla) PV/énergie lisibles, états (Ralenti, Paralysie, Bouclier), objectif « REJOINDRE LES PIROGUES 1/3 » (048), jauge « TIENT SA PLACE DANS LE GUÉ » (037) ; transitions par rideau sobres (042-045).
- **Boîte de dialogue (049) correcte** : buste net, nom en cartouche, texte lisible, scène visible au-dessus.

#### Résumé

1. Un bloquant : la « Nuée de moustiques » est une silhouette bleu nuit neutre (003, 013, 037), planche ennemie manquante.
2. Majeurs : humains hostiles tous identiques, ennemi de droite masqué par PARADE/ESQUIVE, plaques en escalier loin des corps, crocodiles minuscules, éclats noirs parasites dans l'arène (037-059, 017) à vérifier, crue invisible.
3. Mineurs : zones rouges et bord de calque aux Vannes, jour/nuit incohérent (sauniers en plein jour alors que c'est « ce soir »), sprites minuscules en colonne, barre noire, titres peu lisibles, particules denses, lieux sans vie.
4. Aucun contour blanc ; fonds de combat et lieux superbes (Itôndo, Gué, Vannes) ; bestiaire de rivière très réussi.
5. Une seule vraie boîte de dialogue (049) : correcte, mais didascalie attribuée au buste de Kamé.
6. À vérifier côté code : planche « nuee_moustiques », échelle des crocodiles, éclats noirs d'arène, marque visuelle de la crue.

### Chapitre 10 (Hautes Terres : sentier des falaises, Mbéhla, la Vallée des bergers, les Bergeries de pierre, les Falaises des aigles, la Pierre du serment, la Tour de Mvondo) : relecture des captures du parcours automatique

Source : `build/qa/chapitre10/` (56 PNG + `journal.txt` : 12 écrans vides de 3 Ko = rideau de transition, non jugés ; 44 images utiles). 40 images ouvertes : lieux 007, 010, 019, 032, 041, 048, 053, 055 ; vues d'exploration/« dialogue » 006, 008, 009, 018, 030, 031, 040, 047, 049, 050, 051, 052, 054 ; combats 001, 003, 004, 005, 012, 013, 015, 016, 021, 023, 025, 028, 034, 035, 037, 039, 044, 045, 046. Aucune vraie boîte de dialogue avec buste dans les captures : les fichiers « dialogue » sont des vues d'exploration (cartons d'objet « Trouvé : Baume ×2 », « Trouvé : Remède »). Dialogues non jugés. Combats jugés sans les défenses (IA).

#### Bloquant

1. **Taches noires opaques posées sur le décor de Mbéhla** (même défaut que ch8 Bloquant 3) : ellipses noires pleines sur la maison aux tissus colorés et sur les lampes : 006/007/008 (x≈930-1040, y≈85-260 sur le mur d'osier, à côté de la lampe), 047 (x≈0-170, y≈95-280 sur le séchoir d'herbes et x≈975-1045, y≈460-530 en bas), 049 (x≈0-175, y≈100-185 ; x≈970-1030, y≈390-430), 050 (x≈155-335, y≈170-265 ; x≈1085-1160, y≈435-500), 051 (x≈655-745, y≈365-480 sur les herbes), 055 (x≈55-235, y≈230-305 ; x≈990-1060, y≈460-540). Ce sont des trous noirs, avec un halo lumineux vif juste à côté : calque de lumière ou d'ombre mal masqué. Fichier probable : zones vivantes de `data/deux_d/ambiances/mbehla.json` (lampes, tissus qui flottent). À corriger avant livraison : visible dans 13 captures sur 44.

#### Majeur

1. **Tous les humains du clan sont le même corps** (collecteurs : 015, 016 : quatre « Collecteur du clan A-D » identiques, torse rouge à bandoulière, mêmes poses, lances en rang). Idem ch8/ch9 Majeur 1 (« idem »). Les « Collecteurs » sont de plus presque identiques aux gardes de la Lance du ch9.
2. **Ennemi de droite caché par PARADE/ESQUIVE** : 003 (Aigle noir B à moitié sous PARADE, x≈1020-1050), 015 (4e collecteur partiellement sous PARADE), 016, 044 (bélier C sous PARADE, plaque coupée), 046 (bélier de droite coupé par PARADE), 037 (Lycaon sous PARADE). Idem ch5/ch7/ch8/ch9.
3. **Ennemis entassés ou superposés en file indienne** : 028/029 (quatre lycaons des neiges collés les uns aux autres, corps qui se recouvrent, plaques A/B/D/C en escalier à y≈185-285), 044/045 (trois béliers collés bord à bord), 003 (bélier, aigle noir A et B enchevêtrés), 034 (deux aigles et un lycaon qui se chevauchent). Effet « clones » et lisibilité réduite. Idem ch8 (Majeur 4).
4. **Plaques de nom à distance des têtes, en escalier, parfois à l'écart** : 001 (plaques « Bélier sauvage A/B » à y≈200-250 pour des têtes à y≈310), 003 (3 plaques à y≈200-250), 012 (plaques « Lycaon des neiges A/B/C » à y≈245-285 pour des têtes à y≈350), 015 (plaque « Collecteur du clan B » à x≈380-505, pas au-dessus de son corps), 021/023 (idem lycaons), 034 (4 plaques : « Aigle noir A » à x≈715-835 y≈208 pour un aigle à y≈290-400), 044 (plaques en marches). Idem ch8 (Majeur 3).
5. **Plaques d'ennemis très pâles et peu lisibles** : 012 (« Lycaon des neiges A/B/C », « Brouille » à ≈ 40 % d'opacité sur la prairie), 021 et 023 (de nuit, plaques ≈ 35 % sur le sol clair), 035 et 046 (« Bélier sauvage B/C », « Aigle noir B », « Brouille »). Lecture difficile des PV et des états.
6. **Menhir et Pierre du serment absents de l'exploration à l'arrivée** : 040/041 (« La Pierre du serment ») montrent seulement une prairie, des dalles et un tas de pierres sombres ; le monolithe n'apparaît qu'en 054 (au sud, plus loin). Le combat du lieu (044-046) montre au contraire une clairière de menhirs. À vérifier : positions de caméra ou lieu bien séparé (`data/deux_d/lieux/pierre_serment.json`).

#### Mineur

1. **Zones rouges de vision visibles** : 019 (Les Bergeries de pierre : grand parallélogramme rouge translucide en haut à droite, x≈730-1000, y≈50-200), 032 (Les Falaises des aigles : zone rouge x≈430-760, y≈0-110), 031 (idem, x≈430-730), 010 (traces rouges sur le chemin à gauche). Idem ch8/ch9.
2. **Personnages minuscules en exploration** (006-009, 018, 030, 040-041, 053-054 : trois sprites de ≈ 50-70 px, soit 1/8 de la hauteur d'écran, surtout sur le grand tapis de la Tour de Mvondo 052/053 et au sommet des falaises 031/032) et colonne verticale superposée (Sika, Ndèye, Coumba presque l'un sur l'autre, 007, 008, 031, 032, 051, 053). Seule la tête de colonne est lisible.
3. **Tamo, compagnon de l'équipe, absent de l'exploration** : le combat affiche quatre membres (Sika, Ndèye, Coumba, Tamo, 012-016) mais les vues d'exploration (019, 031, 032, 040, 047-055) montrent trois sprites. À vérifier : Tamo n'est pas posé comme suiveur après 012.
4. **Neige/flocons dans une pièce fermée** : 052, 053 (La Tour de Mvondo, intérieur : particules blanches sur le tapis et le parquet) : l'effet de neige de la région n'est pas coupé à l'intérieur. Fichier : `data/deux_d/ambiances/tour_mvondo.json` / climat « hautes terres ».
5. **Barres noires de cinématique irrégulières** : 006 (≈ 60 px en bas, y>478), 010, 040 (≈ 10 px en haut/bas), 041, 054 (bande de ≈ 10 px) mais 019, 031, 032, 051 sans barres. Idem ch8 (Mineur 3).
6. **Titre de lieu peu lisible** : « MBÉHLA » blanc fin sur mur clair (006-008, 047), « LES BERGERIES DE PIERRE » sur prairie orange (018-019), « LA PIERRE DU SERMENT » sur herbe dorée (040, 041), sous-titre « Les Hautes Terres » ≈ 10 px. Idem ch5/ch8.
7. **Nuit/jour peu annoncée** : Bergeries 018/019 en soleil couchant orange, puis les combats 021-029 en pleine nuit lunaire verte sans transition capturée ; Mbéhla (047-049) passe de jour à une demi-teinte bleutée puis presque noire (048 : écran quasi noir, ≈ 8 % de luminosité, seul le titre visible), censé être la nuit de neige de l'arrivée des soldats (`journal` 047). À vérifier : le fondu 048 est un fondu au noir transitoire ; sinon trop sombre.
8. **« PARFAIT ! » et « CONTRE-ATTAQUE » en transparence sur le décor** (015, 037, 044 : x≈85-215, y≈55-95 ; « CONTRE-ATTAQUE » doré pâle sur les rochers, presque invisible). Idem ch8 (Mineur 6/7).
9. **Frise d'ordre de tour et boutons PARADE/ESQUIVE à opacité variable ou frise sur le ciel** (001, 003, 005, 013 : frise ≈ 30-60 %, 005 quasi invisible) ; probablement animation. Idem ch7/ch8.
10. **Étincelles blanches très denses en combat** (001 : ≈ 25 étincelles sur les béliers, 005 : ≈ 25 sur l'aigle tombé). Idem ch8 (Mineur 6).
11. **Fin du combat de vallée : Coumba à 0 ÉN. (013) puis 5-20 ÉN. (003, 039)** et Tamo à PV bas persistants (187/187 puis 261/434, 187/263) d'un combat à l'autre : valeurs d'énergie et de PV incohérentes entre captures ; à vérifier côté données de l'équipe.
12. **Lieux sans vie** : Vallée des bergers (009, 010 : un seul berger, minuscule, en haut à droite), Falaises des aigles (031/032 : plumes seulement), La Tour de Mvondo (052/053 : pièce vide, aucun livre ou savant animé ; seul le brasero bouge). À vérifier : PNJ placés.
13. **Cohérence du récit** : 018/030 (le journal annonce « Les lycaons viennent la nuit », puis la nuit arrive bien en 021-029 : cohérent) ; mais 031 (« Des aigles noirs. Ils regardent celui qui saigne le plus ») et 034 (aigles noirs A/B avec un lycaon) mêlent lycaons et aigles dans la même rencontre : le monde des Falaises mélange deux bestiaires, à confirmer comme voulu.

#### Ce qui est bien

- **Aucun contour ou liseré blanc** autour des héros ni des ennemis (béliers, aigles, lycaons, collecteurs) ; aucun héros coupé.
- **Fonds de combat superbes et cohérents** : corniche des falaises au ciel rose (001-005), village de pierre en terrasses au crépuscule (012-016), prairie de givre sous la lune (021-029), aire du nid d'aigle (034-039), clairière aux menhirs gravés (044-046). Variété et couleurs de qualité.
- **Héros très lisibles en combat** : Sika (manteau de laine), Ndèye (archère), Coumba (grande, en blanc), Tamo ; cartes PV/énergie nettes, états (Ralenti, Brouille) et jauges clairs.
- **Bestiaire soigné** : béliers, aigles noirs aux ailes déployées, lycaons au pelage tacheté, Grand Lycaon (037, 039) très réussis.
- **Lieux chauds et soignés** : Mbéhla (pierres, tissus, braseros, bancs), Vallée des bergers (murets, ruisseau, lucioles), Bergeries (foyer, fougères), Falaises (plumes, aplats ocres), Tour de Mvondo (livres, papiers, braseros).
- **Interface propre** : cartons d'objet « Trouvé : Baume ×2 / Remède », titre et sous-titre de lieu cohérents, joystick et bouton menu en place.

#### Résumé

1. Un bloquant : taches noires opaques sur Mbéhla (lampes et tissus), présentes dans 13 captures (006-008, 047-051, 055).
2. Majeurs : collecteurs tous identiques, ennemi de droite masqué par PARADE/ESQUIVE, lycaons et béliers entassés en file, plaques loin des têtes et très pâles, Pierre du serment absente à l'arrivée.
3. Mineurs : zones rouges de vision, sprites minuscules en colonne, Tamo absent de l'exploration, neige indoor, barres noires, titres peu lisibles, fondu presque noir en 048, lieux vides.
4. Aucun contour blanc ni personnage coupé ; fonds de combat et bestiaire (aigles noirs, lycaons) très réussis.
5. Aucune vraie boîte de dialogue dans les captures : dialogues non jugés.
6. À vérifier côté code : `ambiances/mbehla.json` (taches noires), position des plaques ennemies, état de Tamo en exploration, effet de neige en intérieur.

### Chapitre 11 (le gué : la Rive est, la Rive ouest, le Gué des Deux Rives, combat des jumeaux, Kouassi) : relecture des captures du parcours automatique

Source : `build/qa/chapitre11/` (46 PNG ; 10 écrans vides de 3 Ko = rideau de transition, non jugés : 001, 004, 007, 012, 016, 022, 023, 029, 030, 038 ; 36 images utiles, toutes ouvertes). Lieux : 000, 010, 011, 021, 037 ; vraies boîtes de dialogue : 028, 036, 044 (037 : boîte en fondu) ; le reste = combats. Combats jugés sans les défenses (IA). Le masque bleu nuit de 021 (« Rive est. » en fondu) est le rideau/fondu de lieu : pas un défaut.

#### Bloquant

1. **Planche manquante : « L'archère du sanctuaire » = silhouette bleu nuit neutre (poteau à tête ronde).** 024 (bleu uni, x≈980-1010, y≈240-415), 025 (même poteau, devenu mauve sous les étincelles), 026 (sous PARADE/ESQUIVE) ; le poteau reste présent en 027. Aucune archère peinte, alors que la guérisseuse voisine (« La guérisseuse au co… ») est bien peinte. Fichiers probables : `assets/deux_d/` (planche de l'ennemi « archère du sanctuaire »), `data/deux_d/` (rencontre du Gué, partie « sanctuaire »).

#### Majeur

1. **Disque noir plein parasite dans l'arène** : 003 (x≈548, y≈303, collé au bout de la lance de Nafi), 005 (même disque, x≈320, y≈290 devant Tidiane), 017 (x≈541, y≈293, entre Sika et l'éclaireur). Aussi petits éclats/pointes noirs au sol derrière les alliés (002, 003, 005, 008, 009 : x≈210, y≈320-385, deux pointes de lance qui ne bougent pas). Même défaut qu'aux ch9 et ch14 ; ressemble à une planche de projectile/arme non nettoyée. Fichiers probables : effet de projectile ou planche d'arme du héros (`data/deux_d/` effets, `assets/deux_d/`).
2. **Héros ou allié coupé net par un bord vertical** : 006 et 009 (x≈728 : un allié de profil coupé au bord, bande verticale nette à y≈300-410, derrière Kamé en avancée). Calque de planche recadré trop serré pendant l'animation « avance vers l'ennemi ». À vérifier : seulement pendant l'attaque ? Fichiers probables : planche du héros (cadre d'animation de marche), clipping du conteneur de combat.
3. **Les « jumeaux » ne se distinguent pas d'une copie des héros** : 032-036, « Le chasseur » et « Le garde du chasseur » réutilisent les corps de Nafi (tunique violette) et de Tidiane (pagne vert), sans variante de couleur ni accessoire. Peut être voulu (miroir), mais l'écran ne l'explique pas ; en 002/003 les héros ont les mêmes visages. À vérifier avec le récit. Fichiers probables : `data/deux_d/` (ennemis `chasseur`, `garde_chasseur`).
4. **Ennemi de droite caché sous PARADE/ESQUIVE** : 026 (archère sous le bouton PARADE), 009/037-style en 042 (Kouassi et son éclaireur collés au centre, plaque de l'éclaireur grisée). Idem ch9 Majeur 2.

#### Mineur

1. **Plaques de nom hautes et en escalier** : 002 (éclaireur B et archer à y≈120-165 pour des têtes à y≈210), 005, 008 (plaque « Chacal d'orage B » flottant à droite), 013, 036 (plaque « Le chasseur » seule à y≈120), 042 (trois plaques à des hauteurs différentes). Idem.
2. **Zones rouges de vision visibles** : 000 (La Rive est : deux grands triangles rouges translucides x≈750-1070, y≈40-310 sur les roseaux, plus deux chacals et deux gardes minuscules). Idem ch8/ch9.
3. **Texte narratif attribué à un buste** : 028 (buste et cartouche « Kamé », texte « (Elle esquive comme je l'aurais fait. », parenthèse ouvrante non fermée à l'écran) ; 036 (cartouche « Sika », « (Il tombe. Le cordon, à mon cou, se tend.) » : pensée, sans buste, boîte sans portrait, bouton « > » correct). Idem ch9 Mineur 3. La boîte 028 conserve la frise d'ordre de tour et la plaque ennemie au-dessus : mise en scène de dialogue encore en mode combat (à vérifier : voulu ?).
4. **Boîte de Kouassi mal éclairée en 037** : texte « Deux. Essomba » (virgule/point final absents : phrase en cours de frappe), tout l'écran assombri (fondu), buste à droite correct. Ne juger qu'une fois le fondu fini (044 est net : buste lisible, texte « Ce n'est que partie remise. Au palais, » en cours de frappe).
5. **Kouassi et sa troupe superposés** : 042 (Kouassi se met devant l'éclaireur : deux corps qui se recouvrent, éclaireur à moitié masqué), puis 040 : l'archer de Kouassi n'a pas de barre de vie lisible. Idem ch8 (entassement).
6. **Ennemis en file, mêmes poses** : 002 (deux soldats identiques), 003, 040 (trois soldats à la lance alignés, même corps rouge à bandoulière), 042. Idem ch9 Majeur 1 : tous les humains hostiles partagent le même corps.
7. **Chacals d'orage minuscules** (005, 008, 017) : ≈ 95 px de long, ≈ 55 px de haut contre ≈ 190 px pour un héros ; plaques plus grandes que la bête. Idem ch9 Mineur crocodiles.
8. **Personnages minuscules en exploration, colonne superposée** : 010, 011 (Rive ouest : trois sprites de ≈ 60-80 px, corps qui se recouvrent), 021, 037. Barre noire en bas de 011 (≈ 55 px sous y≈485) et de 010 (barre irrégulière). Idem ch9 Mineur 5/6.
9. **Cadre de lieu sombre de la Rive ouest** : 010/011 très assombrie (vignette brune), joystick et sprites peu lisibles. À vérifier : voulu (ambiance du moment).
10. **Titre de lieu peu lisible** : « LA RIVE EST », « Le Gué des Deux Rives » (≈ 10 px) sur roseaux/roches claires (000, 010). Idem.
11. **Étincelles trop denses** : 009 (≈ 40), 034, 042, 043 (neige d'étincelles sur toute l'arène sans attaque visible). Idem ch9 Mineur 8.
12. **Liste de tour avec lettres N/Y/C et portraits mêlés** (015, 017, 018, 019, 032, 034) : initiales de frise lisibles mais mélange portraits/lettres incohérent (certains portraits manquants → lettre de repli). À vérifier : `data/deux_d/` portraits d'ennemis (« N », « Y », « C » = Nafi, Yandé, Coumba, ennemis sans portrait ?).
13. **Équipes au nom incohérent avec le sprite en ch11 / ch14** : 042 la femme à robe blanche porte le nom « Alma », alors qu'aux 017-035 la même silhouette porte « Coumba » ; équipe 1 : Kamé/Tidiane/Nafi/Abena, équipe 2 : Sika/Ndèye/Coumba/Yandé, équipe 3 : Kamé/Alma/Tidiane/Ndèye. À vérifier : planche partagée entre héros ou vrai changement d'équipe.
14. **Fin de partie** : 045 (« Fin de la partie II. » en gris pâle, à peine lisible, sur un décor de nuit avec foyer vide et trois sprites minuscules) ; le Gué en 044/045 n'est pas le même moment que 042-043 (jour crépusculaire → nuit) sans transition annoncée.

#### Ce qui est bien

- **Aucun contour ou liseré blanc** autour des héros ni des ennemis ; aucun personnage de combat coupé hors problème 006/009.
- **Fonds de combat très réussis et cohérents** : savane au fleuve sous orage (002-009), éboulis de pierres plates et fleuve au loin (014-019), galets mauves et menhirs (024-043) ; pas de fond incohérent d'un combat à l'autre dans une même scène.
- **Boss Kouassi lisible** : barre de vie, état « Bouclier » (041), message « Bloqué » (041), troupe de soutien clairement séparée ; le buste de Kouassi (037, 044) est net et soigné.
- **Interface de combat nette** : cartes PV/énergie lisibles (équipes de quatre), états (Brouillé, Ralenti, Paralysie), jauge d'ordre de tour, texte « DÉFENDEZ-VOUS / ENCHAÎNEMENT 1 / 1 » bien centré, anneaux d'esquive visibles.
- **Récit** : 036 (« Il tombe. Le cordon, à mon cou, se tend. ») et 044 (« Ce n'est que partie remise. Au palais, ») se lisent bien ; la sortie du combat par la parole de Kouassi est claire.

#### Résumé

1. Un bloquant : « L'archère du sanctuaire » est une silhouette bleu nuit neutre (024-027), planche ennemie manquante.
2. Majeurs : disque noir parasite et pointes noires au sol (003, 005, 017), héros coupé net par un bord vertical (006, 009), jumeaux = copies des héros (à vérifier), ennemi masqué par PARADE (026).
3. Mineurs : plaques hautes en escalier, zones rouges de vision (000), narration attribuée à un buste (028, 036), sprites minuscules en colonne, titres peu lisibles, étincelles trop denses.
4. Fonds de combat et boss Kouassi réussis, aucun contour blanc.
5. Incohérences de noms d'alliés entre équipes (« Alma »/« Coumba » même corps) à vérifier.
6. Côté code : planche « archère du sanctuaire », disque noir (projectile ?), clipping de l'animation d'avance, portraits d'ennemis dans la frise.

### Chapitre 12 (rallier : camp de l'Aube, voyage par la carte, bannières, quêtes)

**BLOQUANT (B2) : le chapitre n'existe pas en 2D.** Aucun lieu peint, aucune carte `data/deux_d/lieux/`, aucun bot `data/deux_d/bot/` : un voyage vers le camp de l'Aube s'arrête. Rien n'a pu être joué ni vérifié (interface, objectifs, combats, bustes, jour/nuit). À ouvrir en jalon à part, après les corrections de cette QA (décision de Kevin du 16/12).
Seul constat mesuré par les données : 116 répliques sur 163 sans buste de dialogue (M1). Le récit et la mise en scène sont partagés avec la 3D : leur QA est dans `docs/qa/qa-3d.md`.

### Chapitre 13 (la chambre scellée : infiltration à rebours, liées 10 à 14)

**BLOQUANT (B2) : le chapitre n'existe pas en 2D.** Même constat que le chapitre 12 : ni lieu peint ni bot, donc rien de jouable ni de vérifiable. Mesuré par les données : 36 répliques sur 63 sans buste. À ouvrir dans le même jalon que le chapitre 12.

### Chapitre 14 (le siège : plaine du siège, bataille des couloirs, brèche, porte du fleuve, grande cour ; armée en 2D) : relecture des captures du parcours automatique

Source : `build/qa/chapitre14_plaine/` (24 PNG) et `build/qa/chapitre14_breche/` (15 PNG). Écrans vides de 3 Ko (rideau, non jugés) : plaine 001, 004, 007, 008, 013, 014, 019 ; brèche 000, 006, 010. Reste : plaine 17 utiles, brèche 12 utiles, + brèche 005 (28 Ko, rideau en cours). Toutes les images non vides ouvertes (il n'existe pas 40 images utiles dans ces deux dossiers : 29 jugeables). Lieux : plaine 009, 015 (en fait un rideau d'encre en cours), brèche 007 (idem) ; vues « dialogue » : plaine 000 (interface de l'armée), 005, 020, brèche 001 ; aucune vraie boîte de dialogue avec buste. Combats jugés sans les défenses (IA). Les masques bleu nuit à liseré orange de plaine 015, brèche 005/007 sont le rideau d'encre : pas un défaut.

#### Bloquant

(aucun : toutes les planches de combat sont peintes ; aucun écran gelé)

#### Majeur

1. **Interface de l'armée (ArmyLayer) quasi illisible : unités sans visuel, jauges en blocs pleins** (plaine 000, seul écran d'armée capturé). Dans chaque couloir (GAUCHE, CENTRE, DROITE) : un bloc bleu nuit uni (≈ 310×35 px) puis un bloc sable uni (≈ 310×45 px), sans icône d'unité, sans chiffre, sans légende ni jauge reconnaissable ; seuls « avance » / « tient » (≈ 10 px) sont lisibles. Impossible de savoir ce que représentent les deux rectangles (force alliée/ennemie ? troupes ?). Fichiers probables : `game/` ArmyLayer (nœuds `ColorRect` de jauge sans texte ni fond d'unité), données armée `data/deux_d/` / `data/armee/`.
2. **Objectif de la bataille absent** : plaine 000 affiche seulement le titre « LA PLAINE » (dans le cadre) sans consigne (« tenir N tours », « percer la porte »), sans compteur de tours ni jauge globale de la ligne. Seul un cadre rempli de 12 boutons. À vérifier : texte d'objectif hors capture ? Fichier probable : ArmyLayer, `data/deux_d/` (bataille des couloirs).
3. **Panneau de l'armée mal placé** : plaine 000, le cadre commence à x≈150 et recouvre le titre de lieu (« LA PLAINE » en double, le titre du lieu « LA PLAI… / Devant les murs d'Ekond… » coupé net par le bord du cadre) ; il laisse un grand vide à droite (x>1115) et à gauche (x<150) où le décor orange est visible : non centré, non aligné à la safe-area. Fichier : ArmyLayer (ancrage/marges).
4. **Ordres : état de choix peu clair** : 4 boutons par couloir (AVANCER / TENIR / CHARGER / SOUTENIR, ≈ 310×55 px, bonne taille tactile), l'ordre choisi n'est signalé que par un liseré vert très léger ; « avance » et « tient » sous les blocs peuvent diverger du bouton coloré (gauche : « avance » mais CHARGER surligné ; droite : « tient » = TENIR surligné). Pas de bouton « VALIDER / COMMENCER » visible dans la capture. À vérifier : défilement ou second écran.
5. **Disque noir plein parasite dans l'arène** : brèche 001 (x≈500, y≈243, devant l'entrée du couloir), brèche 012 (x≈558, y≈248 ; mêmes coordonnées que ch11 003/005) ; plus petites pointes noires au sol derrière Tidiane/Kamé (plaine 003, 010-012, brèche 002-004 : x≈170-210, y≈320-405 : deux pointes de lance noires immobiles). Idem ch9 Majeur 5, ch11 Majeur 1. Fichier probable : planche de lance/projectile non nettoyée.
6. **Ennemis cloués en file, mêmes corps** : plaine 002, 010-012, brèche 001-004 (trois humains au corps rouge identique, « Porte-bouclier de la… », « Soldat de la Lance », « Archer des murs » ont tous la même planche, lance en main ; le porte-bouclier n'a pas de bouclier ; l'archer n'a pas d'arc). Idem ch9 Majeur 1, ch8 Majeur 1. Fichier : planches ennemis humains.
7. **Ennemi de droite masqué par PARADE/ESQUIVE** : plaine 020 (Kouassi et son soldat sous le bouton PARADE, plaque grisée « Soldat de la Lance » presque illisible). Idem ch9.

#### Mineur

1. **Plaques de nom hautes, en escalier et tronquées** : plaine 002, 010-012 et brèche 001-004 (trois plaques à y≈115-175 pour des têtes à y≈190-220 ; « Porte-bouclier de la… » tronquée, point de suspension) ; plaine 018, 021 (plaque de Kouassi à y≈118 au-dessus de la tour, loin du corps). Idem.
2. **Zones rouges de vision** : aucune vue d'exploration dans ces dossiers ; non vérifié.
3. **Duel de Modou** (plaine 005, 006) : Kamé seul (alliés absents, carte Kamé unique) ; Modou à l'entrée de la porte, plaque « Modou » grisée en 005. Mise en scène lisible mais le compagnon blessé/Modou apparaît sans lien avec la bataille d'armée vue en 000. À vérifier : cohérence du récit (Modou combat avant la bataille ?).
4. **Retours d'armée absents** : après la bataille des couloirs (000), aucune capture du bilan (pertes, ligne tenue) : rien ne dit si l'armée a gagné ; la brèche (plaine 009) arrive sans transition lisible. À vérifier : écran de bilan.
5. **Plaine 009 / combat « brèche »** : trois alliés (Kamé, Tidiane, Nafi) devant le mur éventré, mais Alma et Ndèye (présentes à la plaine 002) disparaissent sans explication ; plaine 016 ensuite : Alma, Ndèye, Awa (autre équipe). Normal si équipes distinctes par couloir. À vérifier : annonce à l'écran de l'équipe qui rejoint.
6. **Coiffure/visage de Kouassi sans bouclier** : plaine 020-022 brèche 002-004, Kouassi (robe noire et rouge) en tête d'une équipe ennemie de 2 ; sa barre de vie reste à un seul bloc ; pas d'indication de phase.
7. **Frise d'ordre de tour surchargée** : 8 pastilles avec lettres A/N et portraits mêlés (plaine 016-023, brèche 008-014). Idem ch11 Mineur 12.
8. **Étincelles trop denses** : plaine 003 (≈ 25), 011, 017 ; « FOUDRE » / « DANSE DES LAMES » / « AILE DE BRUME » en blanc transparent sur le mur (plaine 011, 018, 022). Idem ch9 Mineur 8.
9. **Pointes/éclats d'arme au sol** : voir Majeur 5.
10. **Fond de combat de la grande cour : tour en haut à droite coupée par les plaques** (plaine 016-018, brèche 008-014 : la tour et les toits derrière les plaques de l'ennemi ; plaque « Archer des murs B » et la tour se chevauchent). Fond lisible malgré tout.
11. **Titre de lieu illisible** : plaine 009 absent du cadre (lieu = combat) ; plaine 000 : titre doublé (voir Majeur 3).
12. **Rideau d'encre capturé en plein écran** : plaine 015, brèche 005 et 007 (écran quasi entièrement bleu nuit, joystick à peine visible) : 3 captures sur 39 ; attendu, pas un défaut.

#### Ce qui est bien

- **Aucun contour ou liseré blanc** autour des héros ni des ennemis ; aucun personnage coupé.
- **Fonds de combat superbes et cohérents avec le lieu** : plaine au coucher de soleil devant les remparts d'Ekondo (002-006), brèche au mur fendu avec torches et gravats (009-012, brèche 001-004), grande cour de nuit avec lune et fleuve (016-023, brèche 008-014) ; jour → crépuscule → nuit dans l'ordre du récit.
- **Cohérence des équipes** : les héros de l'équipe en cours sont toujours ceux des cartes ; Bakary (guerrier à sabre, brèche 003) et Awa/Alma bien distincts.
- **Boutons de l'armée de bonne taille** et palette de l'interface cohérente avec le reste du jeu (cadre bronze et turquoise, majuscules) ; liseré vert sur l'ordre actif.
- **Interface de combat nette** : cartes PV/énergie lisibles (3-4 héros), états (Brûlure, Brouillé, Paralysie), compétences annoncées en toutes lettres (« DANSE DES LAMES », « AILE DE BRUME »).

#### Résumé

1. Aucun bloquant : toutes les planches ennemies sont peintes ; combats stables.
2. Majeur : l'interface de l'armée (plaine 000) est illisible : blocs pleins sans icône ni chiffre, pas d'objectif, cadre mal centré et recouvrant le titre du lieu.
3. Majeurs : disque et pointes noirs parasites dans l'arène (brèche 001, 012), ennemis humains tous identiques sans bouclier/arc, plaques en escalier.
4. Mineurs : frise de tour mêlée de lettres/portraits, étincelles trop denses, plaque de Kouassi loin du corps, bilan d'armée non capturé.
5. Fonds de combat très beaux et sans contour blanc ; Kouassi et Modou bien campés.
6. Côté code : ArmyLayer (jauges, libellés, objectif, bouton de validation, ancrage), planche de projectile (disque noir), planches « porte-bouclier » et « archer des murs ».

### Chapitre 14, fin (conseil, palais, duel contre Essomba, trois fins)

**BLOQUANT (B2) : la fin du chapitre 14 n'existe pas en 2D** (conseil, palais, duel en trois phases, fins du prix fort, du couronnement et de l'exil). Seuls la plaine du siège et la brèche sont jouables (section Chapitre 14 ci-dessus). Rien du palais ni du duel n'a pu être vérifié.

## 3. Suites

Corrections faites : B1 (PR 305), M2 (PR 306), titre du lieu et pourcentages de l'armée du ch14 (PR 307). À faire, par lots : alignement des plaques (M5), jour/nuit (M11), crue du ch9 et Pénombre du ch8 (M7), disque noir des projectiles (M13), puis peinture des visages (M1) et des silhouettes bleues (M3, B3), enfin ouverture 2D des chapitres 12, 13 et fin du 14 (B2). À rejouer : prologue, chapitre 1 à l'écran, chapitres 7, 9 et 10 (vus en partie) et tous les dialogues avec bustes.
