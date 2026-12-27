# Visages HD des héros vus de près (lot B3)

Étude « Le Trône vacant face à Expedition 33 », voie B, lot B3 : Kamé et Alma adultes, Essomba,
Ndoumbé, Sékou et Tidiane refaits pour les gros plans des dialogues. Planche avant/après :
`docs/tech/captures/visage_hd_b3.jpg`.

## Le problème

Les héros sortent de Meshy à environ 20 000 triangles et une texture de 2 048 px pour tout le
corps : la tête n'a que 600 à 1 400 triangles et une dizaine de pixels par centimètre. De près,
le menton et le nez sont anguleux, les yeux et la barbe flous.

## La chaîne (`tools/assets/visage/`, numpy seulement, sans Blender)

`python3 tools/assets/visage/visage_hd.py assets/personnages/<id>/<id>.glb [--repeint DOSSIER]`

1. **Découpe** (`maillage.py`) : les triangles dont les trois sommets dépendent surtout des os
   Head, HeadTop_End ou Neck quittent le corps et deviennent le nœud **`Visage`**, qui partage le
   squelette du corps. Les sommets confondus (coutures de l'atlas) sont soudés.
2. **Subdivision** : deux niveaux 1 → 4 (×16 triangles). Les milieux intérieurs suivent la
   tessellation de Phong (force 0,6 [D]) : silhouette arrondie, traits gardés. Le bord reste droit
   pour ne jamais ouvrir de fente avec le cou du corps. Poids de peau moyennés puis 4 os gardés.
3. **Carte UV à elle** : longitude autour du centre de la tête (couture derrière, triangles de
   couture dédoublés en u + 1, texture en répétition) ; au-dessus du centre l'élévation (le crâne,
   v de 0 à 0,55), en dessous la hauteur (le cou).
4. **Cuisson** (`cuisson.py`) d'une texture **2 048 × 1 024** (JPEG 90, image `visage` du GLB) :
   chaque texel reprend la couleur d'origine ; les coques intérieures (bouche, doublures) ne
   recouvrent jamais la peau (la plus éloignée du centre gagne).
5. **Repeinture** (option `--repeint`) : `--vues DOSSIER` rend la tête de face et à ±40° (albédo,
   2 048 px) ; on la fait repeindre (Kling `image_to_image`, modèle `gemini-3-pro-image`, 2K,
   20 crédits, avec l'image de référence du héros), puis l'outil la recolle : recalage par
   corrélation de phase, accord des tons, poids en cosinus³ face à la vue, test de profondeur,
   fondu vers l'origine sur trois anneaux au bord du morceau. **Sous le menton**, une couleur
   repeinte n'est gardée que si elle reste proche de l'origine (écart moyen 0,12 [D]) : la
   repeinture inventait de la peau sur les cols d'Alma et de Ndoumbé.
6. **Masque** `<id>_visage_peau.png` (1 024 × 512), tiré du masque du corps à pleine résolution
   puis réduit, déclaré `masque_visage` dans `data/personnages/peau.json`. [SkinLook] le pose sur le
   nœud `Visage` (sans masque : noir, aucune peau inventée).

Le GLB d'entrée est celui de git (avec sa coiffure en pièce à part s'il en a une) ; l'outil
refuse un GLB qui a déjà son visage. Ndoumbé et Essomba gardent leur tête d'un seul tenant : leur
couronne et leur barbe ne se lisent pas comme une coiffure.

## Budget et téléphone

`data/personnages/budget.json`, classe `visage` des héros et principaux : 24 000 triangles et
2 048 px au plus [D], comptés à part du corps par `tools/check_characters.py`. Mesuré : de 11 000
(Sékou) à 22 000 triangles (Ndoumbé, couronne comprise). Texture : 2 048 × 1 024 (environ 30 px/cm,
trois fois l'origine), dans la limite de 2 048 px du budget mobile, compressée pour le GPU
(`compress/mode=2`, mipmaps) comme les autres textures 3D. Godot fabrique les niveaux de détail à
l'import : de loin, en exploration, le visage tombe à quelques milliers de triangles.

## Tests

- `tools/assets/visage/test_visage.py` (CI, contrôles) : subdivision, bord droit, couture UV,
  répétition, coque extérieure gagnante, col préservé sous le menton.
- `tests/integration/test_face_hd.gd` : chaque héros a son `Visage` habillé de son masque, le
  masque garde sa peau, budget compté à part.
- Planche : `godot --path . -s tools/capture/planche_gros_plan.gd -- [ids] [--sans-visage] [--nom=x]`
  (gros plan de face et de trois quarts, `build/planche_gros_plan/`).

## Humains nommés TRELLIS (lot A14)

Les huit humains du lot A13 (Boué, Éla, Ramata, Tchami, Nafi, Abena, Tidiane adulte, Sœur Ahou)
sortent de TRELLIS : tête de 600 à 1 700 triangles, yeux flous et comme fermés, peau trop claire.
Même chaîne que B3, avec trois différences :

1. **Repeinture gratuite** sur la génération illimitée du site Higgsfield (Nano Banana Pro) au
   lieu de Kling : les trois vues de `--vues` côte à côte (−40°, face, +40°) sont montrées au site
   par une capture d'écran, avec le portrait du personnage en seconde référence (prompt « repaint
   the first image… », 16:9). Une seule génération à la fois (deux places partagées par le compte).
