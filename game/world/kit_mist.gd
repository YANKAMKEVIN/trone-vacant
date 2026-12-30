class_name KitMist
extends RefCounted
## Pièces de la science de la brume (Lacs de brume, chapitre 6), modelées dans Blender (`tools/blender/brume.py`, `brume_lacs.py`,
## exportées par `jeu_brume.py`). Voir [RegionKits].

const DIR: String = "res://assets/decor/lacs/%s.glb"
## Mêmes champs que [constant KitWind.SHAPES].
const SHAPES := {
	"case_obus": {"largeur": 5.6, "rayon": 2.65, "hauteur": 4.0},
	"case_conseil": {"largeur": 10.0, "cylindres": [[0, -0.8, 2.8, 5.0], [-2.9, 0.5, 2.0, 3.4], [2.9, 0.5, 2.0, 3.4]]},
	"grenier_riz": {"largeur": 3.2, "rayon": 1.6, "hauteur": 3.6},
	"puits_brume": {"largeur": 6.0, "rayon": 2.3, "hauteur": 1.4},
	"puits_eteint": {"largeur": 6.0, "rayon": 2.3, "hauteur": 1.4},
	"grand_puits": {"largeur": 15.0, "cylindres": [[0, 0, 6.6, 2.4]]},
	"filet_brume": {"largeur": 5.2, "boites": [[0, 0, 0, 5.2, 3.0, 0.5]]},
	"lampe_lacs": {"largeur": 0.6, "rayon": 0.2, "hauteur": 2.2},
	"ponton_roseaux": {"largeur": 8.0, "boites": [[0, -0.4, 0, 8.0, 0.4, 2.7]]},
	"porte_lacs": {"largeur": 7.6, "cylindres": [[-3.0, 0, 0.95, 4.0], [3.0, 0, 0.95, 4.0]]},
	"pirogue_roseaux": {"largeur": 5.0, "boites": [[0, 0, 0, 4.6, 0.6, 1.3]]},
	"pirogue_chenal": {"largeur": 5.0, "boites": [[0, 0, 0, 4.6, 0.6, 1.3]]},
	"abri_nattes": {"largeur": 7.2, "cylindres": [[-3.0, -1.7, 0.15, 2.4], [0, -1.7, 0.15, 2.4], [3.0, -1.7, 0.15, 2.4]], "boites": [[0, 0, -0.3, 6.0, 0.5, 2.2]]},
	"palissade_lance": {"largeur": 6.0, "boites": [[0, 0, 0, 6.0, 2.8, 0.5]]},
	"cage_otages": {"largeur": 5.4, "boites": [[-2.5, 0, 0, 0.3, 2.3, 3.4], [2.5, 0, 0, 0.3, 2.3, 3.4], [0, 0, -2.5, 3.4, 2.3, 0.3]]},
	"torche_lance": {"largeur": 1.0, "rayon": 0.35, "hauteur": 1.8},
	"saule": {"largeur": 5.0, "rayon": 0.5, "hauteur": 4.0},
	"riziere": {"largeur": 8.4},
	"galet_lacs": {"largeur": 3.0, "rayon": 1.35, "hauteur": 1.2},
	"jarres_lacs": {"largeur": 2.6, "boites": [[0, 0, 0, 2.4, 1.0, 1.4]]},
}
const MOVES: bool = true
const LIGHT: PackedStringArray = ["case_obus", "case_conseil", "grenier_riz", "puits_brume", "puits_eteint", "grand_puits", "filet_brume", "lampe_lacs",
	"ponton_roseaux", "porte_lacs", "pirogue_roseaux", "pirogue_chenal", "abri_nattes", "palissade_lance", "cage_otages", "torche_lance", "saule", "riziere", "galet_lacs", "jarres_lacs"]
const NO_SHADOW: PackedStringArray = ["lampe_lacs", "ponton_roseaux", "torche_lance", "cage_otages", "riziere"]
const LOOSE: PackedStringArray = ["riz", "heron"]
const FAR_REACH := {"lampe_lacs": 24.0, "ponton_roseaux": 30.0, "grenier_riz": 30.0, "filet_brume": 34.0, "puits_brume": 38.0, "puits_eteint": 34.0,
	"grand_puits": 90.0, "torche_lance": 22.0, "riziere": 30.0, "jarres_lacs": 20.0, "cage_otages": 28.0, "pirogue_roseaux": 28.0, "pirogue_chenal": 28.0, "palissade_lance": 34.0}
const LANDMARKS := {"grand_puits": 200.0}
