# Budget de performance : le Galaxy S21 comme plancher

Décision de Kevin du 11 décembre : le jeu vise **au moins le Galaxy S21**. L'A53 et l'A17 ne sont
plus des cibles. Ce document fixe le nouveau budget et liste ce que la marge gagnée permet.

## Ce que valent les téléphones (mesures publiées)

3DMark Wild Life Extreme (UL Benchmarks, nanoreview), la mesure GPU la plus proche d'un jeu 3D :

| Téléphone | GPU | Score | Stabilité (chauffe) |
|---|---|---|---|
| Galaxy A53 (ancienne référence) | Mali-G68 MP4 | 635 | 99 % |
| **Galaxy S21 (Exynos 2100)** | Mali-G78 MP14 | **1 783** | 64 % |
| Galaxy S24 (Snapdragon) | Adreno 750 | 4 826 | (non relevé) |

- Le S21 vaut **≈ 2,8 fois l'A53** au pic, **≈ 1,8 fois** une fois chaud (64 % de stabilité).
- Le S24 vaut **≈ 2,7 fois le S21** : le niveau haut garde ses réglages.
- Mesuré sur le S24 (10 décembre) : 60 images/s stables au niveau haut, 394 000 triangles.

Le budget se règle donc sur le **S21 chaud**, pas sur son pic : une partie dure une heure.

## Ce qui change (PR du 11 décembre) [D]

Niveau **moyen** (`data/graphics/tiers.json`), celui du S21 :

| Réglage | avant (A53) | maintenant (S21) |
|---|---|---|
| échelle du rendu 3D | 0,85 | **0,9** |
| anticrénelage | FXAA | **MSAA 2×** (presque gratuit sur Mali, qui rend par tuiles) |
| ombre de la lune | 1024, dure | **2048, douce** |
| ombres des torches | non | **oui** (en double paraboloïde, comme au haut) |
| finesse des maillages (lod) | 2,0 | **1,5** |
| rayons de lune en volume | non | non (ils lisent la profondeur : restent au haut) |

Effets du climat au moyen (`data/climat/rendu.json`) : particules 0,6 → **0,8**, nappes de brume
0,5 → **0,75**. Effets de combat (`data/battle/mises_en_scene.json`) : particules 0,65 → **0,8**,
éclats en double **oui**.

Budget du moyen (`data/perf/budget.json`) : 300 → **450** appels de dessin, 400 000 → **600 000**
triangles, 1 → **3** lumières à ombre ; toujours 60 images/s (16,7 ms au 95e centile). La hausse
(× 1,5) reste sous l'écart du S21 chaud avec l'A53 (× 1,8). Le haut (S24) et le bas (hors cible)
ne bougent pas.

Estimé en CI ([SceneStats], 88 lieux) au nouveau moyen : au plus **219 appels et 376 000 triangles**
(le lieu le plus chargé), 3 lumières à ombre dans la salle du trône. Il reste donc **≈ 60 % de
triangles et ≈ 2 fois les appels** pour enrichir les lieux.

**À confirmer sur téléphone** : `tools/profile_device.sh --graphismes moyen` sur le S21+ de Kevin,
dans la salle du trône puis en plein air (`--climat lacs_de_brume:jour`). Si le 95e centile dépasse
16,7 ms, on retire d'abord les ombres des torches, puis le MSAA.

## Ce que la marge permet : pistes vers un réalisme stylisé

À choisir par Kevin (ce sont des choix de DA). Rangées du meilleur gain visible pour le moindre
coût en jeu. Le rendu `mobile` de Godot n'a ni SDFGI, ni SSAO, ni réflexions d'écran, ni brouillard
volumétrique : les pistes ci-dessous sont celles qu'il permet.

1. **Lumière indirecte précalculée (LightmapGI).** La lumière qui rebondit (la torche qui rosit le
   mur, l'ombre douce sous une table, le coin sombre) est calculée une fois sur le Mac et lue comme
   une texture : presque gratuit en jeu. C'est le plus grand pas vers le réalisme pour les lieux
   intérieurs et les villages. Coût : une cuisson par lieu, quelques Mo par lieu dans l'APK.
2. **Matières avec relief.** Aucune matière n'a aujourd'hui de carte de relief (normal map) ni de
   rugosité peinte : la pierre, le bois et le cuir paraissent lisses. Ajouter normal + rugosité
   aux textures Kling (une passe d'outil, sans crédit) donne la matière sous les torches. Coût
   modéré en mémoire, faible en calcul.
3. **Reflets locaux (ReflectionProbe).** Un reflet fixe par pièce pour le métal, l'or du trône,
   l'eau du fleuve et les sols cirés du palais. Mis à jour une seule fois : très peu cher.
4. **Densité du plein air.** 600 000 triangles laissent de quoi doubler l'herbe, les buissons et les
   cailloux en instances (lot 2 des banques libres : herbe sèche, fougères, rochers), avec le
   décor dense déjà prévu par niveau.
5. **Ombres plus nettes au loin (haut seulement).** Ombre de la lune en deux cascades sur le S24 :
   les arbres lointains gardent leur ombre.
6. **Étalonnage des couleurs.** Une table de couleurs (LUT) par région au-dessus du tonemap ACES
   déjà en place : coût nul, grosse cohérence de DA.

Recommandation : **1 puis 2**, d'abord dans la salle du trône (comparaison avant / après sur la
même prise), puis étendus lieu par lieu.

Sources : [UL Benchmarks, Galaxy S21 (Exynos 2100)](https://benchmarks.ul.com/hardware/phone/Samsung+Galaxy+S21+5G+(Exynos+2100)+review),
[UL Benchmarks, Galaxy A53](https://benchmarks.ul.com/hardware/phone/Samsung+Galaxy+A53+5G+review),
[nanoreview, S24 contre S21](https://nanoreview.net/ru/phone-compare/samsung-galaxy-s24-vs-samsung-galaxy-s21).
