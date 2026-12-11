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
- fondu doux au texel ; sortie `<id>_peau.png` (512 px, compressée pour le GPU) et entrée dans
  `peau.json` (teinte mesurée, teinte cible, correction 0,6).

Tout nouveau personnage humain passe par cet outil (test : chaque humain de `modeles.json` est
dans la charte). Limite connue : Ndoumbé n'a que 2 % de peau trouvée (robe, bijoux), et le
visage de Kamé l'est en partie ; le lot B3 (héros refaits de près) refera leurs masques.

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

## Coût sur téléphone

Un éclairage par lumière, comme le matériau standard (une fonction `light()` maison) ; une
texture de 512 px de plus par personnage ; une lumière directionnelle sans ombre limitée au
calque des personnages ; le brouillard recopié une fois par image. À mesurer sur l'A53 au niveau
moyen avec le lot.

## À vérifier sur le S24

- Les visages restent bruns et vivants en plein soleil (le rendu logiciel montrait le matériau
  standard plus sombre au soleil : ombre portée sur lui-même ; à confirmer sur téléphone).
- La lumière de contour se lit sans briller comme un néon.

## Pour le lot B3 (héros refaits de près)

- Planche de modèle **cheveux ras ou crâne nu** : la coiffure est ajoutée par le moteur
  (bibliothèque de coiffures, lot suivant de ce fil).
- Mains nues et visage dégagé sur la planche (le masque part de là).
- Après la conversion : `masque_peau.py --ecrire`, puis `tools/planche_peaux.sh`.