2. **Recadrage** (`cadrer_repeint.py [--triptyque]`) : la capture change la taille et la place des
   têtes, et la repeinture ajoute parfois des épaules ; l'outil retrouve chaque tête sur le fond
   gris (gris des coins du haut, plage reliée ligne à ligne pour laisser un bord assombri ou un
   corps flou ajouté, arrêt à la ligne qui s'élargit d'un coup) et la ramène dans la boîte de la
   vue d'origine. Quand la repeinture agrandit la tête, lui ajoute un cou ou change la coiffure,
   `recaler_reperes.py` porte les 478 repères du visage de la repeinture (MediaPipe Face
   Landmarker, lus aussi sur le rendu flou de TRELLIS) sur ceux de la vue par une similitude
   (Umeyama), gardée si l'erreur moyenne reste sous 12 % de l'écart des yeux [D]. Sans
   MediaPipe (`pip install mediapipe` ; modèle Apache 2.0 téléchargé dans `build/modeles/`),
   repli sur `recaler_traits.py` (contours, corrélation par FFT, gardé si net). Là où la tête de
   la vue dépasse la repeinture recalée, le rendu d'origine reste (`combler`). Les deux étapes
   (boîte puis repères) sont composées en une seule transformation appliquée à toute la
   repeinture, menton et cou compris : passer par le cadre de la vue rognait le bas d'une tête
   que les repères rétrécissent ensuite (barbe de Tchami, menton de Ramata de profil).
   `--repeint` finit le recalage au pixel.
