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
| échelle du rendu 3D | 0,85 | **0,75** (0,9, puis 0,75 après la mesure) |
| anticrénelage | FXAA | **MSAA 2×** (presque gratuit sur Mali, qui rend par tuiles) |
| ombre de la lune | 1024, dure | **2048, douce** |
| ombres des torches | non | **oui** (en double paraboloïde, comme au haut) |
| finesse des maillages (lod) | 2,0 | **1,5** |
| rayons de lune en volume | non | non (ils lisent la profondeur : restent au haut) |

Effets du climat au moyen (`data/climat/rendu.json`) : particules 0,6 → **0,8**, nappes de brume
0,5 → **0,75**. Effets de combat (`data/battle/mises_en_scene.json`) : particules 0,65 → **0,8**,
éclats en double **oui**.

Budget du moyen (`data/perf/budget.json`) : 300 → **450** appels de dessin, 400 000 → **600 000**
triangles, 1 → **3** lumières à ombre ; **30 images/s** (33,3 ms au 95e centile) depuis la mesure ci-dessous. La hausse
(× 1,5) reste sous l'écart du S21 chaud avec l'A53 (× 1,8). Le haut (S24) et le bas (hors cible)
ne bougent pas.

Estimé en CI ([SceneStats], 88 lieux) au nouveau moyen : au plus **219 appels et 376 000 triangles**
(le lieu le plus chargé), 3 lumières à ombre dans la salle du trône. Il reste donc **≈ 60 % de
triangles et ≈ 2 fois les appels** pour enrichir les lieux.

## Mesure sur le S21 de Kevin (11 décembre)

Galaxy S21 Ultra américain (SM-G996U1, **Snapdragon 888**), écran à 60 Hz, APK de `main` avec le
moyen relevé. 20 s par mesure, téléphone refroidi avant (état thermique 1 sur 6) :

| Lieu | niveau | p95 | moyenne | images/s | appels | triangles |
|---|---|---|---|---|---|---|
| salle du trône | moyen | 34,7 ms | 28,9 ms | 35 | 38 | 393 000 |
| salle du trône, après 10 min | moyen | 44,1 ms | 38,1 ms | 26 | 38 | 393 000 |
| salle du trône | haut | 41,6 ms | 32,4 ms | 31 | 40 | 393 000 |
| salle du trône | bas (plafond 30) | 33,3 ms | 33,3 ms | 30 | 54 | 184 000 |
| sentier des brumes (ch. 1) | moyen | 25,8 ms | 21,3 ms | 47 | 193 | 466 000 |
| grande cour (palais) | moyen | 23,1 ms | 20,6 ms | 49 | 59 | 226 000 |
| banc du climat, averse | moyen | 16,7 ms | 16,7 ms | 60 | 48 | 47 000 |

- **La limite est le coût par pixel**, pas le nombre d'objets : la salle du trône (38 appels,
  393 000 triangles, sous le budget) est le lieu le plus lent ; six torches éclairent toute la nef,
  avec deux ombres, le halo, le brouillard et la lumière cuite.
- **La chauffe coûte ≈ 25 %** : après 10 min, Android bride le téléphone (état 3, « sévère »).
  Au début, le téléphone était aussi à 2 % de batterie en charge rapide, ce qui le chauffait.
- **Décision de Kevin (11 décembre)** : 30 images/s stables au niveau moyen, visuels gardés ; le
  haut (S24) reste à 60. Budget du moyen : 33,3 ms au 95e centile.

