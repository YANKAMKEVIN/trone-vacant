# Charte de rendu des peaux

Le Trône vacant met en scène des héros noirs : une peau grise, plate, cireuse ou délavée par la
brume est le premier défaut qu'un joueur africain remarquera. Cette charte dit comment une peau
doit être rendue, et la CI la vérifie sur chaque héros dans les quatre ambiances du jeu.
Données : `data/personnages/peau.json` ; code : `game/characters/skin_look.gd`,
`character_skin.gdshader` ; mesures : `core/render/skin_metrics.gd`.

## Les règles

1. **Une peau n'est jamais pâlie ni assombrie par la charte.** La teinte est ramenée vers la
   palette d'Ekondo (moins orange, moins cireuse), à la clarté exacte du texel peint.
2. **Brillance douce** : reflet GGX large (rugosité 0,45, F0 de la peau) ; c'est lui qui fait
   vivre une peau foncée. Le reflet du ciel reste faible (sinon le jour la délave).
3. **Diffusion** : la lumière enveloppe le volume (enveloppe 0,3) et la transition vers l'ombre
   se teinte de rouge chaud, comme sous une vraie peau.
4. **Contour chaud** : les bords tournés vers une lumière s'allument d'or ; une lumière de
   contour (calque des personnages seulement, sans ombre) vient toujours de derrière eux, vers
   la caméra active, en exploration comme en combat.
5. **Rebond** : la peau reçoit une petite part (0,2) de lumière renvoyée ; une peau foncée n'est jamais
   un trou noir loin des torches.
6. **Brouillard plafonné** : un personnage garde 55 % du brouillard du lieu, 30 % au plus ;
   aucune brume ne grise un visage.
7. **Les jumeaux partagent leur teinte** (Kamé et Alma : « cannelle ») [D].

Toutes les valeurs sont des [D] du 11 décembre, réglées sur la planche.

## La palette d'Ekondo [D]

| Nom | sRGB | Pour |
|---|---|---|
| acajou | `a3613d` | Akissi, Awa, Mariam, Nalé, Tidiane, le marchand |
| cannelle | `8e5236` | Kamé, Alma, Essomba, Fatou, Seydou, Kouassi, Bakary, Modou, Yao, Koffi |
| cacao | `754128` | Ndoumbé, Sékou, le garde, le capitaine, le berger |
| ébène | `5a3020` | le porte-brandon |
| nuit | `432419` | libre |

La teinte cible de chaque personnage est la plus proche de sa texture (calculée par l'outil) ;
Kevin peut la changer dans `peau.json` (`cible`, `correction`).

## Le masque de peau

Les modèles Meshy n'ont qu'une texture pour tout le corps. `tools/assets/masque_peau.py
assets/personnages/<id>/<id>.glb --ecrire` retrouve la peau sans intervention :

- références : la couleur des **mains** (os de la main et des doigts) et celle du **visage** (os
  de la tête, face avant, sous le crâne), chacune prise au cœur de sa distribution ;
- croissance sur le maillage : depuis ces sommets, de triangle voisin en triangle voisin, tant
  que la couleur reste celle de la peau et que le triangle est porté par un **membre** (épaule,
  bras, main, jambe, pied) ou par **la tête et le cou** ; le torse, presque toujours vêtu, n'est
  jamais atteint, ce qui écarte les cuirs de la même couleur ;
- un texel bien plus sombre (`SOMBRE`, 35 % de la clarté de la peau) ou bien plus terne que la
  peau n'en est pas : cheveux noirs, sourcils ; une référence de visage prise par une coiffure
  (afro de Seydou, couettes de Mariam) cède la place à celle des mains ;
- **cheveux** (canal vert) : triangles de l'os de la tête au-dessus des yeux ou tournés vers
  l'arrière, peu saturés (les turbans et l'or restent dehors), qui se distinguent de la peau
  (plus sombres, plus clairs ou plus ternes) ; là, la peau cède la place aux cheveux ;
- fondu doux au texel ; sortie `<id>_peau.png` (512 px, rouge la peau, vert les cheveux,
  compressée pour le GPU) et entrée dans `peau.json` (teinte mesurée, teinte cible, correction 0,6).
  Tests : `tests/integration/test_hair_mask.gd` (peau et cheveux disjoints, aucun cheveu noir
  compté comme peau, cheveux crépus trouvés, crânes rasés sans cheveux).

