# QA du Trône vacant 2D, chapitres 2 à 14 (16 décembre 2026)

Méthode : le jeu 2D lancé pour de vrai dans Godot (fenêtre 1170 × 540, ratio S24), pas seulement les bots de parcours. Outils ajoutés : `tools/qa/qa_parcours.gd` (le bot joue un parcours, capture à chaque lieu, combat et boîte de dialogue), `tools/qa/qa_combat_2d.gd` (un combat 2D joué au **toucher réel**, avec défense au doigt à un décalage choisi), `tools/qa/qa_chaines.sh`. Captures relues par chapitre : rapports détaillés dans `docs/qa/parties/chN.md` (une cinquantaine d'images relues par chapitre ; les captures sont dans `build/qa/`, non versionnées).

Limites : les combats des parcours sont joués par l'IA (la défense est vérifiée à part, ci-dessous) ; les boîtes de dialogue passent trop vite sous le bot, elles sont vérifiées par données et par `capture_dialogue_2d` ; un parcours s'arrête à 110 captures ou 25 minutes, certains chapitres ne sont donc vus qu'en partie (ch7, ch9, ch10). Les masques bleu nuit à liseré orange vus dans les captures sont le rideau d'encre des combats saisi en transition : ce n'est pas un défaut.

## 1. Bloquant

| # | Constat | Détail | État |
|---|---|---|---|
| B1 | **PARADE et ESQUIVE impossibles au toucher** (tous chapitres, 2D et 3D) | `DefenseWindow` restait à 0 × 0 sous la `CanvasLayer` du combat : aucun toucher ne lui arrivait. Explique « Kevin n'a jamais réussi la parade ni l'esquive ». Les tests appelaient `_gui_input` à la main. Fichier : `game/battle/defense_window.gd` | **Corrigé, PR 305 fusionnée** (test `test_window_under_canvas_layer_covers_the_screen`) |
| B2 | **Chapitres 12 et 13 et fin du 14 absents en 2D** | Aucun lieu peint ni bot pour le camp de l'Aube, la chambre scellée, le conseil, le palais, le duel et les fins (`data/deux_d/lieux`, `data/deux_d/bot`). Un voyage vers ces lieux s'arrête | Hors périmètre de correction, voir « Décisions » |
| B3 | Ennemis ou boss sans planche en combat (rectangle ou poteau bleu neutre) | Colosse de fer (ch7, chambre de la foudre), nuée de moustiques (ch9), essaim de fourmis rouges et épileuse (ch8). Règle 10 : pas de provisoire dans une version jouée | À peindre (liste connue de `etat-projet.md`) |

## 2. Majeur

| # | Constat | Chapitres | Fichier / piste | État |
|---|---|---|---|---|
| M1 | **Aucun visage de dialogue** pour Sika (≈230 répliques), Ndèye, Nanga, Mère Aya, Nafi, Abena, Tamo, Yandé, Ahou, Owona, Coumba, Assiatou… : la boîte reste seule, sans buste (vérifié par `capture_dialogue_2d`). Répliques sans buste par chapitre : ch2 25/85, ch3 85/85, ch4 102/102, ch5 80/112, ch6 112/112, ch7 56/93, ch8 114/114, ch9 65/96, ch10 112/113, ch11 26/43, ch12 116/163, ch13 36/63, ch14 48/115 | 2 à 14 | `data/deux_d/portraits.json` | Peinture à faire, décision de Kevin |
| M2 | **PARADE/ESQUIVE masquent l'ennemi du rang de droite**, sa plaque est collée au bord | tous les combats | `game/deux_d/battle_stage_2d.gd` | **Corrigé** : le rang de droite reste sous 70 % de la demi-largeur (`UI_RIGHT_SHARE`), test `test_enemies_stay_clear_of_defense_buttons` |
| M3 | Silhouettes bleues neutres de PNJ (planches de marche manquantes) : Kossa, Kélenga, Falaises du vent, Mbanda, Cour des novices, pont de la Gorge, Chemin des pèlerins | 3 à 6 | `data/deux_d/figures.json` | Décision de Kevin du 15/12 (silhouette jusqu'au modèle 3D) ; contraire à la règle 10, à rappeler |
| M4 | Ennemis humains tous au même corps rouge (« archer » à la lance), collecteurs du clan identiques | 8, 9, 10 | `data/deux_d/figures.json` | Peinture / variantes à décider |
| M5 | Ennemis en file, clonés (même sprite, même pose), parfois superposés ; plaques de nom en escalier très au-dessus des corps | 5 à 10 | `game/battle/battle_hud.gd`, `PlateLayout` | **Corrigé** (lisibilité, lot 1) : plaques sur la tête, deux profondeurs ; les clones restent (M4) |
| M6 | Héros d'exploration minuscule, grisé ou translucide, tenue différente de celle du combat (Sika) | 3, 4 | `data/deux_d/figures.json` | À vérifier sur téléphone |
| M7 | La crue du ch9 ne se voit pas (« la crue monte » mais gué sec) ; la Pénombre du ch8 n'a aucun marquage visuel (combats en plein jour) | 8, 9 | `data/deux_d/ambiances`, lumière | À décider |
| M8 | Taches noires opaques sur Mbéhla, Ekok (séchoir), camp rebelle : testé, ni `feu` ni `souffles` n'en sont la cause ; peut être une porte sombre peinte | 8, 10 | `assets/deux_d/lieux/mbehla/fond.webp` | À vérifier à l'œil sur téléphone |
| M9 | Zones rouges ou orange translucides sur le décor : ce sont les cônes de vision des postes (« regard en éventail BRAISE », voulu, `docs/tech/deux_d.md`). Non fiables à lire sur un décor clair ; à juger sur téléphone | 3 à 10 | `game/deux_d/guard_posts_2d.gd` | Voulu, pas un défaut |
| M10 | Mine profonde : grands vides noirs de chaque côté de l'échelle : ce sont les gouffres peints (vérifié sur la capture), pas des bandes de cadre | 7 | `assets/deux_d/lieux/mine_profonde/fond.webp` | Pas un défaut |
| M11 | Neige à l'intérieur de la Tour de Mvondo ; Sentier peint de nuit alors que le retour du ch2 est au matin ; Campement des sauniers de jour alors que le récit est de nuit ; rizières de jour puis combat de nuit | 2, 6, 9, 10 | lieux concernés | À corriger (version « matin » déjà au plan) |

| M12 | **Armée du ch14 (ArmyLayer)** : deux blocs pleins par couloir sans icône, chiffre ni légende ; aucun objectif, compteur de tours ni bouton Valider visible ; cadre mal centré recouvrant le titre du lieu (« LA PLAINE » en double) ; ordre actif signalé par un seul liseré vert. Les boutons AVANCER / TENIR / CHARGER / SOUTENIR sont corrects | 14 | `game/deux_d/` (ArmyLayer), `docs/tech/chapitre14.md` | À corriger (lot 3) |
| M13 | Disque noir parasite (projectiles) et pointes noires au sol en combat ; allié coupé par un bord vertical (ch11) ; « archère du sanctuaire » en silhouette bleue (ch11, à ajouter à B3) | 9, 11, 14 | planches de projectiles, `data/deux_d/figures.json` | Disque noir **corrigé** (pierre de fronde sans lumière) ; pointes au sol **non reproduites** |

## 3. Mineur

Textes de combat pâles ou superposés (« VICTOIRE », « PERCÉE », « DÉFENDEZ-VOUS »), titres de lieu peu lisibles sur ciel clair, figurants coupés par le haut ou masqués par le bandeau d'objectif (École des Monts), personnages d'exploration très petits sur écran de 540 px et en file indienne, bouton PRENDRE quasi invisible (ch5), lieux presque vides (Mbanda, Grand Puits), étiquettes « NALÉ » / « FATOU » sans corps (ch3), disque noir parasite sur certains projectiles (fronde de Ndèye), PV de Yandé incohérents d'un combat à l'autre (ch8), didascalie attribuée au buste de Kamé (ch9, « (Au campement de… »), monolithe de la Pierre du serment hors écran à l'arrivée (ch10, à vérifier).

## 4. Défense : parade et esquive jouées au toucher réel

Mesure avec `qa_combat_2d.gd`, combat `ch2_loups`, machine non chargée :

- Avant correctif : 100 % des touchers perdus (résultat « raté », aucun toucher reçu).
- Après : un toucher visé sur la fermeture du cercle (+30 ms après l'impact prévu) donne une **parade parfaite** à chaque coup (écart mesuré +46 à +54 ms de l'impact réel) ; l'esquive passe de −200 à 0 ms.
- Fenêtres actuelles (`data/battle/defense.json`) : esquive ±160 ms, parade ±100 ms, parade parfaite ±45 ms, toutes décalées de +30 ms de latence. La parfaite demande donc un toucher entre −15 et +75 ms de l'impact réel : serrée pour un doigt, à juger sur téléphone ; les modes Large / Très large existent.
- Retours : « PARÉ », « ESQUIVÉ », « PARFAIT ! » et ralenti s'affichent bien ; « Trop tôt / trop tard » seulement si un toucher a eu lieu.
- Aucune annonce sonore mesurée ici (son coupé).

## 5. Décisions à poser à Kevin

1. **Visages de dialogue** de Sika et de la vingtaine de rôles sans buste (M1) : peindre dans la même main que Kamé, Alma et Tidiane (Higgsfield dans ton Chrome, 0 crédit), ou garder la boîte seule en attendant ?
2. **Silhouettes bleues** (M3, B3) : elles contredisent la règle 10 dans une version jouée par toi. Les masquer (ne pas montrer le PNJ), ou les laisser jusqu'aux modèles 3D ?
3. **Chapitres 12 à 14 (fin)** : ouvrir en 2D (camp de l'Aube, chambre scellée, conseil, palais, duel, trois fins) ? C'est le plus gros chantier restant (lieux à peindre).
4. Fenêtre de la **parade parfaite** (±45 ms) : à garder ou élargir (±60 ms) après un essai de ta part sur téléphone.

## 6. Prochaines corrections (livrable 2)

Déjà faites : B1, M2. Lot 3 : lisibilité de l'armée (M12). Prévues par lots : alignement des plaques (M5), puis jour/nuit des lieux de M11. M9 et M10 vérifiés : voulus. Chaque correction apporte son test (règle 3) et ses traductions (règle 14).