Essais de 10 min suivants (salle du trône, moyen à 30 images/s, téléphone en charge) :
tel quel 26 images/s (p95 55,7 ms) ; sans ombres des torches 27 (54,9 ms, triangles de 476 000 à
215 000) ; sans ombres des torches et FXAA 24 (58,6 ms). Alléger la carte graphique ne change
presque rien : la limite serait le processeur bridé par la chaleur. La mesure donne désormais
`temps_ms` (moyenne et 95e centile) : `process` (scripts et animations jusqu'au dessin),
`physique`, `rendu_cpu` et `rendu_gpu`. Sur un ordinateur sans carte graphique (rendu
logiciel), les deux temps de rendu ne sont pas fiables.

**Ce qui limite** (mesure `temps_ms`, PR 150) : la carte graphique. Processeur (scripts,
physique, préparation du rendu) sous 4 ms, même chaud ; carte graphique 28,5 ms à froid, 38 ms
après 10 min. Couper les tissus ne change rien.

**Coût réel de chaque réglage** (sans plafond, `--reglages max_fps:60`, 20 s à froid ; sous le
plafond de 30, Android baisse la fréquence de la carte graphique et masque les écarts) :

| Réglage seul | carte graphique (moy. / p95) | gain |
|---|---|---|
| moyen tel quel | 24,5 / 29,4 ms | — |
| **rendu à 0,75** | **18,1 / 22,0 ms** | **− 6,4** |
| rendu à 0,5 | 18,9 / 19,0 ms | − 5,6 (rien de plus sous 0,75) |
| sans ombres des torches | 23,6 / 24,7 ms | − 0,9 |
| ombres dures en 1024 | 24,0 / 26,1 ms | − 0,5 |
| sans halo ni brouillard | 27,0 / 30,7 ms | aucun (bruit) |
| FXAA au lieu du MSAA 2× | 28,4 / 32,6 ms | **+ 3,9** (le MSAA reste) |

**Retenu** : rendu à 0,75, tout le reste du moyen gardé (MSAA 2×, ombres des torches, ombres
douces, halo, brouillard). Vérifié 10 min dans la salle du trône : **18 000 images en 600 s,
30 images/s tenues** (33,34 ms en moyenne, 33,33 au p95), état thermique 1 → 3. Seuil du budget
porté à 33,4 ms (une image à 30 images/s mesure 33,33 ms).

Outil : `tools/profile_device.sh` prend `--depart <lieu>`, `--reglages <clé:valeur,…>` (option de
lancement `--reglages`, APK debug seulement) et relève l'état thermique avant et après.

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

**Fait** : 1 et 2 dans les intérieurs (lots 1 à 3, `docs/tech/lumiere.md`) ; 3 (reflets locaux) dans les
mêmes salles, **au haut seulement** (mesure ci-dessous).

## Marge mesurée le 12 décembre (S21, moyen, sans plafond)

`main` avec les reflets locaux, salle du trône, `--reglages max_fps:60,…`, 20 s ; « chaud » : juste
après 10 min sans plafond (état thermique 3). Une passe par réglage : un écart d'environ 1 ms est du
bruit.

| Réglage | carte graphique à froid (moy. / p95) | à chaud (moy. / p95) |
|---|---|---|
| moyen avec reflets | 22,3 / 22,6 ms | 29,5 / 35,2 ms (moyenne des 10 min) |
| **sans reflets** | **17,7 / 17,8 ms** | 28,9 / 30,6 ms |
| rendu à 0,80 | 25,1 / 25,3 ms | 35,4 / 39,5 ms |
| rendu à 0,85 | 25,9 / 26,0 ms | — |
| rayons de lune en volume | 21,4 / 21,4 ms | 28,0 / 30,4 ms |
| lacs de brume (plein air) | 13,3 / 13,4 ms (60 images/s) | — |

- **Reflets locaux** : 4,6 ms de carte graphique et 130 Mo de mémoire vidéo (atlas de 64 sondes par
  défaut). Avec eux, le p95 à chaud (35,2 ms) dépasse le budget (33,4) : **retirés du moyen**,
  gardés au haut, atlas réduit à 4 sondes (`reflection_count`).
- **Résolution** : à 0,80, on passe sous 30 images/s à chaud. Elle reste à 0,75.
- **Rayons de lune** : aucun surcoût mesurable, à froid comme à chaud. Meilleur candidat pour le
  moyen, à confirmer par 10 min à 30 images/s avant de les activer.
- **Plein air** : 13 ms de carte graphique, donc environ 20 ms de marge par image à froid. C'est là
  que le moyen peut gagner (densité, piste 4).

## Haut de gamme non bridé : deux versions des modèles (15 décembre)

Décision de Kevin du 15 décembre : un S24 ou un S25 doit avoir l'expérience complète, sans être
bridé par le S21. Règle de production désormais : **produire en haute qualité, puis dégrader
pour le S21**.

- **Niveau choisi par le téléphone** (`data/graphics/devices.json`, inchangé) : S23, S24, S25 et
  ordinateur au **haut** ; S21 et S22 au **moyen** ; le joueur peut changer dans les Réglages.
- **Personnages en deux versions** (`core/graphics/model_variants.gd`) : `<id>.glb` (celui de
  `data/personnages/modeles.json`) est la version allégée du S21 ; `<id>_haut.glb`, posé à côté,
  est la version détaillée, chargée quand le niveau a `"modeles": "haut"` et que le fichier
  existe (sinon l'allégée, jamais de trou). Mêmes noms d'os et mêmes animations, contrôlés par
  `tools/check_characters.py` ; Kamé ([KameModel]) et tous les autres corps ([CharacterModel])
  passent par `CharacterModel.resolve`. Un changement de niveau en jeu vaut pour le lieu suivant [D].
- **Budgets de la version haute** (`haut` de chaque classe, `data/personnages/budget.json`) [D] :

| Classe | allégée (S21) | haute (S23 à S25) |
|---|---|---|
| héros, principal | 22 000 / 24 000 triangles, textures 2048 | **60 000**, textures **4096** |
| nommé | 12 000, 1024 | **40 000**, 2048 |
| soldat | 12 000, 1024 | **30 000**, 2048 |
| figurant | 6 000, 1024 | **15 000**, 2048 |

  Visage et coiffure HD gardent leur budget (déjà au niveau d'un gros plan).
- **Niveau haut** (`data/graphics/tiers.json`) : tout est déjà allumé (rendu plein, MSAA 2×,
  ombres des torches, rayons de lune, reflets locaux, décor dense, tissus, 60 images/s) ;
  l'ombre de la lune passe de 2048 à **4096** [D]. Budget de scène du haut
  (`data/perf/budget.json`) : 600 → **800** appels, 800 000 → **1 200 000** triangles [D], 60
  images/s gardées. La distance de vue n'est bridée à aucun niveau (le lointain règle la caméra
  au même point partout) : rien à relever.
- **Décor** : pas de seconde version des fichiers, car la lumière cuite retrouve chaque maillage
  par son chemin et ses UV2 ; il garde les niveaux de détail fabriqués par Godot à l'import
  (`lod_threshold` par niveau).
- **Paquet** : les versions `_haut.*` ont leurs propres plafonds (`texture_max_px_haut` 4096,
  `model_haut_max_kb` 50 Mo, `assets_haut_max_mb` 250 Mo, `tools/check_budget.py`). Elles partent
  aujourd'hui dans l'APK de tous les téléphones ; les servir seulement au haut demandera la
  livraison par lots du Play Store (Play Asset Delivery), à faire avant la mise en vente.

**À mesurer sur S24** (pas de téléphone ici) : `tools/profile_device.sh --graphismes haut` dans la
salle du trône et le sentier des brumes, ombre 4096 et premiers personnages `_haut` compris (Coumba, Nanga, Tchakounté, Kalla, Ndèye, Tano : 40 000 triangles, textures 2048). Si
le S24 passe sous 60 images/s, l'ombre redescend d'abord à 2048.

Sources : [UL Benchmarks, Galaxy S21 (Exynos 2100)](https://benchmarks.ul.com/hardware/phone/Samsung+Galaxy+S21+5G+(Exynos+2100)+review),
[UL Benchmarks, Galaxy A53](https://benchmarks.ul.com/hardware/phone/Samsung+Galaxy+A53+5G+review),
[nanoreview, S24 contre S21](https://nanoreview.net/ru/phone-compare/samsung-galaxy-s24-vs-samsung-galaxy-s21).

## Mesure de tous les lieux, personnages compris (28/12)

`godot --headless --path . -s tools/perf/mesure_lieux.gd` (≈ 2 min, 103 lieux) puis `python3 tools/perf/tableau_lieux.py` : triangles
de chaque lieu au niveau bas, à son moment le plus chargé, contre le budget. Une mesure, pas un test bloquant.

- **Moment** ([StoryMoments]) : pour chaque arrivée de la campagne (lieu, chapitre, éclairage), départ de `data/debug_start/`, puis
  réunion des conditions `si` compatibles entre elles qui pose le plus de triangles. C'est un majorant.
- **Compté** : géométrie entière des maillages visibles, avec les fichiers que le niveau charge vraiment ; héros, compagnons, récit,
  figurants (déjà limités par `habitants` et `foule`), faune, ennemis postés. Région : œil posé sur chaque personnage du moment,
  décor selon ses distances d'affichage, corps à moins de 60 m [D].
- **Pas compté** : combats (arène et jusqu'à 8 combattants), effets, bustes des dialogues, acteurs qu'une scène fait entrer, décor lié à
  un drapeau secondaire. Les niveaux de détail que Godot prend au loin et ce qui est hors champ allègent le vrai rendu : seul le
  téléphone (`tools/profile_device.sh`) dit le coût réel.

## Niveau bas : corps et objets allégés (28/12)

Le niveau bas chargeait les mêmes modèles que le S21. Il a maintenant `"modeles": "bas"` (`data/graphics/tiers.json`), réglé par
`data/graphics/allegement.json` ; moyen et haut ne changent pas.

- **Corps** ([BodyLighter]) : au chargement, chaque maillage prend pour géométrie un des niveaux de détail calculés par Godot à l'import
  (écart ≤ 17 mm au corps, 3,5 mm au visage, 14 mm à la coiffure [D]). Mêmes sommets, UV, os et matières, aucun fichier de plus. Un corps
  sans niveau assez fin (Yao, Koffi, Awa, Bakary…) reste entier : à moitié, sa peinture se fend. Le corps du griot est exclu.
- **Objets** (`<objet>_bas.glb`, `tools/assets/objets_bas.py`) : forme réduite, dépliée à neuf, peinture reportée de l'original. Seulement
  dans les lieux de `decor.lieux`. Objet neuf : ligne dans `tools/assets/objets_bas.json`, outil, import (`compress/mode=2`), planche.
- **Planche avant/après** : `tools/capture/capture_allegement.gd`. Tests : `tests/integration/test_niveau_bas.gd`.
- **Grande cour** : fête 372 495 → 242 900 triangles, couronnement 401 451 → 248 600, tous les personnages du récit présents.

## Modèles quantifiés (24/12)

`tools/assets/quantifier_glb.py` range normales, UV et poids d'os sur 16 bits (écart ≤ 0,00013), indices sur 16 et numéros d'os sur 8 : 38,8 Mo libérés
sur 386 modèles, sans changement visible. À passer sur tout modèle neuf qui ne vient pas de `tools/blender/jeu_*.py`.

## Poids de `assets/` : une image ne compte qu'une fois

À l'import, Godot extrait les images d'un `.glb` à côté du modèle et n'affiche que ces copies. Les modèles du décor
et des animations désignent donc leur image par son adresse au lieu de l'embarquer
(`tools/assets/textures_externes.py --ecrire`, vérifié par `check_budget.py`) : 33,6 Mo de moins, scènes importées
identiques. Après l'ajout d'un modèle de décor : importer, lancer l'outil, réimporter, commiter. Le gain porte sur le
dépôt, pas sur l'APK (il ne contenait déjà que les copies). Réserve : 38 Mo de même nature chez les personnages, à
prendre seulement quand les outils de visage et de coiffure sauront lire une image à côté du modèle.
