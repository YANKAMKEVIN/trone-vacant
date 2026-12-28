# Décor courant modelé (formes de bâtisses)

Premier lot du plan « relever le rendu » (technique 1) tiré de la chaîne Stefan 3D AI : un objet
paraît commercial quand sa **forme** accroche la lumière (arêtes arrondies, volumes bombés,
débords) et que sa **base est ancrée** dans le sol, pas quand sa texture est plus fine. Les
bâtisses de `data/lieux/*.json` (`batisses` : maison, abri, muret, rocher ; 74 maisons, 74 abris,
172 murets, 117 rochers) n'étaient que des boîtes et un cône.

## Ce qui change

[KitShapes] calcule les formes à la taille demandée (aucun modèle généré, 0 crédit) :

- **maison** : soubassement de pierre et murs aux arêtes arrondies (rayon 0,16 m [D]), faces
  bombées de 5 cm et grain de 3 cm ; toit de chaume **en croupe** qui déborde de 0,45 m et retombe
  de 12 cm aux avant-toits, dessous sombre ;
- **abri** : dalle arrondie et même toit ;
- **muret** : pierres appareillées (2 à 4 rangs de pierres de 0,55 à 1 m, chaperon plus large),
  une seule surface ;
- **rocher** : sphère à deux octaves de bruit et facettes (arêtes franches), base aplatie.

**Lumière cuite dans les sommets** : la couleur de sommet est une occlusion ambiante (le pied des
murs part à 50 % de clarté au ras du sol et revient à 100 % à 0,9 m ; le dessous du chaume et le
pied du rocher aussi). Elle est lue gratuitement ; les matériaux de [KitBuildings.materials_for]
ont `vertex_color_use_as_albedo`.

[KitModeled] pose ces formes sur les bâtisses de [KitBuildings] ; portes, tissus, poteaux et
collisions ne changent pas.

Bâtisses rondes et objets de village (case ronde, grenier, enclos, linge…) : [KitVillage],
`docs/tech/vitrine_kelenga.md`.

## Lumière cuite des lieux : boîtes cachées

