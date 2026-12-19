# Repeinture et intégration du garde à la lance

Suite à la direction de Kevin, le menu montré dans la preuve initiale ci-dessous a
été remplacé par le [menu compact à droite](menu-combat-droite.md), relu sur un nouveau rendu natif.

## Livré

La garde pilote approuvée par Kevin sert de référence aux cinq nouvelles peintures.
Les six gestes gardent le costume, le visage adulte et la peinture dessinée : garde,
élan, estoc en fente, parade diagonale, recul sous le coup et victoire lance dressée.
Production avec l'outil image_gen intégré ; sources originales, prompts et identifiants
conservés dans [`art/deux_d/garde_lance/`](../../art/deux_d/garde_lance/README.md).

La planche de combat passe de 2046 ×520 à **2040 ×2048** : cases de 680 ×512,
trois colonnes et deux lignes par orientation. L'adulte reste haut de 1,75 m ;
hauteur utile debout ≈450 px au lieu de 202. Cela correspond à 257 px/m, encore
un peu sous les 287 px/m de Kamé. Le fichier livré pèse environ 1,30 Mio.
Les peintures d'exploration du garde restent à harmoniser dans un autre lot.

Appuis et repères main, pointe, cible et parade recalés. La première revue native
a fait corriger l'ancrage d'estoc : le pied arrière porte la fente. Le rangement
du groupe ennemi pouvait ensuite rapprocher les racines trop fortement ; un ajustement
du rang allié après rangement conserve l'intervalle de contact commun aux deux lances,
avec 2 cm de marge [D], sans sortir les alliés de l'écran ni déplacer leurs racines en attaque.

## Vérifications locales

- **29 tests GUT /126 assertions** : gestes, contacts dans les deux sens, appuis,
  retour, carte d'équipe, séquences peintes et rangement des groupes.
- **4 tests GUT /300 assertions** : contours et poches de toutes les planches.
  Bord clair du nouveau garde : **0,752 %**, plafond de 2 % conservé.
- **4 tests Python** : source des douze cases et miroirs, lame manquante détectée,
  ouverture du film et rejet d'une lance hors champ dans le catalogue.
- Sept cas du banc headless réussis ; 24 rectangles peints du catalogue dans le cadre
  en paysage. Données, plafond de taille du code et budget des assets respectés.
- Comparateur d'assemblage exécuté sous Pillow 11.3 et 13 : écart d'anticrénelage
  mesuré sur la victoire, alpha maximal 12/255, RMS prémultiplié <0,19/255.
  Le test exige une peinture prémultipliée quasi identique, un contour à un pixel
  et des miroirs livrés strictement identiques, plutôt qu'une égalité binaire interversions.

Tous les tests locaux utilisent `--headless --audio-driver Dummy`. Rendus uniquement
sous Xvfb distant, conversion `ffmpeg -an`. Aucun téléphone ni fenêtre locale.

## Preuve native

Dernier rendu réussi sur le code `ff12b7fe`,
[run 49947268400](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/49947268400).
**47 PNG relus** : douze cases de jour, douze de nuit, sept séries garde/impact/retour,
menu au focus manette et en anglais. Film muet de **21,97 s** échantillonné autour
de la riposte et du combat en groupe. Dérive de racine : **0 m** dans les six cas
de référence ; écart maximal au marqueur : **33,3 ms** (une image à 30 i/s).
Le cas « avant » utilise les nouvelles peintures avec le placement historique,
pas les anciens dessins. Le groupe complet comprend Kamé, Alma, deux gardes et un porte-brandon.
Le catalogue centre le garde pour montrer aussi la lance entière tournée à droite ;
la formation du duel est rétablie avant de jouer les actions.

[Duel, parade et nuit](../../art/deux_d/garde_lance/native/duel-final.jpg) ·
[Catalogue jour, gauche](../../art/deux_d/garde_lance/native/revue-jour-gauche.jpg) ·
[Catalogue jour, droite](../../art/deux_d/garde_lance/native/revue-jour-droite.jpg) ·
[Catalogue nuit, gauche](../../art/deux_d/garde_lance/native/revue-nuit-gauche.jpg) ·
[Catalogue nuit, droite](../../art/deux_d/garde_lance/native/revue-nuit-droite.jpg) ·
[Groupe](../../art/deux_d/garde_lance/native/revue-actions-2.jpg).
Les mesures et empreintes des PNG sources sont conservées dans `native/preuve.json`.
Résultats de la CI complète et état courant dans la [PR #339](https://github.com/YANKAMKEVIN/trone-vacant/pull/339).

Le banc utilise des transitions entre ses cas ; ce n'est pas une vidéo de campagne.
Les six poses sont des images dessinées, pas une animation squelettique continue.