Tout nouveau personnage humain passe par cet outil (test : chaque humain de `modeles.json` est
dans la charte). Limite connue : Ndoumbé n'a que 2 % de peau trouvée (robe, bijoux), et le
visage de Kamé l'est en partie ; le lot B3 (héros refaits de près) refera leurs masques.

### La peau du corps au ton du visage (27 décembre) [D]

`tools/assets/peau_corps.py <id>` (réglages : `data/personnages/peau_corps.json`) reprend un corps dont la
peau ne va pas avec le visage : fentes du masque bouchées le long des coutures UV, bracelets et tenue sortis
du masque, clarté d'ensemble ramenée au ton du visage (le grain reste). À lancer une fois sur un GLB neuf.
Essomba : bras jusqu'à 1,5 fois plus clairs que le visage, bracelets de laiton pris pour de la peau, front et
joues du visage HD peints éclairés de face (1,5 fois son propre ton), col et coutures mal masqués. Mort dans la salle
du trône, son visage paraissait ivoire : de (202, 91, 50) à l'écran, il passe à (158, 60, 31), comme ses bras. Le sol
très rouge (139, 31, 10) pâlit encore un peu toute peau par contraste. Garde : `tools/assets/test_peau_corps.py`.

**Ndèye** (`tools/assets/corps_ndeye.py`, réglages `data/personnages/corps_ndeye.json`) : son masque ne couvrait qu'un
tiers de la peau, le reste gardait la photo d'origine rose pâle. Peau, cheveux, bandeau, yeux et sourcils sont
repeints d'après la place 3D de chaque texel, dans ses deux fichiers ; ses paupières clignent (`mimiques.json`).
Garde : `tools/assets/test_corps_ndeye.py`. Le dos (`etoffe_ndeye.py`) :
tunique et pantalon relissés autour du corps, fourreau repeint en cuir, bras modelés. Reste : afro du buste 2D absente.

### La peau sous les tenues recolorées (27 décembre) [D]

`tenue.py` reteint tout ce que le masque ne donne pas pour de la peau. Le masque d'Ahou oubliait les bras, celui
de Modou des bandes au bord des morceaux d'atlas : bras bleus de Néné, tempes et épaule blanches de Tamo.
`tools/assets/peau_nue.py` cherche la peau par sa **place** sur le modèle (bras, cou, aisselles, jambes, pieds) et sa
**couleur** (`data/personnages/peau_nue.json`) : la tenue y garde l'image d'origine, et le masque est complété. Un
nouveau corps habillé par `tenue.py` reçoit son entrée. Contrôle : `tools/assets/test_peau_nue.py`.

Invités de la fête (28 décembre) : huit corps de plus (Tano, Awa, Yao, Coumba, Fatou, Mariam, le berger, Sékou).
`tenue.py --peau [id…]` rend la peau, les cheveux et les pieds à une tenue déjà écrite sans recalculer ses étoffes : à
préférer à `tenue.py <id>`, qui changerait les couleurs d'une tenue reprise à la main. Les tenues sur le corps de Tano ont leur
masque (`variantes/tano_peau.png`, bras, cou et jambes compris) ; Tano garde le sien. Relecture : `tools/capture/capture_invites.gd`.

Doyen Tchakounté : l'orange clair de ses épaules à Sombé était sa **chemise** retroussée (orange dans sa figure 2D),
pas sa peau. `tools/assets/chemise_tchakounte.py` la passe en brique sombre à trame visible et prolonge la peau
jusqu'au revers. Contrôle : `tools/assets/test_chemise_tchakounte.py`.

## La planche de contrôle

`tools/planche_peaux.sh` (job CI « Planche des peaux ») pose chaque héros de
`controle.heros` (Kamé, Alma, Essomba, Ndoumbé, Sékou, Tidiane) dans les quatre ambiances, dans
le vrai lieu sous sa vraie lumière : **fête** (grande cour, fête), **drame** (couloir des
servantes, nuit), **aube** (grande cour, aube), **jour** (École des Monts). Rendu réel en Vulkan
logiciel (lavapipe) sous Xvfb, sans carte graphique. Chaque vue est rendue deux fois : en
couleurs, puis le masque de peau seul ; les pixels de peau sont mesurés en Lab :

| Mesure | Seuil [D] | Refuse |
|---|---|---|
| clarté L* moyenne | 16 à 56 | peau noyée ou délavée |
| chroma C* moyen | ≥ 10 | peau grise |
| angle de teinte h | 18° à 78° | teinte verte, violette, grise |
| modelé (L* 90e − 10e centile) | ≥ 7 | peau plate, cireuse |