Une carte de lumière cuite retrouve ses volumes par leur chemin dans l'arbre
(`Batisses/case_0/Node3D5/MeshInstance3D0`) : changer la structure d'une bâtisse sans recuire
casse le lieu (test `test_every_baked_user_is_found_in_the_built_room`). Sous un lieu qui a une
cuisson (`lumiere_cuite`, la sienne ou celle d'un éclairage), les boîtes d'origine restent donc **à
leur rang, cachées**, et les formes modelées s'ajoutent après. Les formes ne reçoivent pas la
carte cuite (lumière ambiante + ombres du soleil en temps réel + occlusion des sommets) ; la
carte garde l'ombre portée des anciennes boîtes, de même emprise. Sans cuisson, les boîtes sont
retirées. **À la prochaine cuisson d'un lieu** (`tools/cuire_lumiere.sh`), les formes modelées n'ont
pas d'UV2 : il faudra les déplier (`ArrayMesh.lightmap_unwrap`) ou garder les boîtes cachées comme
supports de cuisson. [D]

## Coût

Maison : 1 000 triangles environ (murs 8 mailles par face), toit 400 ; muret de 22 m : 3 000 à
5 000 triangles, un appel de dessin ; rocher 500. Aucun appel de dessin ajouté pour les maisons
(même matériaux). Estimation CI ([SceneStats]) dans le budget du moyen ; **à mesurer sur le S21**
(`tools/profile_device.sh`) : lieux les plus chargés en bâtisses (Kelenga, Ekok, faubourg des
teinturiers).

Planche avant / après (Kelenga, Kossa) : `docs/tech/captures/decor_modele_avant_apres.jpg`
(`tools/capture/capture_batisses.gd -- <lieu> <nom> x,y,z,cx,cy,cz`).

## Suite du plan (même source)

2. Zones métal / cuir / bois des personnages (carte de propriétés).
3. Cuisson haute → basse des pièces uniques.
4. Héros générés par pièces (payant, à valider par Kevin).
5. Couleur sans lumière sur les nouveaux modèles.
6. Habillage du sol. 7. Étalonnage par région.

## Intérieurs modelés dans Blender

`tools/blender/interieurs.py` (atelier commun `atelier.py`) fabrique la charpente et le mobilier
d'après les images cibles : ferme de bois à arbalétrier cintré, étagère de remèdes, grappe
d'herbes et de paniers pendus, fenêtres à claustra (nuit chaude ou lune), niche cintrée, table de
veille, natte tissée. Chaque pièce tient en 450 à 2 900 triangles et deux surfaces au plus : la
couleur procédurale et l'occlusion sont cuites dans une seule image (512 ou 1 024 px), les
flammes et le ciel des fenêtres restent lumineux à part.

```
blender -b -P tools/blender/interieurs.py -- assets/decor/interieurs
blender -b -P tools/blender/refuge.py -- assets/decor/interieurs
```

Les pièces se posent comme des `props`. Une charpente prend `"collider": "piliers"` (cylindres aux
`[x, z]` de `piliers`) : on passe entre les poteaux. Après une pose, recuire le lieu.
Planche (cible, avant, après) : `captures/interieurs_modeles.jpg`.

Le Refuge des Maîtres (`refuge.py`) : charpente rayonnante sous le plafond, trépied et marmite,
coussins de cuir sur nattes de corde, porte ouverte sur la nuit des Monts, grandes jarres,
boucliers. Une torche `"fumee": true` monte en bouffées douces ([SmokePuffs]).
Planche : `captures/refuge_modele.jpg`.

Kossa et la digue (`pilotis.py`, `assets/decor/marais/`) : cases rondes sur pilotis posées sur des
nappes d'eau, pontons, séchoirs à filets, bancs autour du fromager, cases lointaines sur l'eau ;
sur la digue, clayonnage le long de la piste, arbres à mousse, roseaux dorés semés et flaques.
Planche : `captures/marais_modele.jpg`.

La Source (`source.py`, `assets/decor/source/`) : la paroi moussue (à strates, pied sous le sol)
remplace les gros rochers qui semblaient flotter au bassin et à la cour des novices ; aux
terrasses, murs de pierre claire et parterres fleuris ; au bassin, piliers à
glyphes et margelle sculptée. Planche : `captures/source_modele.jpg`.

Les Monts (`montagne.py`, `assets/decor/montagne/`) : parois de la passe (la paroi de la Source en
plus grand), palissades, stèle à runes ; à la cour d'armes, aire ratissée et poteaux de frappe.

Terrasses (`terrasses.py`) : gradins à soubassement (le bas de la pièce descend de 2,1 m sous le
sol, donc `position.y` négatif pour l'ancrer sur une pente) et rizières sur un socle de terre.

La Gorge aux échos reprend ces pièces (parois, arbres à mousse en géants) et ajoute une bouche de
grotte près de la cascade et des guirlandes de lianes.

L'École des Monts (`ecole.py`) : grande salle sur sa terrasse, posée au-delà du bord nord du lieu
(hors praticable), rosace pavée et groupes de pics au loin.

## Palais d'Ekondo (`genre: palais`, `game/world/palace_work.gd`)

Plan `data/decor/<fichier>.json`, appelé par le champ `architecture` du lieu : `poutres` (solives et sablières),
`galeries` (deux étages, ou `auvent` : toit seul sur consoles) et `corniche`. Un appel de dessin par
matière et par ouvrage ; seuls les poteaux ont une collision. `lanternes` du lieu ou d'un éclairage (0 à 1) règle les lanternes et
les fenêtres. Chambre des enfants : `chambre_aube.json` ; ses lampes sont dans `chevet.glb`, aucune à poser. Déplacer une lampe ou une torche des appartements demande
de recuire `base` et `nuit` (`tools/cuire_lumiere.sh appartements_aube [nuit]`, environ 3 min chacune). Grande cour : `palais_cour.json` ; ses invités
sont dans `data/monde/habitants/grande_cour.json` (`hauteur` : socle d'un habitant, l'estrade du griot).
