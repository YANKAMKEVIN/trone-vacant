---
name: ui-theme-trone
description: Système visuel de l'interface du Trône vacant (bible UI/UX v0 validée le 9 décembre) — jetons de couleur, polices Marcellus et Barlow Semi Condensed, tailles, mouvement, panneaux à coins coupés, menu « Sceau solaire », interdits. À charger avant de créer ou de modifier un écran, un bouton ou un panneau.
---

# Thème de l'interface — Le Trône vacant

Source : bible UI/UX v0 (https://claude.ai/artifact/JfqrDPM4HtRhQFwaPdnPid), validée par Kevin
le 2026-12-09. Maquettes, HTML de référence et vidéo d'ouverture du menu :
`trone-vacant/conception/maquettes/` (dossier partagé du projet). La bible gagne sur les maquettes.

## Règle d'or

**Aucune couleur, taille ou durée en dur dans un écran.** Tout passe par `data/ui/tokens.json`,
lu par `UiTokens` (`core/ui_tokens.gd`) : `UiTokens.color("TURQUOISE")`, `UiTokens.size("cible_min")`,
`UiTokens.duration("lueur")`. Un nouveau jeton s'ajoute d'abord aux données.

## Langue visuelle

- Laiton fin, veine turquoise, nuit indigo. **TURQUOISE est la seule couleur qui dit « c'est ici »**
  (sélection, action principale, actif).
- Panneau : fond NUIT, filet LAITON 1,5 px, **coins coupés à 45° de 10 px** (pas de coins ronds), ombre douce.
- Sélection : filet TURQUOISE, LUEUR autour, veine lumineuse au bord gauche ; la lueur monte en 150 ms.
- Ornement unique : le chevron gravé, sur les titres et séparateurs, jamais sur un bouton.
- Icônes : traits fins de laiton, style gravure, une seule famille. La couleur ne porte jamais seule
  une information (toujours une icône ou un mot).
- Polices (OFL, inscrites au registre des droits) : **Marcellus** (lieux 64, titres 44, locuteur 30,
  capitales, OR) ; **Barlow Semi Condensed** (boutons 34 Bold capitales, dialogue 32 Medium, légende 24).

## Tailles et mouvement

Cible tactile ≥ 128 px à la référence 1080 p (≈ 48 dp) ; marge d'écran 64 px ; texte ≥ 24 px ;
joystick : anneau 260, pastille 110 ; bouton d'action 168. Micro-réactions 120–180 ms, panneaux
220–300 ms (glissement 40 px + fondu). Rien n'apparaît sèchement. 60 images/s : pas d'effet plein
écran lourd sur l'interface.

## Exploration

Trois éléments seulement : bouton du menu (haut droite, 128 px, 60 % d'opacité), joystick flottant
(moitié gauche, s'efface 400 ms après), bouton contextuel (bas droite, 168 px, seulement près d'un
élément utile, verbe : PARLER, EXAMINER…). Pouce droit = caméra ; retour derrière Kamé en 1,5 s.

## Menu du royaume : « Sceau solaire »

Six médaillons de laiton martelé (Équipe, Sac, Serments, Carte, Chroniques, Réglages) sur rayons
solaires gravés ; Kamé sur une **plaque de pierre rouge** encadrée d'or, portrait en médaillon ;
objectif sur un bandeau d'or aux pointes taillées. Entrée fermée = médaillon éteint et grisé, avec
la raison. Ouverture : le médaillon s'allume, **tourne sur lui-même en grandissant jusqu'au centre**
pendant que les autres partent vers les bords (≈ 1,2 s) ; fermeture = même mouvement à l'envers.

## Interdits officiels

Monnaie, niveau, XP ou objectif affichés en permanence ; mini-carte permanente, flèches au sol,
marqueurs au-dessus des PNJ ; plus d'un bouton permanent à droite en exploration ; fenêtre
« Vous avez trouvé… OK » ; pourcentage de loyauté ; pixel art, plastique, néons, hologrammes ;
couleur ou taille en dur ; texte < 24 px ou cible < 128 px.
