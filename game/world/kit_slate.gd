class_name KitSlate
extends RefCounted
## Pièces de la science de la pierre (Hautes Terres, chapitre 10), modelées dans Blender (`tools/blender/ardoise.py`, `ardoise_monts.py`,
## exportées par `jeu_ardoise.py`). Voir [RegionKits].

const DIR: String = "res://assets/decor/hautes_terres/%s.glb"
## Mêmes champs que [constant KitWind.SHAPES].
const SHAPES := {
	"case_pierre": {"largeur": 5.4, "rayon": 2.75, "hauteur": 2.6},
	"maison_clan": {"largeur": 8.0, "rayon": 3.9, "hauteur": 5.0},
	"tour_conique": {"largeur": 5.6, "rayon": 2.8, "hauteur": 9.0},
	"grande_enceinte": {"largeur": 10.0, "boites": [[0, -1, -0.2, 10.0, 5.6, 2.2]]},
	"porte_enceinte": {"largeur": 9.0, "cylindres": [[-3.1, 0, 1.45, 4.6], [3.1, 0, 1.45, 4.6]]},
	"muret_enclos": {"largeur": 8.0, "boites": [[0, -0.5, 0, 8.0, 1.9, 0.7]]},
	"bergerie": {"largeur": 8.4, "boites": [[0, 0, 0, 8.6, 2.4, 4.3]]},
	"metier_laine": {"largeur": 4.6, "boites": [[0, 0, 0, 4.2, 2.2, 0.7]]},
	"mat_laine": {"largeur": 1.0, "rayon": 0.3, "hauteur": 5.0},
	"pierre_serment": {"largeur": 10.4, "cylindres": [[0, 0, 2.1, 6.0]]},
	"feu_signal": {"largeur": 5.0, "rayon": 2.5, "hauteur": 8.5},
	"porte_fort": {"largeur": 10.2, "boites": [[-3.5, -1, 0, 3.4, 8.0, 3.4], [3.5, -1, 0, 3.4, 8.0, 3.4]]},
	"pont_cordes": {"largeur": 24.0, "boites": [[0, -0.4, 0, 24, 0.4, 2.4], [0, 0, 1.4, 23, 1.2, 0.2], [0, 0, -1.4, 23, 1.2, 0.2]]},
	"lampe_pierre": {"largeur": 0.6, "rayon": 0.26, "hauteur": 1.8},
	"cairn": {"largeur": 1.4, "rayon": 0.6, "hauteur": 1.6},
	"pierre_levee": {"largeur": 1.0, "rayon": 0.45, "hauteur": 2.4},
	"chaos_ardoise": {"largeur": 3.4, "rayon": 1.4, "hauteur": 1.4},
	"senecon": {"largeur": 2.4, "rayon": 0.4, "hauteur": 3.0},
	"jarres_terres": {"largeur": 2.6, "boites": [[0, 0, 0, 2.4, 1.0, 1.4]]},
}
const MOVES: bool = true
const LIGHT: PackedStringArray = ["maison_clan", "tour_conique", "grande_enceinte", "porte_enceinte", "muret_enclos", "bergerie", "metier_laine", "mat_laine",
	"pierre_serment", "feu_signal", "porte_fort", "pont_cordes", "lampe_pierre", "cairn", "pierre_levee", "chaos_ardoise", "senecon", "jarres_terres"]
const NO_SHADOW: PackedStringArray = ["lampe_pierre", "pont_cordes"]
const LOOSE: PackedStringArray = ["lobelie", "bruyere", "plaque_neige", "mouton"]
const FAR_REACH := {"lampe_pierre": 22.0, "grande_enceinte": 40.0, "muret_enclos": 28.0, "metier_laine": 24.0, "feu_signal": 60.0, "tour_conique": 60.0,
	"pierre_serment": 60.0, "porte_fort": 55.0, "pont_cordes": 50.0, "cairn": 24.0, "mat_laine": 40.0, "jarres_terres": 20.0}
const LANDMARKS := {"feu_signal": 120.0, "tour_conique": 90.0}
