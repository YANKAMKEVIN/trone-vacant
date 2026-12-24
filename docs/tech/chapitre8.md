# Chapitre 8 — la Forêt des Racines (Sika)

Source : dossier 08 v1, validé par Kevin le 10 décembre (« oui à tout »), Claude Doc
https://claude.ai/artifact/AkxQyFQ2gqVa3TmV6EvpHV. Carte : région `foret_des_racines` de
`data/monde/carte.json` (rive ouest) ; climat « Climats et milieux » v1, section 5.4.

## Plan en quatre lots (même méthode que le chapitre 5)

| Lot | Contenu | État |
|---|---|---|
| 1 | Dix lieux en volumes neutres, portes, climat (Pénombre), départ direct, tests de lieux | fusionné (PR 80) |
| 2 | Province `foret_racines` à deux camps (Villages du couvert, Rebelles), actes, refus et serment de Mâ Ekobo | fusionné (PR 81) |
| 3 | Combats (≈ 20 : singes, fourmis rouges, serpents, Grand Calao, Lance, hommes de Bakary qui fuient, Zoa en deux variantes), « Tenir 5 tours » contre Bakary (jamais de game over), Yandé, voie Lien, Appel de la Grande Couleuvre ; Sika 21 → 29 | fusionné (PR 83) |
| 4 | Les douze étapes, cinq quêtes et le secret du roi, Chroniques, bots Bois sacré et Paix des armes en CI | PR en cours |

## Lot 1 : les lieux

