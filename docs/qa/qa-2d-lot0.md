# QA 2D, lot 0 : observation (16 décembre 2026)

Aucun correctif du jeu dans ce lot. Parties jouées par le bot sur Mac (fenêtre 1170 × 540, ratio du
S24, son coupé), sur `main` au commit `7ceff651`. Complète `qa-2d.md`.

## Parcours joués

| Parcours | Résultat | Captures |
|---|---|---|
| Prologue | réussi | 47 |
| Chapitre 1 | réussi | 60 |
| Chapitre 7 (Lame fêlée) | réussi, `chapitre7.fini` | 155 |
| Chapitre 9 | réussi, `chapitre9.fini` | 188 |
| Chapitre 10 | réussi, `chapitre10.fini` | 204 |
| Chapitre 14, palais et duel (fin du prix fort) | **réussi en 2D**, `chapitre14.fini`, avec un parcours 2D temporaire non versionné (`depart=chapitre14_palais`, `but=chapitre14.fini`) | 52 |

Les captures ne sont pas versionnées : les chemins ci-dessous sont sous `build/qa/` (refaites par les
outils en fin de page).

## Constats confirmés

Gravité : **bloquant**, **majeur**, **moyen**, **mineur**.

| # | Gravité | Lieu | Constat | Capture | Fichier probable |
|---|---|---|---|---|---|
| 1 | **Bloquant** (quasi) | Premier combat d'une partie | La carte « COMMENT SE BATTRE » part du centre de l'écran vers le bas à droite : rectangle (1170, 540) + 932 × 640 pour un écran de 2340 × 1080. **COMPRIS**, seule sortie au toucher, ne dépasse que d'une fine bande en bas. Fichier partagé avec la 3D (non vérifié en 3D) | `sonde/combat.png` | `game/battle/combat_primer.gd` (preset posé avant que la carte ait sa taille) |
| 2 | **Majeur** | 15 lieux (voir sous le tableau) | **Taches noires et blanches opaques sur les décors.** Cause prouvée : des « souffles » ont `plis` = 4 à 6, alors que le shader multiplie la couleur par `1 + cos(…) × plis` (les valeurs saines vont de 0,1 à 0,3) : la peinture devient noire puis brûlée. Cacher la zone `Souffle_6` de Mbéhla rend la peinture intacte | `decor_mbehla/tout.png` et `sans_08.png`, `chapitre10/199_dlg_095_ayissi.png` | `data/deux_d/ambiances/*.json`, `tools/art/ambiances89.py`, `game/deux_d/sway_2d.gdshader` |
| 3 | **Majeur** | Combats du Colosse de fer (ch7) et des treuils (ch9) | Ennemi montré en **gélule bleu-gris** (volume provisoire). La PR #303 ouverte vise ces deux dessins | `chapitre7/136_combat.png`, `chapitre9/180_combat.png` | `data/deux_d/figures.json` |
| 4 | **Majeur** | Antichambre du trône (ch14) | **Ebongué et Ngono sont deux rectangles gris-bleu** de part et d'autre d'Essomba, pendant toute la scène de leur mort | `chapitre14_palais/010_dlg_010_ngono.png` | `data/deux_d/figures.json`, portraits absents aussi |
| 5 | **Majeur** | Tous les dialogues hors « cinéma » | **Qui parle ?** La plaque du nom est toujours en bas à gauche, donc sous le buste de celui qui écoute quand l'orateur est à droite (« Nalé » sous Alma, « Maître Sékou » sous Tidiane). La différence de lumière entre les deux bustes est presque nulle | `prologue/006_dlg_007_nale.png` | `game/story/dialogue_portrait.gd` (`_refresh_plate`), `game/ui/dialogue_bust.gd` |
| 6 | **Majeur** | Héros adultes (ch7, 9, 10, 14) | **Pas de grands bustes** : Kamé et Tidiane adultes ont une petite vignette tirée d'un rendu 3D (autre style que la peinture), Alma adulte et presque tous les personnages de ces chapitres n'ont **aucun visage** (Kalla, Tchakounté, Abena, Sahko, Tamo, Mvondo…) | `chapitre7/000_dlg_001_tidiane.png`, `001_dlg_002_kame.png`, `081_dlg_032_kalla.png` | `data/deux_d/portraits.json`, `assets/deux_d/bustes/` |
| 7 | **Majeur** | Fronde (ch7, 14) | **Disque noir sur les projectiles** : la pierre est une sphère 3D à matière éclairée, noire en 2D ; la même sans éclairage redevient brune | `sonde/pierre_en_vol.png`, `pierre_sans_eclairage.png`, `chapitre7/138_combat.png` | `game/battle/battle_fx.gd` (`travel`), `game/deux_d/battle_fx_2d.gd` |
| 8 | **Moyen** | Ch1, forêt des brumes | **Bandeau coupé** : la consigne de la torche (148 signes, une seule ligne) sort de l'écran à droite et passe sous le bouton menu | `chapitre1/047_lieu_foret_brumes.png` | `game/story/story_banner.gd` (pas de retour à la ligne) → **Corrigé** : la consigne passe à la ligne et reste entre les bords (`visibles_bandeau_*.jpg`). La bande coupée en haut sur d'autres captures était son glissement d'entrée. |
| 9 | **Moyen** | Prologue, ch1 | **Objectif caché par les bustes** aux deux bouts quand un dialogue s'ouvre sous le bandeau | `prologue/001_dlg_002_alma.png` | ordre des calques, `story_banner.gd` / `dialogue_portrait.gd` |
| 10 | **Moyen** | Partout | **Narration et didascalies attribuées à un buste et à un nom** (« (Deux yeux dans la brume…) » : Kamé ; « (La lumière monte entre leurs doigts…) » : Alma) | `chapitre1/041_dlg_026_kame.png` | `data/recit/scenes/*.json` (`dit`), convention à choisir |
| 11 | **Moyen** | Combats à bêtes (ch1, ch9) | **Ennemi de droite encore en partie sous PARADE / SAUTER** (loups, crocodiles : corps larges ; le troisième bouton SAUTER monte plus haut). La borne de la PR #306 suffit pour les humains | `chapitre1/049_combat.png`, `chapitre9/057_combat.png` | `game/deux_d/rank_spacing_2d.gd` |
| 12 | Mineur | Combats | Bêtes d'un même camp superposées (hyènes, loups, béliers) ; à quatre alliés, Kamé et Tidiane se chevauchent | `chapitre7/007_combat.png` | `rank_spacing_2d.gd` |
| 13 | Mineur | Choix | Cartes de choix en très petit texte ; la réplique précédente reste dans la boîte, sans nom | `chapitre1/035_lieu_ecole_monts.png` | `game/story/` (cartes de choix) → **Corrigé** en 2D : cartes de 1100 px, phrase en 48 et engagement en 36 [D] (`visibles_choix_*.jpg`). |
| 14 | Mineur | Ch1, marchand | Vignette souriante avec l'humeur « Triste » | `chapitre1/042_lieu_ecole_monts.png` | `data/deux_d/portraits.json` → **Corrigé** : planche d'expressions tirée de son portrait, sans crédit (`visibles_marchand_*.jpg`). |
| 15 | Mineur | Cœur du Fourneau | Grand vide bleu nuit hors de la carte à l'écran (à l'arrivée) | `chapitre7/117_lieu_coeur_fourneau.png` | cadrage, `game/deux_d/scene_camera_2d.gd` → **Faux défaut** : c'était le rideau d'encre du combat (capture 118) ; à l'arrivée, rien (`visibles_fourneau_*.jpg`). Le noir des coins est hors de la salle peinte. |

