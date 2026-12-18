# Cour d’Ekondo — duel en mouvement

Branche `codex/cour-ekondo-3d`, PR #340, sans fusion.

## Périmètre et méthode

Duel isolé Kamé enfant–garde dans la vraie cour, jusqu’à la victoire : attente en garde,
estoc, riposte, second estoc fatal et retours complets. Vrais corps, règles, dégâts, chute,
caméra et HUD ; banc de présentation, pas un parcours de campagne ni une saisie humaine
des timings actifs. Rendu distant Xvfb/Dummy ; tests locaux headless/Dummy. Aucun écran local,
son ou téléphone. Les PNG de cour immobile précédents ne suffisent pas à cette revue.

Référence avant : code `240daa7c`, run `50192709367`. Le vieux banc ne forçait pas le niveau
haut ; sa qualité n’était pas explicitée. Corrigé pour le rendu final, et contrôlé dans
le manifeste. Les durées et les mouvements sont comparables ; ne pas présenter les deux
films comme un comparatif photométrique à réglages identiques.

## Trois défauts ciblés [D]

1. Approche trop lente : environ 4,13 s jusqu’au contact de Frapper. Bond rasant, avec poussée
   et réception avant l’horloge offensive, bras et prise de Claude conservés.
2. Retrait trop long : l’action entière prenait environ 8,67 s. Recul bref après attente
   complète de la récupération de l’estoc, sans accélérer le clip original ni avancer le
   tour suivant avant le retour à sa place et la libération des appuis.
3. Le garde attendait avec son repos d’exploration et y retournait après son coup. Base
   locale au corps du duel, issue de sa préparation de lance, respiration conservée.
   Groupes et exploration gardent leurs poses. La chute ne remet pas le garde debout.

Réglages dans `data/battle/presentation.json`, `duel_lance` : vitesse de déplacement,
durée bornée, élévation de 14 cm à taille adulte, flexion de 4,5 cm et phases d’appui.
Le bond est une correction procédurale de déplacement et de jambes ; aucun nouveau clip
Blender ou Mixamo n’est annoncé. Les autres techniques, les cibles basses, les corps
immobiles, les adultes et la 2D conservent leurs replis.

Premier contrôle headless : même corps, trois résolutions réelles, dégâts 79 /58 /82,
retours exacts et victoire. 22,04 s pour le banc contre 36,28 s avant ; Frapper touche en
1,37 s et se termine en 3,13 s, sans accélération de son animation source. Ce contrôle
ne vaut pas validation visuelle.

## Validation restant à consigner

Revue native avant/après et sélection finale de tests en cours. Ne pas annoncer la qualité
artistique finale, les FPS, la nuit ou le parcours complet de caméra comme validés.
