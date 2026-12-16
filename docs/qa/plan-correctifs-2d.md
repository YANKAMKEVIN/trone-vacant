# Plan de correction de la 2D (16 décembre 2026)

Source : `docs/qa/qa-2d-ch2-14.md` et `docs/qa/parties/`. Les numéros (B1, M5…) sont ceux du rapport.
Déjà corrigés : B1 (parade et esquive au toucher), M2 (ennemis sous PARADE), une partie de M12 (titre en double et chiffres sur les jauges de l'armée). M9 et M10 sont voulus.

Chaque lot : une branche, un test par bug, textes en français et en anglais, captures relues, CI verte, puis fusion.

## Lot 0 : finir de regarder (aucune décision nécessaire)
- Prologue et chapitre 1, non couverts par la QA (confiés alors à la PR 304, fusionnée depuis).
- Fin des chapitres 7, 9 et 10, vus en partie seulement ; reste du chapitre 14 jouable en 2D.
- Capturer les vraies boîtes de dialogue pendant le parcours (bot ralenti sur les répliques) : bustes, regards, qui parle.
- Trancher les constats « à vérifier » avant de les corriger : disque noir en combat, taches noires sur les décors (M8), allié coupé par un bord (ch11), narration et pensées attribuées à un buste, bandeau d'objectif coupé, ennemi encore caché à droite après le correctif.

## Lot 1 : lisibilité des combats
- Plaques de nom près des têtes, sans escalier (M5).
- Ennemis mieux répartis, sans superposition (M5).
- Projectiles : disque noir et pointes au sol (M13), si confirmé.
- Textes pâles (« VICTOIRE », « PERCÉE », « DÉFENDEZ-VOUS »), particules trop denses.
- Armée du chapitre 14 : légende des jauges, temps restant lisible, ordre actif plus net (M12). Le texte d'objectif est à valider par Kevin.

## Lot 2 : décors et cohérence
- Moments du jour : retour du chapitre 2 au matin, sauniers et rizières (M11) ; neige dans la Tour de Mvondo.
- Crue visible au chapitre 9, Pénombre visible au chapitre 8 (M7), avec des valeurs [D] à juger.
- Titres de lieu lisibles sur ciel clair, figurants coupés ou sous les bandeaux, bouton PRENDRE, didascalies.

Les lots 1 et 2 ne touchent pas les mêmes fichiers : ils avancent en parallèle, après le lot 0.

## Lot 3 : personnages à peindre (décision de Kevin)
1. Ennemis et boss en rectangle bleu (B3) : Colosse de fer, nuée de moustiques, fourmis rouges, épileuse, archère du sanctuaire.
2. Visages de dialogue (M1) : Sika d'abord (environ 230 répliques), puis Ndèye, Mère Aya, Nanga, Nafi, Abena, Tamo, Yandé, puis les autres.
3. PNJ en silhouette (M3), variantes d'ennemis identiques (M4), tenue de Sika en exploration (M6).

Règle en vigueur : les rôles sans modèle 3D (Ndèye, Tamo, Yandé, Mère Aya, griot, Ngando…) restent en silhouette jusqu'à leur modèle. Pour les avancer, il faut d'abord leur modèle ou lever cette règle.

## Lot 4 : chapitres 12, 13 et fin du 14 en 2D (B2, décision de Kevin)
Camp de l'Aube, chambre scellée, conseil, palais, duel, trois fins : lieux à peindre, cartes, fonds de combat, bots.

## Lot 5 : essai sur téléphone
Parade parfaite (±45 ms), fluidité, taille des personnages sur l'écran, taches et zones à juger à l'œil.

## Décisions attendues, avec ma recommandation
1. Visages de dialogue : **les peindre**, Sika d'abord.
2. Silhouettes bleues : **les garder en attendant et peindre d'abord les ennemis**. Les masquer rendrait des ennemis ou des interlocuteurs invisibles.
3. Chapitres 12 à 14 : **après les lots 0 à 3**.
4. Parade parfaite : **garder ±45 ms** et juger sur téléphone.
