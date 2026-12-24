class_name KitFord
extends RefCounted
## Pièces de la science de l'aube (Gué des Deux Rives et camp de l'Aube, chapitres 11 et 12), modelées dans Blender
## (`tools/blender/gue.py`, exportées par `jeu_gue.py`). Voir [RegionKits].

const DIR: String = "res://assets/decor/gue/%s.glb"
## Mêmes champs que [constant KitWind.SHAPES].
const SHAPES := {
	"demi_anneau": {"largeur": 18.0, "boites": [[8.0, -0.6, 0, 4.2, 5.0, 4.2]]},
	"arc_aube": {"largeur": 52.0},
	"relais_aube": {"largeur": 13.0, "boites": [[0, 0, 0, 11.6, 4.4, 6.4]]},
	"toile_aube": {"largeur": 4.4, "boites": [[0, 0, 1.9, 4.2, 1.2, 0.3]], "cylindres": [[-2.0, 0, 0.18, 2.6], [2.0, 0, 0.18, 2.6]]},
	"tente_conseil": {"largeur": 9.2, "boites": [[0, 0, 3.7, 8.8, 2.2, 0.3]], "cylindres": [[-4.2, 0, 0.22, 3.0], [0, 0, 0.22, 3.0], [4.2, 0, 0.22, 3.0]]},
	"table_aube": {"largeur": 2.6, "boites": [[0, 0, 0, 2.6, 1.1, 1.5]]},
	"arbre_fendu": {"largeur": 4.4, "rayon": 0.6, "hauteur": 3.0},
	"borne_gue": {"largeur": 0.7, "rayon": 0.32, "hauteur": 2.0},
	"charrette": {"largeur": 3.6, "boites": [[0, 0, 0, 2.8, 1.3, 1.7]]},
	"dalles_gue": {"largeur": 8.0},
}
const MOVES: bool = true
const LIGHT: PackedStringArray = ["demi_anneau", "arc_aube", "relais_aube", "toile_aube", "tente_conseil", "table_aube", "arbre_fendu", "borne_gue", "charrette", "dalles_gue"]
const NO_SHADOW: PackedStringArray = ["arc_aube", "borne_gue", "dalles_gue"]
const LOOSE: PackedStringArray = []
const FAR_REACH := {"demi_anneau": 160.0, "arc_aube": 160.0, "relais_aube": 70.0, "tente_conseil": 60.0, "toile_aube": 40.0, "table_aube": 24.0, "borne_gue": 26.0, "charrette": 26.0, "dalles_gue": 34.0}
const LANDMARKS := {"arc_aube": 120.0}