Sortie : `build/planche_peaux/planche.png`, `masques.png` (la peau mesurée en clair),
`mesures.json` ; artefact `planche-peaux` de la CI. `--sans-charte` rend l'« avant »
(`planche_avant.png`).

Résultat du 11 décembre : les 24 vues tiennent la charte. Avant la charte, en plein jour, les
visages sortaient gris (chroma 10 à 20, Sékou refusé) et plats (modelé 19 à 28) ; Kamé était
noyé en fête et en drame (L* 11 à 14).

## Les cheveux

Les coiffures des modèles actuels sont sculptées dans le corps (boucles de Kamé, tresses
d'Alma, locks de Tidiane, afro de Seydou, couettes de Mariam) : chacun garde sa coiffure. Le
matériau les traite à part de la peau et du tissu, sur le canal vert du masque :

- plus profonds et plus riches que la texture (`cheveux_clarte` 0,7, `cheveux_saturation` 1,15),
  mats (rugosité 0,7, brillance 0,2), jamais de reflet de peau ;
- **velours** : les boucles du bord accrochent la lumière d'un reflet chaud (`cheveux_reflet`),
  et le contour à contre-jour les cerne d'un halo, comme une chevelure crépue réelle ;
- **relief fin** de boucles (bruit, `cheveux_relief`, `cheveux_frequence`) qui casse l'aspect
  pâte à modeler du modèle sculpté.

Planche : `tools/capture/planche_cheveux.gd` (face, trois quarts, dos, studio neutre ;
`--sans-charte` pour l'avant).

**Plafond de clarté** (`clarte_max` 1,05) : une texture bien plus claire que sa teinte d'Ekondo
est ramenée sous le plafond ; sans lui, Alma sortait de la charte en plein jour une fois ses
cheveux retirés de la mesure (L 59 pour 56 au plus).

**Matériaux partagés** : les corps d'un même personnage partagent leurs matériaux
(`SkinLook._materials`) ; un matériau propre à chaque corps était libéré avant l'instance du
serveur de rendu à la fermeture d'un lieu peuplé (erreur « material is null », test dans
`test_skin_look.gd`).

## Coût sur téléphone

Un éclairage par lumière, comme le matériau standard (les cheveux ajoutent un terme de velours et
quatre lectures de bruit, sur leurs seuls pixels) (une fonction `light()` maison) ; une
texture de 512 px de plus par personnage ; une lumière directionnelle sans ombre limitée au
calque des personnages ; le brouillard recopié une fois par image. À mesurer sur le S21 au niveau
moyen avec le lot.

## À vérifier sur le S24

- Les visages restent bruns et vivants en plein soleil (le rendu logiciel montrait le matériau
  standard plus sombre au soleil : ombre portée sur lui-même ; à confirmer sur téléphone).
- La lumière de contour se lit sans briller comme un néon.

## Pour le lot B3 (héros refaits de près)

- Coiffure : **une pièce à part du modèle** (décision de Kevin du 11 décembre), même type de
  coiffure qu'aujourd'hui ; le matériau des cheveux l'habille (masque vert plein sur la pièce).
  Fait pour Kamé et Alma adultes par `tools/assets/coiffure_a_part.py` (nœud « Coiffure »,
  `SkinLook.hair_mask()`), à reprendre pour chaque héros refait. Puis coiffure HD en mèches
  modélisées (`docs/tech/coiffure.md`) : contour et velours ramenés (`meches_reflet`).
- Mains nues et visage dégagé sur la planche (le masque part de là).
- Après la conversion : `masque_peau.py --ecrire`, puis `tools/planche_peaux.sh`.
- Visage HD (fait pour les six héros, `docs/tech/visage.md`) : le nœud « Visage » a sa propre
  carte UV et son masque `masque_visage` ; [SkinLook] le lui pose.

## Métal et cuir (15 décembre) [D]

Le matériau lit aussi la texture hors peau et cheveux : un or saturé et clair (teinte 0,05 à 0,18)
devient du **métal** (reflet serré, teinté par la couleur, sans voile de diffusion), un brun sombre
et saturé du **cuir** (reflet gras, rugosité 0,5). Aucune texture en plus. Réglages : `matiere.metal_*`
et `matiere.cuir_*` de `peau.json`. Avant/après : `docs/tech/captures/matieres_avant_apres.jpg`
(`tools/capture/planche_matieres.gd`). Limite : un tissu doré non métallique serait lu comme du
métal ; à corriger par un masque dédié si on en croise.
