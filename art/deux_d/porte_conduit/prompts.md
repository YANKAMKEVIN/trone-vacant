# Porte-conduit — création ImageGen intégrée

17 décembre 2026. Huit images originales, sans tiers ni franchise copiée.
Dossier de conception source : commit `b0f05967`,
`docs/design/merveilleux-ekondo/porte-conduit.md` (ancienne branche, aucune fusion).
Les propositions concernant la mère d’Essomba ne sont pas ajoutées au récit.

## Référence maître : garde

Production 2D hand-painted RPG sprite for original African fantasy kingdom Ekondo.
One full-body adult Black man, lean mature forge operator turned palace lancer,
facing LEFT in grounded combat guard. Refined painterly illustration, warm ochres,
dark brown skin, visible mature face, short curly hair, gold-edged ochre-red textile
tunic, brown trousers and leather boots. Asymmetrical matte brass and ivory ceramic
pressure reserve beside rear shoulder, mechanical ring and lever, narrow dark slot,
rigid brass conduit along wooden spear. Forge wrench at belt. Compact planted stance.
Entire spear, reserve and boots in frame with transparent padding. No modern armour,
sci-fi screen, copied insignia, ground, shadow, smoke, labels or extra character.

## Variantes par édition de la référence maître

Chaque demande conserve visage, âge adulte, proportions, tenue, réserve, outil,
peinture et orientation gauche ; personnage et arme entiers sur fond transparent.

| Source | Instruction de pose |
|---|---|
| elan | Prepare short dry spear thrust. Rear heel planted, spear pulled near shoulder, two hands grip, empty reserve, lever down. |
| frappe | Contact of powerful compact thrust left. Two hands, front knee bent, rear heel planted, chest-high spear. Turquoise slot, raised lever, pressurised shot. |
| parade | Brace and parry with diagonally upward-left spear across torso, bent knees, both boots planted, empty reserve. |
| touche | Absorb impact, chest recoils slightly right, face grimaces, knees bend, two hands hold lowered spear, planted boots, no blood. |
| victoire | Purge recovery. Left hand holds lowered spear, right hand turns shoulder lever open. Dark slot and extended piston, no fog. |
| charge | Pressurise: hold spear down-left with left hand, right hand raises shoulder lever; piston up, narrow turquoise slot lit, both boots planted. |
| pointe_seche | Contact of dry horizontal thrust left, short step, two hands, elbows almost extended, empty dark reserve and lever down; no glow. |

## Montage

`tools/assets/porte_conduit_2d.py`, Pillow : alpha résiduel, recadrage, réduction uniforme,
miroirs et atlas. Aucun dessin fabriqué ou retouché par le code. Repères de semelles,
échelles, empreintes SHA-256 et recettes dans `calibrage.json`.
Deux planches ≤ 2048 px. Les noms techniques `frappe` et `victoire` des sources
correspondent respectivement à pression et purge, pas à deux actions supplémentaires.
La revue native et les limites sont consignées dans le dossier QA du lot.

## Correction de réception native

La première poussée (`frappe.png`, archivée) projetait trop la lance.
`pression_compacte.png` la remplace en jeu : corps adulte conservé, pieds à largeur
d’épaules, talon arrière sous le bassin, coudes fléchis, réserve sous pression.
Édition ImageGen de la référence maître, puis réglage de la hampe par ImageGen :
le bois devant la main est réduit de moitié, pointe vers x=470, main vers x=1130
et talon vers x=1500 sur la référence 1774 px. Aucune retouche de dessin par Python.
Le levier et la lumière restent visibles, le faisceau projeté est retiré.
Huit poses consommées ; l’ancienne poussée est conservée comme source de comparaison.

## Contacts bas après inspection image par image

`pression_basse.png` et `pointe_basse.png` remplacent les contacts horizontaux.
Même corps et appuis ; seuls bras et lance descendent de 12–15°. Réserve chargée
(poussée) ou vide (pointe sèche) conservée. Éditions ImageGen : pointe de la poussée
vers (450,570), main vers (1100,410), et pointe sèche vers (50,600), main vers
(530,500). Le montage conserve les anciens dessins archivés ; huit poses consommées.
Repères de buste de Kamé et test de hauteur ajoutés, sans déplacement de racine.