3. **Masque du visage** relu dans la texture repeinte (`masque_repeint.py`) : le masque tiré du
   corps prenait la moitié du crâne pour des cheveux, et le relief des cheveux crépus piquait le
   front de points clairs. Peau : écart ΔE à la couleur du milieu du visage (clarté pleine vers le
   sombre, faible vers le clair, pour garder les reflets), d'un seul tenant avec le milieu du
   visage (un foulard de même teinte n'est pas recoloré) ; canal des cheveux vide [D] : la
   repeinture porte déjà cheveux courts, foulards et barbes, que le relief du shader grisait
   d'un grain clair.

Avec la correction de peau à 0,9 [D] pour les modèles TRELLIS (`data/personnages/peau.json`) et la
mesure de peau qui écarte les trous noirs des textures (`masque_peau.py`, garde-fou
`tools/assets/test_mesure_peau.py`). Planche avant/après : `docs/tech/captures/visage_a14.jpg`.

## Reste à faire

- Tenues : fait pour les six héros. `tools/assets/visage/buste_hd.py` détache le haut du corps
  (34 cm sous le sommet, bras exclus) en nœud `Buste` avec sa texture 2 048 × 1 024 et son masque
  de peau (`masque_buste`), repeint par Kling (20 crédits par héros, même recollage que le
  visage ; une sortie doublée est rognée à la main avant le recollage, Ndoumbé). Planche
  `docs/tech/captures/bustes_hd.jpg`.
- Coiffures : refaites en mèches modélisées pour Kamé adulte, Tidiane, Alma adulte et Sékou
  (`docs/tech/coiffure.md`).

## Mimiques (23 décembre 2026)

Les quatorze visages HD clignent des yeux, parlent et montrent leur humeur, sans os, sans forme ajoutée ni
texture en plus : la peinture glisse dans sa carte UV (`game/characters/face_warp.gdshaderinc`, inclus par le
matériau des peaux, coupé quand `visage_vivant` vaut 0). [FaceLife] règle deux paramètres par personnage
(`mimique`, `sourire`) et ne calcule rien à plus de 9 m de la caméra. Repères de chaque visage et humeurs :
`data/personnages/mimiques.json` ; la bouche suit les mots qui s'écrivent ([DialogueStaging]).
**Nouveau visage HD** : relever ses repères sur la texture `Visage` (test `test_face_life.gd`).
**Regard** : les iris glissent vers l'interlocuteur (`FaceLife.look`), avec de petites saccades.
**Corps d'un seul tenant** (`"projete": true`) : la peinture du visage est en morceaux dans l'atlas, donc les repères sont
donnés en mètres autour de l'os de la tête, et le glissement est reporté dans la carte UV par ses pentes (`visage_projete`).
Aucun fichier ajouté. Relever les repères : rendu de face, squelette au repos. Essai sur le corps de Kouassi approuvé sur
capture par Kevin (23/12), puis étendu à 27 corps (leurs variantes de tenue en profitent) :
- 17 complets (yeux, sourcils, bouche, regard) : garde, porte-brandon et capitaine d'Essomba, Seydou, Modou, Akissi, Bakary,
  Mariam, Awa, Yao, Koffi, berger, marchand, Kamé, Alma, Nalé, Fatou ;
- 10 à la bouche seule, yeux peints fermés ou flous : archer, élève, frère Tamo, collecteur, Coumba, Nanga, Ndèye, chasseur au
  bouclier, Kalla, Tano. Leur peinture est à refaire (génération payante, à chiffrer) ;
- sans mimique, visage illisible : chasseur aux pièges, colosse de fer (Tchakounté a reçu une tête le 26 décembre, plus bas).

**Paupières** : la peau n'est plus étirée sur l'œil, une paupière de couleur unie le couvre (`paupiere`, calculée par
`tools/assets/visage/paupieres.py` ; berger éclairci à la main, ses yeux sont peints dans l'ombre).
**Sourcils d'Akissi** immobiles : une couture de sa peinture les traverse et les cassait (hauteur mise au ras de l'œil).
**Défauts trouvés au passage** : points du crâne accrochés à un bras (`tools/assets/tete_au_bras.py`, bonnet du berger) ; teinte de
tenue qui débordait sur cheveux, barbe et lèvres (`tools/assets/tenue_tete.py`, à passer après `tenue.py`).
Limite : la silhouette ne bouge pas (pas de mâchoire qui descend de profil).

## Corps repris sans génération (26 décembre 2026)

**Mère Étondè** (`tools/assets/corps_etonde.py`, réglages [D] `data/personnages/corps_etonde.json`) : elle
empruntait le corps armé de Ramata, comme Yandé, et l'or de la tenue débordait sur sa peau (bras chromés).
Elle a son fichier, `assets/personnages/etonde/etonde.glb`, tiré de celui d'Ahou : chaque texel connaît sa
place en 3D, donc l'étoffe bleue, les vagues blanches, la ceinture et les bracelets se posent en mètres ;
le masque de peau couvre bras, cou et pieds ; le visage est retouché (`retouche_visage.py`), le foulard
repeint, deux colliers de corail et de cauris sont modelés sur le corps. Le visage reste celui d'Ahou.
**Mère Aya** (`tools/assets/corps_aya.py`, réglages [D] `data/personnages/corps_mere_aya.json`) : d'Ahou, il ne
reste que le buste sous la robe, les mains, le squelette et la tête (outil d'Étondè). Robe à manches longues, fine
ceinture, châle sur l'épaule gauche (`habit.py`), jambes et pieds en sandales (`pied_sandale.py`) sont bâtis par le
calcul ; galons, plis et peau sont peints dans un atlas neuf de 1 024 px. Le ton du corps est lu au milieu du visage.
Pas de canne : la main d'Ahou reste ouverte dans toutes ses animations. Contrôle : `tools/assets/test_corps_aya.py`.
Contrôle : `tools/assets/test_corps_etonde.py`.

**Doyen Tchakounté** (`tools/assets/greffe_tete.py`, réglages [D] `data/personnages/greffes_tete.json`) : sa
tête comptait un millier de triangles et une peinture brûlée, rien à en sauver. Elle est retirée des deux
fichiers (allégé et `_haut`) et remplacée par le « Visage » de Sékou mis à ses proportions : peau à la teinte
de ses bras, barbe blanche pleine en relief, sourcils blancs, cheveux ras, toque brune brodée, cou neuf. Le
même outil unit la peau des bras et garde le cuir du tablier sous le seuil de l'or (il sortait chromé).
**Provisoire** : les traits restent ceux de Sékou. Un visage à lui demande une génération (portrait, puis
repeinture de trois vues de la tête, comme les visages du lot A14). Relancer :
`python3 tools/assets/greffe_tete.py tchakounte --sources DOSSIER` avec les deux GLB de `250c4731`.
Contrôle : `tools/assets/test_greffe_tete.py`.

**Kassoum** (`tools/assets/greffe_kassoum.py`, réglages [D] `data/personnages/greffe_kassoum.json`) : habillé
sur le corps de frère Tamo, il en gardait la tête, quelques dizaines de pixels sans blanc ni iris, brûlée en gros
plan de nuit. Il a maintenant son fichier : même corps en tunique verte (la cape n'est plus prise pour de la peau),
« Visage » de Boué vieilli d'après sa figure 2D, cou neuf. `traits_kassoum.py` l'en sépare [D] : joues creusées et
mâchoire serrée dans le maillage, paupières descendues, bouc, tempes grises, carrure à -15 % (mains intactes pour la
prise de l'arme), galons éteints, baudrier de cuir modelé et tendu par-dessus la cape. Contrôle : `tools/assets/test_greffe_kassoum.py`.

### Personnages nommés repris (`reprise_personnage.py`, `data/personnages/reprises.json`)

La repeinture des humains TRELLIS n'avait pris que sur une moitié du visage : éclats noirs sur
l'autre, joue orange, crâne à facettes. L'outil, sans génération, part du GLB d'avant (`--source`) :

- la bonne moitié est reportée en miroir et les grandes taches sont ramenées au ton de la peau
  (mesuré hors sourcils, yeux et bouche) ; cou, tempes et bras prennent ce ton ;
- cheveux ras : coque lissée sur la même carte UV, comptée dans le budget du visage, de couleur neutre et
  hors du masque (le velours des chevelures y fait un halo blond, un brun saturé brille comme du cuir) ;
- tenue : les fils sombres du bord des morceaux d'atlas sont effacés, l'étoffe est reteinte par zone 3D
  avec ses plis (mesurés morceau par morceau).

Ramata : queue en « corne » retirée, tresses collées et chignon (`tools/assets/coiffure/ras.py`), côtés
rasés, oreille peinte ramenée sur l'oreille modelée, peau plus foncée ; tunique, sangle et épaulière gardées telles quelles (option `garde`). Yandé et
Ngambi portent son corps : la peau de leurs textures (`variantes/`) est réécrite au même ton.
Boué : tunique brique et galon sombre à chevrons, d'après son portrait. Les chevrons
s'arrêtent à 11 mm du bord [D] (`motif.marge`) : crème, galon et tunique dans un même bloc de texture compressée font un carré gris.
Tidiane adulte : ses cheveux étaient sculptés d'un bloc, sans crâne dessous. Seul son visage est gardé ; le
crâne et les oreilles viennent de Boué, tournés, mis à l'échelle et raccordés (`coiffure/torsades.py`, options
`crane` et `torsades`). Raccord : visage et crâne sont coupés net le long d'une même courbe lisse, puis cousus par une bande de
peau qui reprend les sommets des deux bords (`coiffure/couture.py`, option `crane.couture`) ; la jointure avec le corps a la
même lumière des deux côtés et un ourlet dessous (option `cou`). Torsades noires et courtes, tempes en dégradé, yeux bruns repeints, plastron de cuir à sangles et rivets.
`modele_visage.py` (options `modele`, `oeil`, `lisses`, `sellerie`) peint les creux et arêtes du visage d'après le
relief du maillage. Cheveux ras de Boué en dégradé (`ras`, `couvre`, `fondu_haut_deg`) : la peau s'y devine.
Tests :
`tools/assets/test_reprise_personnage.py`, `test_reprise_lot3.py`, `coiffure/test_couture.py`.

**Ngando** porte le corps de Koffi avec sa propre texture : `reprise_tenue.py`
(`data/personnages/reprises_tenue.json`) ne change que `variantes/ngando.jpg` et lui donne son masque,
`variantes/ngando_peau.png` : yeux d'adulte, boucles sombres et mates, cou au ton du visage. **À trancher** : sa
figure 2D est un forgeron chauve à barbe grise en tablier ; ce corps-là n'existe pas en 3D.
