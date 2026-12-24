class_name KitCapital
extends RefCounted
## Pièces d'Ekondo, la capitale (chapitres 12 à 14), modelées dans Blender (`tools/blender/ekondo.py`, `ekondo_ville.py`, exportées
## par `jeu_ekondo.py`). Voir [RegionKits].

const DIR: String = "res://assets/decor/capitale/%s.glb"
## Mêmes champs que [constant KitWind.SHAPES].
const SHAPES := {
	"rempart": {"largeur": 16.0, "boites": [[0, -2, 0, 16.0, 10.0, 3.0]]},
	"tour_rempart": {"largeur": 6.0, "cylindres": [[0, -2, 2.9, 11.0]]},
	"porte_ekondo": {"largeur": 17.0, "boites": [[-5.6, -2, 0, 5.8, 12.0, 6.2], [5.6, -2, 0, 5.8, 12.0, 6.2]]},
	"maison_ekondo": {"largeur": 6.8, "cylindres": [[0, -1, 3.0, 4.2]]},
	"maison_ekondo_claire": {"largeur": 6.2, "cylindres": [[0, -1, 2.7, 4.0]]},
	"maison_ekondo_haute": {"largeur": 7.6, "cylindres": [[0, -1, 3.2, 6.0]]},
	"maison_arcades": {"largeur": 9.2, "boites": [[0, -1, -0.4, 8.7, 4.8, 5.2]]},
	"palais_ekondo": {"largeur": 46.8, "boites": [[0, -2, 0, 46.0, 14.0, 16.0]]},
	"anneau_ekondo": {"largeur": 63.4},
	"grande_roue": {"largeur": 9.4, "boites": [[0, -2, -1.9, 3.0, 7.0, 1.2], [0, -2, 1.9, 3.0, 7.0, 1.2]]},
	"monolithe": {"largeur": 4.2, "rayon": 1.9, "hauteur": 8.0},
	"arche_rois": {"largeur": 9.0, "boites": [[-3.4, -1, 0, 2.2, 6.0, 2.4], [3.4, -1, 0, 2.2, 6.0, 2.4]]},
	"etal_ekondo": {"largeur": 4.4, "boites": [[0, 0, 0.4, 3.4, 1.2, 1.4]]},
	"jardin_suspendu": {"largeur": 6.3, "boites": [[0, -0.5, 0, 6.2, 1.7, 1.9]]},
	"lanterne_ekondo": {"largeur": 0.6, "rayon": 0.2, "hauteur": 2.8},
	"banniere_palais": {"largeur": 1.4, "rayon": 0.4, "hauteur": 6.0},
	"volee_royale": {"largeur": 12.0, "boites": [[-6.4, -1, 0, 0.9, 2.8, 6.0], [6.4, -1, 0, 0.9, 2.8, 6.0]]},
	"cuves_teinture": {"largeur": 5.6, "boites": [[0, 0, 0, 5.0, 0.9, 4.8]]},
	"etendoir": {"largeur": 9.6, "cylindres": [[-4.5, 0, 0.16, 4.0], [-1.5, 0, 0.16, 4.0], [1.5, 0, 0.16, 4.0], [4.5, 0, 0.16, 4.0]]},
	"parapet_ekondo": {"largeur": 8.0, "boites": [[0, -0.6, 0, 8.0, 1.8, 0.6]]},
	"palmier_royal": {"largeur": 7.0, "rayon": 0.35, "hauteur": 6.0},
	"vasque_feu": {"largeur": 2.3, "rayon": 0.9, "hauteur": 1.6},
	"grand_tambour": {"largeur": 2.4, "rayon": 1.1, "hauteur": 2.2},
}
const MOVES: bool = true
const LIGHT: PackedStringArray = ["rempart", "tour_rempart", "porte_ekondo", "maison_ekondo", "maison_ekondo_claire", "maison_ekondo_haute", "maison_arcades",
	"palais_ekondo", "anneau_ekondo", "grande_roue", "monolithe", "arche_rois", "etal_ekondo", "jardin_suspendu", "lanterne_ekondo", "banniere_palais",
	"volee_royale", "cuves_teinture", "etendoir", "parapet_ekondo", "palmier_royal", "vasque_feu", "grand_tambour"]
const NO_SHADOW: PackedStringArray = ["lanterne_ekondo", "anneau_ekondo", "jardin_suspendu", "volee_royale", "parapet_ekondo"]
const LOOSE: PackedStringArray = []
const FAR_REACH := {"lanterne_ekondo": 24.0, "etal_ekondo": 34.0, "jardin_suspendu": 34.0, "parapet_ekondo": 40.0, "vasque_feu": 30.0, "grand_tambour": 26.0,
	"cuves_teinture": 34.0, "etendoir": 44.0, "banniere_palais": 50.0, "volee_royale": 90.0, "palais_ekondo": 260.0, "anneau_ekondo": 400.0, "rempart": 170.0,
	"tour_rempart": 150.0, "porte_ekondo": 150.0, "monolithe": 150.0, "grande_roue": 100.0, "maison_ekondo": 90.0, "maison_ekondo_claire": 90.0,
	"maison_ekondo_haute": 90.0, "maison_arcades": 90.0}
const LANDMARKS := {"anneau_ekondo": 400.0, "grande_roue": 90.0}