Lieux touchés par le constat 2 (nombre de zones) : antichambre_trone (4), bois_sacre (3),
camp_rebelle (3), cretes_feux (3), ekok (1), fort_col (5), itondo (1), mbehla (3), plaine_siege (5),
porte_fleuve (2), rive_ouest (1), salines (2), salle_peage (2), tour_feu_signal (2), tour_mvondo (1).
Ceci explique le point M8 de `qa-2d.md`, qui écartait à tort les `souffles`.

## Constats écartés ou non reproduits

| Constat à vérifier | Statut | Détail |
|---|---|---|
| Allié coupé par un bord (ch11) et pointes noires au sol (ch14) | **Non reproduit** | Les anciennes captures (`chapitre11/006`, `chapitre14_breche/001`) montrent une main et un pied tranchés net par un bord vertical. Sur `main` actuel : rien au combat des éclaireurs (ch11, 40 s jouées), à la brèche, ni dans les parcours 7, 9, 10 et palais |
| Silhouette noire de l'interlocuteur en plan « cinéma » | **Écarté** (voulu, `dialogue_bust.gd`) | Se lit pourtant comme une tache noire (`chapitre1/037_dlg_023_sekou.png`) : à trancher par Kevin |

## Limites

- Mac, pas un téléphone : ni tactile réel, ni performance, ni son.
- Le bot combat seul : le rythme et la difficulté ne sont pas jugés.
- Chapitres 2 à 6, 8, 11 et plaine/brèche du 14 non rejoués ici (voir `qa-2d.md`) ; 12 et 13
  non joués.
- L'outil, en retenant une réplique pour la capturer, ne fait plus qu'un toucher ensuite : deux
  touchers passaient un événement « combat » et laissaient des répliques par-dessus le combat
  (artefact de l'outil, ces captures ont été refaites). `StoryDirector._next` ne se protège pas
  contre un appel pendant une attente, ce qu'un vrai toucher n'atteint pas.
- Des PR ouvertes pendant ce lot touchent peut-être certains constats, non vérifiées ici : #303
  (constat 3), #315 (visage de Sika, 6), #316 (ch12 à 14, 4), #317 (plaques, rangs, projectiles :
  5, 7, 11, 12), #319 (décors, didascalies : 2, 10). Ses captures datent d'avant
  la fusion de #310, #311 et #313.

## Outils

- `tools/qa/qa_parcours.gd -- --bot=<parcours> --dialogues` : capture chaque boîte de dialogue écrite
  en entier (`--duree=`, `--pas-combat=`), journal `journal.txt`.
- `tools/qa/qa_sonde_combat.gd -- --depart=… --combat=… [--auto=40]` : carte du premier combat,
  pierre de fronde, volumes restés visibles.
- `tools/qa/qa_sonde_decor.gd -- --depart=… --lieu=…` : une capture par couche de décor cachée.
