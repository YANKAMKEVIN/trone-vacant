class_name KitForest
extends RefCounted
## Pièces de la science des racines (Forêt des Racines, chapitre 8), modelées dans Blender (`tools/blender/foret_jeu.py`,
## exportées par `jeu_foret.py`). [KitWind] les pose et les anime comme celles des Savanes : même matière, mêmes trois finesses.
## Les arbres sont semés ([RegionScatter]) et leurs collisions écrites par tools/region/foret.py.

const DIR: String = "res://assets/decor/foret/%s.glb"
## Mêmes champs que [constant KitWind.SHAPES].
const SHAPES := {
	"case_racine": {"largeur": 5.5, "rayon": 2.8, "hauteur": 2.8},
	"arche_racine": {"largeur": 5.0, "boites": [[-2.5, 0, 0, 1.1, 4, 1.3], [2.5, 0, 0, 1.1, 4, 1.3]]},
	"grenier_cabosse": {"largeur": 3.0, "cylindres": [[-1.65, 0, 0.45, 3.0]]},
	"lampe_calebasse": {"largeur": 0.3, "rayon": 0.14, "hauteur": 2.0},
	"passerelle": {"largeur": 33.0},
	"pont_racines": {"largeur": 24.0, "boites": [[0, -0.4, 0, 24, 0.4, 3.0], [0, 0, 1.75, 21, 1.1, 0.2], [0, 0, -1.75, 21, 1.1, 0.2]]},
	"abri_feuilles": {"largeur": 3.6, "boites": [[0, 0, 0, 3.4, 1.7, 2.4]]},
	"barrage": {"largeur": 16.0, "boites": [[0, -1, 0, 17, 6.4, 3.0]]},
	"perchoir_calao": {"largeur": 2.4, "rayon": 0.95, "hauteur": 9.0},
	"gardien_sacre": {"largeur": 0.9, "rayon": 0.5, "hauteur": 3.4},
	"souche_brulee": {"largeur": 2.0, "rayon": 0.95, "hauteur": 2.4},
	"racine_terre": {"largeur": 5.0, "boites": [[0, 0, 0, 3.6, 0.8, 0.6]]},
	"tronc_couche": {"largeur": 6.0, "boites": [[0, 0, 0, 5.9, 1.0, 1.1]]},
	"rocher_mousse": {"largeur": 2.4, "rayon": 1.0, "hauteur": 1.1},
}
## La forêt n'a pas de machines : ses feuilles bougent dans la matière.
const MOVES: bool = false
const LANDMARKS := {}
## Sans ombre de contact ni cailloux au pied ([FootingDetail]).
const LIGHT: PackedStringArray = ["lampe_calebasse", "passerelle", "pont_racines", "barrage", "arche_racine", "grenier_cabosse",
	"racine_terre", "tronc_couche", "rocher_mousse", "abri_feuilles", "gardien_sacre", "souche_brulee", "perchoir_calao"]
const NO_SHADOW: PackedStringArray = ["lampe_calebasse"]
## Pièces semées ou posées par une scène : pas de collision à elles.
const LOOSE: PackedStringArray = ["fromager", "fromager_b", "fromager_c", "arbre_conseil", "vieux_fromager", "champignons",
	"fougere", "taro", "jeune_arbre"]
const FAR_REACH := {"lampe_calebasse": 22.0, "passerelle": 55.0, "barrage": 60.0, "pont_racines": 55.0, "perchoir_calao": 60.0}

