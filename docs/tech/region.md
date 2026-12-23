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
