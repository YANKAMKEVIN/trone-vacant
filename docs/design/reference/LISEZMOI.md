# Images cibles

Copies en WebP (≤ 2048 px) des images validées de `trone-vacant/art/out/` citées par
`docs/design/vision.md` (qui les nomme en `.png`). Elles donnent la DA et la composition,
jamais la vérité fonctionnelle : si une image contredit un document, l'écrit gagne.
Les originaux restent dans le dossier art du Mac (`~/dev/trone-vacant-art`).

Leur droit d'usage commercial est suivi dans `docs/droits/registre.md`.

## Prologue (validées par Kevin le 9 décembre)

`PROLOGUE_*.webp` : images cibles des six lieux du prologue (dossier 00), Kling Image 4.0,
une variante retenue sur deux par lieu. Les douze originaux (PNG 2720 × 1536) sont sur la
branche `claude/prologue-images-cibles` (`art/prologue/cibles/`). Écartée : la variante 1 des
jardins (des aventuriers de fantasy génériques au premier plan, hors DA).

## Chapitre 1 (validées par Kevin le 10 décembre)

`CH1_*.webp` : images cibles des six lieux du chapitre 1 (dossier 01, Monts Voilés), Kling
Image 4.0. Deux variantes par lieu (24 crédits), puis retouche image vers image du sentier, de
la forêt et de la cour d'armes (12 crédits) : le château européen, la pagode et l'enseigne écrite
remplacés par l'architecture de l'École (terre ocre, pierre sèche, chaume). Retenues : sentier
retouche 2, refuge 1, école 1, cour d'armes retouche 1, cercle 1 (une seule veine), forêt
retouche 2. Les 18 originaux (PNG 2720 × 1536) sont sur la branche
`claude/chapitre1-images-cibles` (`art/chapitre1/cibles/`).

## Chapitre 2 (lot B1, retenues par défaut le 11 décembre)

`CH2_*.webp` : images cibles des trois lieux du chapitre 2 (Crêtes au jour, Forge du sommet au
soir, Passe basse au matin), Higgsfield Nano Banana (2 crédits l'image). Elles fixent la palette
de chaque lieu (voie B de l'étude « face à Expedition 33 »). Originaux PNG 2752 × 1536 dans
les fichiers du projet (`trone-vacant/b1/sources/cibles/`).

## Chapitres 3 et 4 (lot B2, retenues par défaut le 11 décembre)

`CH3_*.webp` et `CH4_*.webp` : images cibles des neuf lieux de la Source et de Kossa (cour des
novices, bassin, maison des soins, terrasses, gorge aux échos, chemin des pèlerins, Kossa, digue,
chambre d'Aya), génération illimitée Higgsfield (Nano Banana Pro, 0 crédit). Elles fixent la
palette et l'étalonnage de chaque lieu. Originaux PNG et variantes écartées dans les fichiers du
projet (`trone-vacant/b2/cibles/`).

## Planche « image cible contre rendu » (14 décembre)

`correspondance.json` donne l'image cible de chaque lieu. `tools/capture/capture_lieux.gd` capture
le rendu (prologue), puis `python3 tools/capture/planche_cibles.py` pose les deux côte à côte dans
`build/planche_cibles/` (une planche par lieu, `index.html` en galerie, écarts de luminosité et de
saturation dans `ecarts.json`). Premier constat : couloir des servantes trop orange et plat, falaise
des Portes veilleuses lisse et sans cascade. Les chapitres 1 à 4 s'ajouteront quand leurs captures
existeront.
