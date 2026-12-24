class_name KitRiver
extends RefCounted
## Pièces de la science de l'eau (Grand Fleuve, chapitre 9), modelées dans Blender (`tools/blender/eau.py`, `eau_fleuve.py`, exportées
## par `jeu_eau.py`). Voir [RegionKits]. Quais et terrasses portent le héros jusqu'au bord ; le relief, dessous, est un peu plus étroit.

const DIR: String = "res://assets/decor/fleuve/%s.glb"
## Mêmes champs que [constant KitWind.SHAPES].
const SHAPES := {
	"case_fleuve": {"largeur": 6.4, "boites": [[0, 0, 0, 5.4, 3.6, 3.6]]},
	"case_fleuve_bleue": {"largeur": 6.4, "boites": [[0, 0, 0, 5.4, 3.6, 3.6]]},
	"case_fleuve_haute": {"largeur": 6.4, "boites": [[0, 0, 0, 5.4, 5.4, 3.6]]},
	"quai_rondins": {"largeur": 8.0, "boites": [[0, -0.5, 0, 8.0, 0.5, 5.0]]},
	"terrasse_eau": {"largeur": 20.0, "cylindres": [[0, 0, 10.0, -0.5]]},
	"coeur_eau": {"largeur": 5.0, "rayon": 2.45, "hauteur": 3.0},
	"lampe_perle": {"largeur": 0.3, "rayon": 0.14, "hauteur": 2.0},
	"pirogue": {"largeur": 6.2},
	"pirogue_royale": {"largeur": 13.0, "boites": [[0, -1, 0, 9.0, 3.0, 2.2]]},
	"sechoir_filets": {"largeur": 4.4, "boites": [[0, 0, 0, 4.0, 2.0, 0.6]]},
	"bassin_sel": {"largeur": 7.0},
	"tas_sel": {"largeur": 3.0, "rayon": 1.4, "hauteur": 1.4},
	"grenier_sel": {"largeur": 3.4, "rayon": 1.5, "hauteur": 3.4},
	"chaine_fleuve": {"largeur": 44.0},
	"tour_chaine": {"largeur": 8.6, "rayon": 4.3, "hauteur": 12.0},
	"pilier_chaine": {"largeur": 4.0, "rayon": 1.9, "hauteur": 6.0},
	"maison_peage": {"largeur": 8.6, "boites": [[0, 0, 0, 8.6, 5.4, 6.2]]},
	"vanne_fleuve": {"largeur": 8.0, "boites": [[0, -2, 0, 9.6, 6.0, 1.6]]},
	"paletuvier": {"largeur": 5.0, "rayon": 1.3, "hauteur": 2.6},
	"paletuvier_b": {"largeur": 5.6, "rayon": 1.5, "hauteur": 2.8},
	"galets_fleuve": {"largeur": 3.0, "rayon": 1.2, "hauteur": 0.8},
	"porte_fleuve": {"largeur": 7.6, "boites": [[-2.9, 0, 0, 1.9, 5, 1.7], [2.9, 0, 0, 1.9, 5, 1.7]]},
	"etal_poisson": {"largeur": 3.4, "boites": [[0, 0, 0, 3.0, 1.2, 1.6]]},
	"jarres_fleuve": {"largeur": 2.6, "boites": [[0, 0, 0, 2.4, 1.0, 1.4]]},
}
const MOVES: bool = true
const LIGHT: PackedStringArray = ["case_fleuve", "case_fleuve_bleue", "case_fleuve_haute", "quai_rondins", "terrasse_eau", "coeur_eau",
	"lampe_perle", "pirogue", "pirogue_royale", "sechoir_filets", "bassin_sel", "tas_sel", "grenier_sel", "chaine_fleuve", "tour_chaine",
	"pilier_chaine", "maison_peage", "vanne_fleuve", "paletuvier", "paletuvier_b", "galets_fleuve", "porte_fleuve", "etal_poisson", "jarres_fleuve"]
const NO_SHADOW: PackedStringArray = ["lampe_perle", "bassin_sel", "terrasse_eau", "quai_rondins"]
const LOOSE: PackedStringArray = ["papyrus", "nenuphars", "roseliere"]
const FAR_REACH := {"lampe_perle": 22.0, "quai_rondins": 34.0, "terrasse_eau": 40.0, "pirogue": 26.0, "sechoir_filets": 24.0, "bassin_sel": 30.0,
	"tas_sel": 26.0, "chaine_fleuve": 60.0, "tour_chaine": 75.0, "coeur_eau": 60.0, "jarres_fleuve": 20.0, "etal_poisson": 26.0, "porte_fleuve": 50.0}
const LANDMARKS := {"coeur_eau": 110.0, "tour_chaine": 130.0}
