# Régions continues

Une région est un seul lieu de 300 × 300 m parcouru à pied (décision du 22 décembre 2026). Première : les
Hautes Savanes (`savanes_region`, hors de l'histoire) : distances, chemins et combats réglés en volumes gris,
puis décor modelé dans Blender (22 décembre, au soir).

| Élément | Où |
|---|---|
| Générateur (relief, chemins, village, volumes, parcours du bot) | `tools/region/savanes.py [apercu.png]` |
| Relief calculé d'avance, une hauteur et une matière par mètre | `data/regions/<id>.json`, lu par [RegionMap] |
| Terrain en morceaux de 50 m, deux finesses, une collision | `game/world/region_builder.gd` |
| Lieu | `data/lieux/savanes_region.json` : champ `region`, volumes `blocs` (`absolu` : hauteur propre, pour un pont) |
| Pièces modelées | `tools/blender/{savanes,vent,lieux_vent,grand_grenier,brousse}.py`, exportées par `jeu_savanes.py [pièce…]`, posées par [KitWind] |
| Combats | `data/battle/placements/savanes_region.json` |

Essayer : `--depart=savanes_region` ; bot : `tools/bot.sh savanes_region --depart=savanes_region`
(BOT_TIMEOUT=560). Vues : `capture_vitrine.gd -- savanes_region <étiquette> soir`.

**Trois finesses par pièce** : `_haut` (S24, de près), sans suffixe (S21, de près), `_loin` (tous, au-delà de
48 m ; 95 m pour le Grand Grenier ; 35 % plus tôt sous le niveau haut) : un seul maillage immobile, sans ombre. Du col, la région entière coûte moins
qu'avec les volumes gris (haut : 1,36 M → 0,36 M de triangles). Un ennemi posté ne se dessine plus au-delà
de 120 m. Un bloc `cache` est une collision seule (l'enceinte ronde).

**Sol** : `tools/region/sol.py` peint `savanes_sol.png` (1200 px, 25 cm par point : usure, champ, sable, ombre au
pied des choses), lu par `region_ground.gdshader` et par l'herbe. Quatre matières calculées sans raccord par
`tools/assets/sols_savanes.py`. **Herbe et mil** : [RegionGrass], semés par cases de 10 m autour du héros (44 m au
haut, 28 m au moyen), couchés par le vent et par ses pas. **Semis** : [RegionScatter] (`semis` : éboulis, termitières,
buissons, bois mort).

**Lumière** : `MOMENTS` dans `tools/region/savanes.py` (matin, jour, soir, nuit) : soleil chaud, `contre_jour` froid
sans ombre, `brume_altitude` (brume dans le ravin), `saturation` et `contraste`. Le laiton reflète le ciel du moment
([method KitWind.set_sky]), halos peints au sol par [VillageGlow] (`taches`).

**Règles tirées du premier essai** : pente ≤ 0,8 sur tout chemin ; un rebord de 10 cm arrête le héros ; un
combat se tient sur un palier de 5 m de rayon ; le budget se compte depuis un point de vue
(`SceneStats.collect(lieu, œil)`), car le téléphone ne dessine que ce qui est proche.

**Alma plane, Kamé court** (décision de Kevin du 22 décembre). Dans une région, après 0,8 s de course, Kamé se
lance (5,6 m/s) ; avec le Vent appris aux falaises (`deblocage.vent`), la Course du vent (7,4 m/s, traits de
souffle, champ de la caméra ouvert). Ses compagnons forcent l'allure. Réglages : `data/player/motor.json`.

**Caméra** : départ à −14° dans une région, inclinaison jusqu'à +32° pour voir le ciel (le bras s'arrête à
−6°, la caméra seule lève les yeux). Réglages : `data/player/camera.json`.

**Vie** : [VillageLife] (`data/monde/habitants/<région>.json`) pose habitants, troupeaux, voiliers et sons placés.
Chaque habitant suit sa journée ([VillagerRoute] : matin, jour, soir, nuit), travaille ([WorkPose],
`data/monde/gestes_habitants.json`) et salue Kamé. Bêtes modelées : [LivingPiece], [TowerBird].

**Tenues** : un personnage nouveau = un `corps` existant + une `tenue` reteinte (`tools/assets/tenue.py`,
`data/personnages/tenues.json`) + des `accessoires` (`tools/blender/coiffes.py`), portés par [CharacterOutfit].

**Le chapitre 5 dans la région** (`--depart=chapitre5_region`) : `tools/region/recit_savanes.py` replace les
déclencheurs, acteurs et combats des six petits lieux, sans recopier une scène. [RegionStory]
(`data/regions/savanes_recit.json`) redirige les voyages du récit **seulement si la partie porte le drapeau
`region.savanes`** : une partie commencée garde les anciens lieux, le format de sauvegarde ne change pas. À la même
heure, on marche (clé `a_pied`) : l'écran noir ne reste que pour la nuit qui passe et les intérieurs. L'est (traces,
camp) et l'ouest (falaises) se jouent dans l'ordre voulu ; le Grand Grenier se prend par la porte, les caves ou la
lucarne au bout de la corde. Le guet suit l'histoire ([method EncounterField.follow_story]).

**Ouvertures filmées** : [SceneOpening] (`data/regions/savanes_mises_en_scene.json`) joue quelques plans sans un mot
avant la première réplique, avec des figurants ; un toucher passe, un robot n'en voit rien. Relire une scène :
`capture_recit.gd -- <étiquette> <x> <z> <scène | combat:groupe> moment=… ch5.etape=…`. Ceux qui parlent sont posés par
`CROWD` (`recit_savanes.py`), champ `corps` : le corps qui prête sa silhouette à celui qui parle.

**Ennemis variés** : `figures` dans `combattants.json` (un corps par exemplaire, [method BattleFigure.pick]).
**Tables rocheuses du lointain** : [FarMesa], massifs marqués `mesa`. **Ombres comptées** : [method KitWind.thrifty_shadows].

**Cristaux** : [RegionEnergy] baisse lumière et machines à 12 % dès l'arrivée du Tribut ; après la tour, une vague
part du grand arbre et rallume le pays en 11 s. **Musique** : [RegionScore], trois couches accordées sur les deux
musiques de la région (`tools/audio/synth_region.py` : village, danger, réveil) ; foulées selon la matière du sol,
vibrations légères en course (`tokens.json`).

Bots : `tools/region/bots_savanes.py` écrit `chapitre5_region` (l'est d'abord) et `chapitre5_region_vent` (l'ouest
d'abord), à lancer avec le départ du même nom (BOT_TIMEOUT=2400).

**Reste à faire** : chargement par morceaux des objets, lumière cuite d'une région. Toutes les tailles et places sont [D].

## Deuxième région : la Forêt des Racines (chapitre 8)

`foret_region`, écrite par `tools/region/foret.py [apercu.png]` (relief, décor, trouvailles, parcours du bot ; signale
tout volume solide posé sur un chemin). Essayer : `--depart=foret_region` ; bot : `BOT_TIMEOUT=560 tools/bot.sh foret_region
--depart=foret_region` (tour complet en 6 min 12). Les dix petits lieux gardent leurs directions : lisière au sud, couvert, camp et vieux
fromager à l'est, Ravin rouge et barrage à l'ouest, montée puis bois sacré et reddition au nord ; quatre boucles relient les bouts.
L'eau va du barrage au gué d'Ekok.

**Direction visuelle** (validée par Kevin le 23/12 : `docs/tech/captures/style_foret_blender.jpg`, `tools/blender/planche_foret.py`, pièces
`tools/blender/foret.py`) : les Savanes ont la science du vent, la forêt celle des racines, on ne bâtit pas, on fait pousser. Terre
rouge, vert mousse, lumière en taches dorées ; ambre pour les foyers, turquoise pour la sève et les Racines-chemins.

**Pièces** : 23, en trois finesses, `tools/blender/jeu_foret.py [pièce…]` (formes dans `foret.py`, `foret_jeu.py`, `contreforts.py`), déclarées
par [KitForest]. L'alpha du sommet dit la souplesse : le vent berce les feuilles (`wind_kit.gdshader`). Posées par
`tools/region/decor_foret.py` ; sous-bois en cases de 24 m, version légère à quelques pas (`SOUS_BOIS`). Sol propre : champ `matieres`.

**Eau** : [RegionWater] garde le lit presque à sec et le lac plein tant que `ch8.source=liberee` manque ; l'eau descend ensuite au gué.
**Sève** : [RegionEnergy] (`repos`) la tient basse pendant que la source est barrée ; la vague la rallume. Les foyers restent chauds.
**Racines-chemins** : une arche emmène le héros à une autre, dans le même lieu, sans écran noir (étape `sur_place` de `boot.gd`, [method
Place.put_hero]) ; le bot le voit au saut. **Lumière** : `LUMIERE` dans `foret.py` ; rais de soleil éteints la nuit et au-delà de 55 m (`moments`,
`portee` de [LightShafts]) ; météo de la région retirée par `meteo_masquee`.

**Le chapitre 8 dans la région** (`--depart=chapitre8_region`, drapeau `region.foret`) : `tools/region/recit_foret.py` replace déclencheurs, acteurs,
combats et habitants. Bots (`bots_foret.py`) : `chapitre8_region` et `chapitre8_region_paix` (l'autre choix), BOT_TIMEOUT=2400.

**Budget** (`test_region_foret.gd`, cinq points de vue) : au plus 599 000 triangles au moyen, 940 000 au haut. Au village, la marge du moyen
est nulle : toute pièce neuve à Ekok se paie ailleurs. Vues : `capture_vitrine.gd -- foret_region <étiquette> <moment> [vue…]`, état du récit par
`DRAPEAUX=ch8.source=liberee,region.foret.rallume`.

| Lot | Contenu | État |
|---|---|---|
| 1 à 4 | Relief, décor, lumière, vie, chapitre 8 joué en entier par deux bots | fait, à juger par Kevin |
| 5 | Ouvertures filmées des scènes, ennemis variés, mesure sur S24 | à faire |

## Faire une région nouvelle

Le chemin est tracé, compter une séance. **1. Pièces** : `tools/blender/<style>.py` (formes) et `jeu_<style>.py` (palette, liste), puis une classe `Kit…`
inscrite dans [RegionKits] ; contrôle à l'œil par `tools/capture/planche_pieces.gd`. **2. Relief et décor** : `tools/region/<region>.py` et `decor_<region>.py` sur
[atelier.py] (chemins, paliers, semis, lampes, obstacles, aperçu). **3. Habitants** : `tools/assets/nouvelle_tenue.py`. **4. Récit** : tables données à
[recit_commun.py], qui écrit déclencheurs, combats, habitants ; `data/regions/<region>_recit.json` inscrit dans [RegionStory]. **5. Bots** : `bots_<region>.py`.
**6. Tests** : ajouter la région à `test_region_rules.gd` (budget, pentes, pièces) et `test_region_guards.gd` (les gardes barrent vraiment le chemin),
et ses parcours à la CI.

## Troisième région : les Collines de fer (chapitre 7)

`collines_region` (`tools/region/collines.py`, `--depart=collines_region`, bot du même nom). **Science de la foudre** : le fer se laisse porter, la foudre court dans le
cuivre. Terre noire scarifiée, tôles en écailles, braise dans les forges, éclair turquoise captif des anciens rois. Sombe au centre, la piste des scories au
sud, la mine à l'est (une fosse en spirale de vingt mètres, une cage pour remonter), la crête aux six paratonnerres à l'ouest, le Grand Fourneau au nord et sa
coulée de fonte jusqu'aux forges. Quatre boucles : câbles, aiguiseurs, haldes, voie de cuivre.

Chapitre 7 : `--depart=chapitre7_region` et `chapitre7_region_fourneau` (l'autre choix), drapeau `region.collines`. Mine profonde, cœur du Fourneau et chambre de
foudre restent des intérieurs. L'éclair captif dort tant que le gibet est debout ; décroché, le gibet tombe et la lumière gagne le pays.
Budget : au plus 341 000 triangles au moyen, 403 000 au haut (la marge permet d'enrichir).

## Quatrième région : le Grand Fleuve (chapitre 9)

`fleuve_region` (`tools/region/fleuve.py`, `--depart=fleuve_region`, bot du même nom). **Science de l'eau** : l'eau monte seule, tient en perles, éclaire et porte. Toits en
coques de pirogues retournées, quais de rondins, cuivre verdi, indigo, sel blanc. L'eau est à la hauteur zéro ; presque partout on a pied, on patauge et l'on remonte où
l'on veut. Seul le chenal est profond, bordé de collisions cachées. Les quais et terrasses ont leur propre collision, le relief dessous est plus étroit (`QUAIS`,
[atelier.quays]). `niveau` d'un semis : hauteur imposée (nénuphars).

Itôndo au centre, la piste au sud, la mangrove à l'ouest (pirogue royale, racines d'Akwa), les îles et le gué au nord, les salines à l'est, la Pointe et sa chaîne au
nord-est, la digue des Vannes au sud-est, l'île aux Palétuviers au sud-ouest. Chapitre 9 : `--depart=chapitre9_region` et `chapitre9_region_racheter`, drapeau
`region.fleuve`. Les perles pâlissent tant que la chaîne barre le fleuve ; elle tombe avec la fin du péage et la lumière descend le courant. La salle du péage reste un
intérieur. Budget : au plus 586 000 triangles au moyen (la mangrove), 758 000 au haut.

**Gardes d'une région** : un groupe ne se poste qu'à plus de trente mètres du héros ; quand son étape commence plus près, son `si` s'élargit à l'étape d'avant
(cinquième champ de `FIGHTS`). `SLIDES` glisse un terrain pour que le milieu du groupe barre le chemin.

## Cinquième région : les Hautes Terres (chapitre 10)

`terres_region` (`tools/region/terres.py`, `--depart=terres_region`, bot du même nom). **Science de la pierre** : posée sans mortier, elle tient ; accordée, elle sonne et
flotte ; en haut des tours, elle renvoie la lumière d'une crête à l'autre. Murs en assises et en chevrons, coupoles d'ardoise, laine teinte, miroirs. Le massif suit ses
chemins (`between()`, moyenne des hauteurs pesée par la distance), taillé en terrasses autour de Mbéhla ; neige au-dessus de quarante mètres (canal bleu de la carte du
sol, matière `sable` remplacée : `matieres` accepte ses propres textures, `tools/assets/sols_terres.py`).

Mbéhla au milieu dans sa Grande Enceinte ; le sentier au sud, la vallée et les bergeries à l'est, les falaises des Aigles au nord-est, la Pierre du serment au nord, la
gorge et son pont de laine à l'ouest, les crêtes enneigées, le fort et la tour du Feu-signal au nord-ouest. Chapitre 10 : `--depart=chapitre10_region` et
`chapitre10_region_renvoi` (fort par la falaise), drapeau `region.terres`. Les feux des rois dorment jusqu'à Ngambi ; rallumés, la lumière part de la tour. La tour de
Mvondo reste un intérieur. Un même poste peut avoir deux rencontres, de jour et de nuit : [recit_commun.pose] garde les deux.

## Sixième région : les Lacs de brume (chapitre 6)

`lacs_region` (`tools/region/lacs.py`, `--depart=lacs_region`, bot du même nom). **Science de la brume** : on la cueille au filet, on la garde dans des puits vernissés,
elle porte la lumière. Cases-obus de terre crue à côtes, vernis céladon, roseaux liés, cornes d'où la brume monte en rubans. L'eau est à zéro, on a pied partout ;
Mbanda au centre, le chenal au sud, vingt-cinq casiers de rizière en terrasses à l'est (`paddies()` les pose à plat à côté des chemins), l'îlot des Pêcheurs au nord-est,
les puits éteints au nord, le camp de la Lance à l'ouest et la butte du Grand Puits, vingt-quatre mètres, visible de tout le pays.

Chapitre 6 : `--depart=chapitre6_region` (la Brume, quatre quêtes) et `chapitre6_region_jour` (l'assaut), drapeau `region.lacs`. Les puits soufflent à peine ; le choix de
la Brume les rallume tous, celui du Jour attend le serment. **Plusieurs passages discrets par lieu** : `data/recit/discretion/<lieu>.json` accepte `passages`
([StealthField.attach], [StealthField.of] rend celui qui est actif).

## Septième région : les Monts Voilés (chapitres 1 et 2)

`monts_region` (`tools/region/monts.py`, `--depart=monts_region`, bot du même nom). **Science du souffle** : des anneaux de pierre et de bronze écartaient les nuages,
les stèles respirent. D'après les images cibles CH1 et CH2 : terre ocre, chaume épais, bannières indigo, dalles, pins tordus. Le relief n'est pas une vallée mais un
archipel : au-delà d'une largeur donnée autour des chemins, le sol plonge à -3 m sous une mer de nuages (`brume_altitude` 7) ; la forêt et le défilé ont leur propre
largeur ; vingt-six pics se dressent dans le vide. École au centre, Sentier au sud, Cour d'armes à l'est, Forêt des brumes à l'ouest, Cercle des Rois au nord, Crêtes au
nord-est, Forge au nord-ouest, Passe basse au sud-est ; quatre boucles, deux ponts de cordes. Budget léger : au plus 283 000 triangles au moyen, 313 000 au haut.

Chapitres : `--depart=chapitre1_region`, `chapitre2_region`, drapeau `region.monts`. Le Refuge reste un intérieur. La veine du Cercle, balayée par Kamé, réveille la
lumière de tout le pays ; le Feu de la Forge la porte au plein.

**Creux sans retour** : `tools/region/pieges.py` cherche sur chaque relief les cases où l'on tombe sans pente pour remonter (0,6 m par mètre au plus) ; `atelier.write_map`
les écrit (`pieges`), [RegionRescue] y ramène le héros au dernier chemin après 1,4 s. Rien à déclarer pour une région neuve.

## Huitième région : la Source (chapitres 3 et 4)

`source_region` (`tools/region/source.py`, `--depart=source_region`, bot du même nom). **Science de l'eau qui soigne** : les gouttes montent au-dessus du Bassin, l'eau
éclaire les glyphes des piliers. D'après les images cibles CH3 et CH4 : cases ivoire à chaumes étagés, soubassement indigo, canaux, frangipaniers, ruches de paille ;
à Kossa, terre, pilotis et osier. Massif à l'ouest (Cour à 26 m, Bassin au nord, Terrasses à l'ouest, Gorge au sud-ouest, Chemin au sud-est), vallée inondée à l'est
(eau à 0), lac derrière la digue (eau à 1,5 m : une seconde nappe). Au plus 440 appels de dessin et 367 000 triangles au moyen : la plus chargée des régions en appels.

Chapitres : `--depart=chapitre3_region`, `chapitre4_region`, drapeau `region.source`. Le pont est emporté ; un éboulement ferme le sentier d'en bas tout le chapitre 3
et a cédé au chapitre 4 [D]. La brèche de la digue coule jusqu'à la réparation, puis des claies la ferment et la lumière revient dans toute la vallée [D].
Maison des soins et chambre d'Aya restent des intérieurs, les Portes aussi.

- `eau` ([RegionWater]) accepte une **liste** d'étapes, et `vient` : une pièce absente avant, posée après.
- **Personne en double** : un déclencheur `pnj` pose déjà un corps. `recit_commun.pose` le retire quand la même personne est posée à moins de 3,2 m au même moment.
- **Bot et bouton « parler »** : le héros doit faire face (60°) ; on arrête le bot en marchant vers la personne, jamais de côté.

## Neuvième région : le Gué des Deux Rives et le camp de l'Aube (chapitres 11 et 12)

`gue_region` (`tools/region/gue.py`, `--depart=gue_region`, bot du même nom). **Science de l'aube** : pierre ivoire, laiton, deux moitiés d'un anneau de seize mètres, une
par rive. Le fleuve coule du nord au sud, à 4 m de fond : hors du gué, [RegionRescue] ramène au chemin. Rive est (Kamé), rive ouest (Sika), camp sur sa butte au
nord-est, vieux bac au nord, tertre des passeurs au sud-ouest ; quatre boucles. Au plus 319 appels de dessin et 365 000 triangles au haut.

Chapitres : `--depart=chapitre11_region`, `chapitre12_region`, drapeau `region.gue`. Le changement de héros garde son fondu (arrivées marquées `true`) ; Kamé et Sika se
voient d'une rive à l'autre avant le duel. Les bannières ([BannerPoles]) sont celles de `camp_aube.json`, reportées sur la nouvelle allée par `decor_gue.banners`. Les
passages au camp des chapitres 13 et 14 y sont posés aussi, mais aucun bot ne les a joués dans la région.

**Torchères** (`torchere`, Monts et Gué) : pièce calculée par `tools/assets/torchere.py` ; le feu est la flamme peinte des torches, posée par
[TorchFlames] en un seul appel de dessin pour tout le lieu, avec un cercle éclairé au sol du soir au matin [D]. Il ne s'éteint pas avec la province.
Toutes les lampes, vasques et braseros des régions suivent la même règle : `data/decor/feux.json` donne les feux de chaque
pièce, `tools/assets/feux_peints.py` retire de ses trois fichiers la flamme jaune modelée (un losange à l'écran) et pose
braises, coupelle ou chaînes [D]. À relancer après une refabrication Blender. Les cristaux de braise tenus par des anneaux
de laiton (cases et portes du vent) restent : ce ne sont pas des feux. Gardes : `test_feux_peints.py`, `test_torch_flames.gd`.

## Dixième région : Ekondo, la capitale (chapitres 12 à 14)

`capitale_region` (`tools/region/capitale.py`, `--depart=capitale_region`, bot du même nom). **Science des rois** : un anneau de pierre royale de soixante mètres tourne
au-dessus du palais, monolithes et arches portent les mêmes veines. D'après `DA_CAPITALE` : latérite gravée, chaume, laiton, pourpre et or. Plaine du siège au sud,
rempart, grande porte, brèche au sud-ouest, ville basse (46 maisons tirées au sort le long des rues, porte vers la rue : `decor_capitale.houses`), marché, roues, escalier,
cour, palais ; toits à l'ouest, jardins au nord-est, porte du fleuve à l'est, faubourg des teinturiers hors les murs. Au plus 450 appels au moyen, 471 au haut.

Drapeau `region.capitale`. Dehors seulement : les intérieurs (appartements, geôles, couloirs, salle du trône) et tout le prologue gardent leurs lieux. Deux passages discrets
(toits, jardins). Les bots des chapitres 12, 13 et 14 jouent avec le camp de l'Aube en région aussi (`region.gue`).

- **Carte du voyage** : une région qui remplace une seule destination compte comme « ici » ([Journey]) ; la capitale en remplace deux, elles restent ouvertes.