| Lieu | Fichier | Forme | Étapes du dossier |
|---|---|---|---|
| La lisière | `lisiere` | route 44 × 70 m, descend de 2 m | 1 (singes, fourmis rouges) |
| Ekok | `ekok` | clairière 48 × 48 m, village, hub | 2, 3, 8, 12 |
| Le couvert | `couvert` | route 70 × 44 m, fourche vers le vieux fromager | 4 (Yandé), accès au camp |
| Le camp rebelle | `camp_rebelle` | cuvette 34 × 34 m | 5, quêtes du camp |
| Le vieux fromager | `vieux_fromager` | parvis 36 × 44 m, Racines-chemins vers l'autel | 6 (Lien, Couleuvre), secret du roi |
| Le Ravin rouge | `ravin_rouge` | route 70 × 44 m, descend de 6 m jusqu'au barrage | 9, grande quête |
| La montée | `montee` | route 44 × 70 m, monte de 6 m, fourche au sommet | 10 |
| Le bois sacré | `bois_sacre` | cercle 34 × 34 m | 11 (choix Bois sacré) |
| La clairière de la reddition | `clairiere_armes` | aire 34 × 34 m | 11 (choix Paix des armes) |
| La lisière brûlée | `lisiere_brulee` | champ 36 × 36 m, sans porte (on y arrive par l'histoire) | 12 (Bakary) |

Tous les lieux ont un tracé (`trace`) : les quatre routes ont leur fausse route qui paie (souche
creuse, nid de calao, arbres à écorce rouge, grenier de chasseur) ; les six autres sont des
clairières tracées (une allée, un grand palier, le talus boisé autour), pour que le bord du monde
ne se voie jamais. Vérifiés par `tools/traces/verifier.gd` (0 problème).

**Climat.** Pénombre partout sous la canopée (guet réduit à 4 m, zone `canopee`) ; pas de
Pénombre à Ekok, dans la clairière de la reddition ni sur la lisière brûlée (milieux `clairieres`
et `lisiere_brulee` à état vide, nouveau : un état vide retire celui de la province). Ravin rouge
= milieu `ravines`, camp = milieu `camp_rebelle` (feu proche).

**Portes** (`data/recit/declencheurs/<lieu>.json`, scènes `ch8_porte_<lieu>_<porte>`), ouvertes
tant que `chapitre8.fini` n'est pas posé : lisière → Ekok ; Ekok → lisière (nord), couvert (est),
Ravin rouge (ouest), montée (sud) ; couvert → camp (est), vieux fromager (fourche nord) ; montée →
bois sacré (ouest du sommet), clairière (est du sommet). Chaque porte a son retour (test). Le lot
4 posera les conditions des étapes.

Départ direct : `--depart=chapitre8` (Sika niveau 21 à l'orée de la lisière, Ndèye et Coumba au
même niveau, voies Soin, Vision, Rempart, Voile, Appel ; chapitres 1 à 7 finis).

Tests : `tests/integration/test_chapitre8.gd` (climat et Pénombre, habillage, tracés valides,
portes dans les deux sens, rien de solide sur un point de passage, budget des trois niveaux) ;
`tests/unit/test_climate_resolver.gd` (Pénombre sous la canopée, jamais aux clairières).
Captures : `tools/capture/capture_chapitre8.gd`.

## Lot 2 : la province

Données `data/provinces/foret_racines.json` (même moteur que les chapitres 5 et 7 :
`core/allegiance/`). Camps `villages` (Villages du couvert) et `rebelles` ; chef Mâ Ekobo ; jure à
+20. Actes : `bois_sacre` (Rebelles +20, Villages −15), `paix_des_armes` (l'inverse), `zoa_vaincu`
(+15 aux deux), quatre quêtes d'habitants (`oreille_de_zoa`, `grand_calao`, `racines_qui_parlent`,
`blesses_du_camp`, +10 aux deux), `source_liberee` (+25), `village_brule` (−10, refus froid),
`desarmes_proteges` (phrase seule), `yande_recrutee` (Yandé +10 ; +5 Bois sacré, −3 Paix des
armes). Peur cachée `eau` : quatre indices (`gue_a_sec`, `jarres_gardees`, `pierres_source`,
`vision_barrage`), trois suffisent. Technique de province : `ombre_du_couvert` (+25 %).

Tests : `tests/unit/test_province_foret.gd` (histoire seule 17,5 refusée, une quête 27,5 jurée,
deux quêtes et la source 62,5, les deux choix se valent, village brûlé, Yandé, peur, technique,
phrases, aucun « Alma »).

## Lot 3 : combats, Yandé, Étreinte, Bakary

Bestiaire (`data/battle/combattants.json`) : singe voleur des racines, essaim de fourmis rouges
(Ronger : Armure brisée), serpent des racines, le Grand Calao (mini-boss, disparaît un tour sur
deux, Piqué tous les deux tours), l'éclaireuse (Yandé à l'épreuve, se rend à 40 %) ; Lance :
traqueur à torche, archer, homme de Bakary (frappe moins fort, **s'en va à mi-vie**), garde du
barrage, soldat ; le capitaine Zoa ; la Grande Couleuvre (épreuve : tenir, elle ne tombe pas) ;
Bakary (inabattable, pare et frappe toute la ligne).

Compagne **Yandé** (`yande`, niveau 21, deux dagues) : Ombre du couvert (deux coups rapides ; en
Pénombre, pas de Riposte : `sans_riposte_sous`), Lame basse. Sika gagne **Étreinte** (Appel de la
Grande Couleuvre, `technique.etreinte` / `deblocage.etreinte`, une fois par combat : recul d'un
tour entier et Ralenti).

**Le bois sacré qui brûle** (`core/battle/forest_fire.gd`, rencontre `incendie`) : tant qu'un
traqueur à torche est debout, un fromager prend feu tous les deux tours de table ; au troisième,
la Couleuvre se réveille et frappe tout le monde (30 % des PV max), une fois. Abattre les porteurs
arrête le feu. Annonces par l'événement « scripte ».

**Bakary « Tenir »** (`ch8_bakary`) : `entrainement` (tomber ne ramène jamais à la sauvegarde,
l'histoire continue), `tenir` 25 tours globaux (≈ cinq tours de table), Bakary inabattable.

Niveaux visés : 21 en entrant, 29 à la fin (`niveaux_vises` « 8 »). Lien et Étreinte fermés
jusqu'au vieux fromager (étape 6), Foudre fermée.

Simulation (200 combats, `tools/sim/sim_combat.gd`, Étreinte exclue comme les secrets) :

| Rencontre | Victoires | Visé | Tours |
|---|---|---|---|
| singes | 97,0 % | 85–100 | 31,2 |
| fourmis | 100,0 % | 80–100 | 27,4 |
| serpents | 100,0 % | 80–100 | 32,3 |
| yande | 100,0 % | 85–100 | 14,9 |
| couvert_traqueurs | 100,0 % | 75–100 | 25,4 |
| couleuvre | 100,0 % | 85–100 | 8,0 |
| betes_nuit | 100,0 % | 75–100 | 35,5 |
| calao | 90,5 % | 65–95 | 52,0 |
| ravin_poste | 99,5 % | 70–100 | 36,3 |
| barrage | 78,0 % | 65–95 | 52,8 |
| montee_torches | 100,0 % | 70–100 | 33,7 |
| montee_archers | 100,0 % | 70–100 | 30,7 |
| patrouille_ekok | 100,0 % | 80–100 | 20,6 |
| zoa_bois | 82,0 % | 60–90 | 54,0 |
| zoa_bois_leurre | 100,0 % | 60–100 | 34,2 |
| zoa_clairiere | 80,0 % | 60–90 | 53,5 |
| zoa_clairiere_leurre | 100,0 % | 60–100 | 34,5 |
| bakary | 100,0 % | 50–100 | 25,0 |

Tests : `tests/unit/test_chapter8_bestiary.gd` (rencontres, niveaux, verrous, Yandé, Ombre du
couvert, fuite des hommes de Bakary, feu du bois sacré, Bakary sans game over).

## Lot 4 : le récit, les quêtes, les bots

33 scènes `ch8_*` (`data/recit/scenes/`), déclencheurs, acteurs et combats posés dans les dix lieux
(`data/recit/declencheurs/`, `data/battle/placements/`). Raccord : le chapitre 7 fini, Kamé se
repose au foyer de Sombé (`sombe.ch8.json`, SE REPOSER) ; un rêve partagé passe à Sika, à la lisière.

| Étape | Lieu | Ce qui se joue |
|---|---|---|
| 1 | lisière | arrivée, singes et fourmis rouges en Pénombre |
| 2 | Ekok | Bakary passe à cheval et s'arrête, Zoa le presse ; Mâ Ekobo refuse (PARLER) |
| 3 | Ekok, le soir | SOIGNER l'enfant fiévreux ; jarres gardées ; la province entre aux Serments ; foyer |
| 4 | couvert | Yandé éprouve Sika (combat), puis guide l'équipe ; traqueurs aux racines |
| 5 | camp rebelle | Kassoum nerveux ; SOIGNER les blessés ; la nuit, le piroguier (« un fils du vieux roi soulève l'est ») |
| 6 | vieux fromager | l'arche des Racines-chemins : fragment « Ne lâche pas », voie Lien ; épreuve et Appel de la Grande Couleuvre (Étreinte) |
| 7 | Ekok, conseil | ultimatum de Zoa ; choix : Bois sacré ou Paix des armes |
| 8 | Ekok, la nuit | conséquences ; indices de la peur cachée |
| 9 | Ravin rouge | le poste, le fond et le barrage (brisé si la peur est comprise : grande quête) |
| 10 | montée | deux paliers gardés (torches et archers, dans un ordre ou l'autre) ; la porte du sommet suit le choix |
| 11 | bois sacré ou clairière | Zoa (le feu, ou les désarmés) ; sans ses deux éclaireurs si le faux message est passé ; Bakary fait enchaîner Zoa |
| 12 | lisière brûlée, puis Ekok | Bakary « Tenir » ; sa promesse (`bakary_promesse`, `bakary_a_vu_collier` faux, `bakary.estime` +5 s'il a tenu) ; Yandé rejoint Sika ; serment ou refus ; aveu de Mâ Ekobo si la source est libérée ; rêve vers le chapitre 9 |

Quêtes : l'oreille de Zoa (Kassoum, cache du guet : livrer ou faux message), le Grand Calao (femme
des greniers, nid du couvert), les blessés du camp (guérisseuse, arbres rouges du ravin), les
racines qui parlent (gardien du vieux fromager, ancien autel : secret du roi `foret_01`), la
source du Ravin rouge (trois indices sur quatre : le gué, les jarres, l'enfant, la Vision au
bord). Chroniques : chapitre 8 dans `data/recit/chapitres.json` et `data/chroniques/`.

Bots en CI : `chapitre8_bois` (histoire seule, refus poli à 17,5) et `chapitre8_paix` (quatre
quêtes, faux message, source libérée : la forêt jure à 72,5 et Mâ Ekobo avoue), équipe au
niveau 30 avec deux sels de réveil pour vérifier le déroulé (au niveau 29, l'IA du bot perd contre Zoa
avec sa graine fixe) ; les deux finissent sur le raccord du chapitre 9 (Kamé à la piste de limon). Tests : `tests/integration/test_chapitre8_recit.gd` (scènes,
raccord, ordre des étapes, porte du sommet, choix sans effet sur l'armée, faux message = deux
éclaireurs en moins, promesse sans collier, aucun « Alma », comptes du dossier, bots) et
`tests/unit/test_chapter_levels.gd` (montée de niveau réelle des chapitres 5 et 8).

### Valeurs par défaut [D] du lot 4

Toutes les répliques hors section 8 du dossier, les positions des déclencheurs et des acteurs ;
Yandé suit l'équipe dès l'étape 4 (elle se bat dans les combats suivants) et la rejoint pour de
bon à l'étape 12 (acte `yande_recrutee`) ; le camp se joue de jour, le messager dans la même
scène que les blessés ; l'oreille de Zoa sans jeu de guet (un regard depuis la cache) ; les
blessés finis dès l'écorce prise (Yandé la porte au camp) ; le gardien des racines au vieux
fromager plutôt qu'à Ekok ; la plume de calao remplacée par 90 Cauris tant qu'il n'y a pas
d'accessoires ; l'Étreinte améliorée par le secret du roi reportée ; Zoa avec un porteur de torche
(ou un archer) et deux éclaireurs, sans eux après le faux message ; réplique de Bakary au 3e tour
dite après le combat ; expérience des ennemis du chapitre doublée (×1,6 pour les bêtes du début,
Zoa inchangé) pour que l'histoire mène de 21 à 29 au rythme des combats ; Zoa à 850 PV et 400 de
Force (éclaireurs : 200 PV, 225 de Force).

### Valeurs par défaut [D] du lot 3

Stats et compositions de tous les combats ; Ombre du couvert (30 d'Énergie, 2 × 65) ; Étreinte
(35 d'Énergie, recul 1,0 = un tour, sans le recul du voisin du dossier) ; feu tous les deux tours de
table (le dossier dit « tous les trois tours »), Couleuvre 30 % ; « Tenir 5 tours » lu comme cinq
tours de table (25 tours globaux) ; l'épreuve de la Couleuvre se tient 8 tours globaux ; Yandé
niveau 21 ; Bakary tient presque toujours en simulation (le combat ne punit pas).

### Valeurs par défaut [D] du lot 2

Refus froid (« Tu es passée chez nous comme le vent… », du dossier, section 8) réservé au village
brûlé ; refus poli = section 4.2 ; phrases de « Ce qui a compté » hors dossier ; Yandé part de 0.

### Valeurs par défaut [D] du lot 1

Tailles, positions et orientations de tous les lieux, cases, greniers, abris et troncs ; hauteurs
et rayons des paliers ; trouvailles (baume, 60 et 40 cauris, tonique, 70 cauris) ; teintes
(vert mousse `5e7d3a`, terre rouge `9c3f26`) ; moments par défaut (bois sacré au soir, montée au
soir, camp au soir, clairière au matin) ; Ekok sans Pénombre (clairière du dossier, section 9).

### Dans la région continue (24/12)

Même récit, mêmes scènes, un seul lieu : voir `docs/tech/region.md`, deuxième région. Le jeu normal garde les dix petits lieux.
