class_name KitIron
extends RefCounted
## Pièces de la science de la foudre (Collines de fer, chapitre 7), modelées dans Blender (`tools/blender/fer.py`, `fer_collines.py`,
## exportées par `jeu_fer.py`). Voir [RegionKits].

const DIR: String = "res://assets/decor/collines/%s.glb"
## Mêmes champs que [constant KitWind.SHAPES].
const SHAPES := {
	"case_fer": {"largeur": 5.4, "rayon": 2.8, "hauteur": 2.9},
	"case_fer_haute": {"largeur": 6.2, "rayon": 3.2, "hauteur": 3.6},
	"forge_fer": {"largeur": 5.2, "cylindres": [[-0.9, -0.7, 1.0, 2.0], [1.0, 0.7, 0.45, 1.2], [1.77, 1.77, 0.2, 2.8], [-1.77, 1.77, 0.2, 2.8], [1.77, -1.77, 0.2, 2.8], [-1.77, -1.77, 0.2, 2.8]], "boites": [[1.1, 0, -1.5, 1.9, 1.0, 0.7]]},
	"bas_fourneau": {"largeur": 3.6, "rayon": 1.9, "hauteur": 5.0},
	"paratonnerre": {"largeur": 3.8, "rayon": 1.75, "hauteur": 10.0},
	"cable_foudre": {"largeur": 30.0},
	"chevalement": {"largeur": 4.0, "rayon": 1.9, "hauteur": 6.0},
	"wagonnet": {"largeur": 2.6, "boites": [[0, 0, 0, 2.0, 1.4, 1.4]]},
	"rails_fer": {"largeur": 12.0},
	"bouche_mine": {"largeur": 5.0, "boites": [[0, 0, -0.6, 7.4, 4.2, 1.6]]},
	"gibet": {"largeur": 4.2, "cylindres": [[-1.7, 0, 0.35, 4.4], [1.7, 0, 0.35, 4.4]]},
	"lampe_braise": {"largeur": 0.3, "rayon": 0.14, "hauteur": 2.0},
	"rigole_fonte": {"largeur": 8.0, "boites": [[0, 0, 0, 8.0, 1.1, 2.0]]},
	"pont_tole": {"largeur": 16.0, "boites": [[0, -0.4, 0, 16, 0.4, 3.2], [0, 0, 1.75, 15, 1.1, 0.25], [0, 0, -1.75, 15, 1.1, 0.25]]},
	"grand_fourneau": {"largeur": 24.0, "boites": [[0, 0, -11.0, 19.0, 9.0, 18.0], [-2.7, 0, -0.9, 2.0, 5.0, 2.2], [2.7, 0, -0.9, 2.0, 5.0, 2.2], [0, 0, -1.6, 3.6, 5.0, 1.0]]},
	"muraille_fer": {"largeur": 12.0, "boites": [[0, -1, 0, 12.0, 5.0, 2.0]]},
	"roche_aimantee": {"largeur": 4.0, "rayon": 1.9, "hauteur": 2.0},
	"tas_scories": {"largeur": 3.0, "rayon": 1.4, "hauteur": 1.0},
	"rocher_fer": {"largeur": 3.4, "rayon": 1.6, "hauteur": 1.8},
	"arbre_foudroye": {"largeur": 1.0, "rayon": 0.4, "hauteur": 3.0},
	"ratelier": {"largeur": 2.8, "boites": [[0, 0, 0, 2.9, 2.0, 0.6]]},
	"lingots": {"largeur": 3.4, "boites": [[0.4, 0, 0, 3.0, 0.8, 1.2]]},
	"porte_fer": {"largeur": 7.6, "boites": [[-2.9, 0, 0, 1.9, 5, 1.7], [2.9, 0, 0, 1.9, 5, 1.7]]},
	"charrette_fer": {"largeur": 3.0, "boites": [[0, 0, 0, 2.6, 1.3, 1.6]]},
	"jarres_fer": {"largeur": 2.6, "boites": [[0, 0, 0, 2.4, 1.0, 1.4]]},
}
const MOVES: bool = true
## Sans ombre de contact ni cailloux au pied ([FootingDetail]).
const LIGHT: PackedStringArray = ["paratonnerre", "cable_foudre", "chevalement", "wagonnet", "rails_fer", "bouche_mine", "gibet",
	"lampe_braise", "rigole_fonte", "pont_tole", "muraille_fer", "roche_aimantee", "tas_scories", "rocher_fer", "arbre_foudroye",
	"ratelier", "lingots", "porte_fer", "charrette_fer", "jarres_fer", "grand_fourneau"]
const NO_SHADOW: PackedStringArray = ["lampe_braise", "cable_foudre", "rails_fer", "rigole_fonte"]
## Pièces semées ([RegionScatter]) : pas de collision à elles.
const LOOSE: PackedStringArray = ["euphorbe", "aloes"]
const FAR_REACH := {"lampe_braise": 22.0, "cable_foudre": 60.0, "grand_fourneau": 110.0, "paratonnerre": 60.0, "pont_tole": 50.0,
	"porte_fer": 55.0, "wagonnet": 26.0, "rails_fer": 24.0, "rigole_fonte": 34.0, "ratelier": 24.0, "lingots": 24.0, "jarres_fer": 22.0}
const LANDMARKS := {"grand_fourneau": 160.0, "paratonnerre": 110.0}
