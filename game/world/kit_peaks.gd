class_name KitPeaks
extends RefCounted
## Pièces de la science du souffle (Monts Voilés, chapitres 1 et 2), modelées dans Blender (`tools/blender/monts.py`, `monts_cimes.py`,
## exportées par `jeu_monts.py`). Voir [RegionKits].

const DIR: String = "res://assets/decor/monts/%s.glb"
## Mêmes champs que [constant KitWind.SHAPES].
const SHAPES := {
	"maison_monts": {"largeur": 7.0, "boites": [[0, 0, 0, 6.0, 3.0, 4.8]]},
	"maison_etage": {"largeur": 8.0, "boites": [[0, 0, 0, 6.8, 5.0, 5.6]], "cylindres": [[-3.4, 3.55, 0.18, 2.7], [3.4, 3.55, 0.18, 2.7]]},
	"grande_maison": {"largeur": 17.0, "boites": [[0, -0.6, 0.2, 10.8, 5.0, 7.8], [-6.4, -0.6, -1.3, 4.8, 3.4, 4.8], [6.4, -0.6, -1.3, 4.8, 3.4, 4.8]]},
	"abri_monts": {"largeur": 5.6, "cylindres": [[-2.1, -1.6, 0.22, 2.4], [2.1, -1.6, 0.22, 2.4], [-2.1, 1.6, 0.22, 2.4], [2.1, 1.6, 0.22, 2.4]], "boites": [[0, 0, -1.2, 3.4, 0.5, 0.5]]},
	"porte_monts": {"largeur": 8.8, "boites": [[-2.7, -0.5, 0, 1.8, 4.0, 1.8], [2.7, -0.5, 0, 1.8, 4.0, 1.8]]},
	"muret_monts": {"largeur": 8.0, "boites": [[0, -0.5, 0, 8.0, 1.6, 0.8]]},
	"stele_monts": {"largeur": 1.2, "rayon": 0.5, "hauteur": 2.4},
	"grande_stele": {"largeur": 4.6, "rayon": 1.5, "hauteur": 5.0},
	"cercle_rois": {"largeur": 17.0},
	"anneau_souffle": {"largeur": 7.4, "boites": [[-3.1, 0, 0, 0.8, 7.0, 0.9], [3.1, 0, 0, 0.8, 7.0, 0.9]], "cylindres": [[0, 0, 1.4, 0.8]]},
	"arene_sable": {"largeur": 13.4},
	"dallage_monts": {"largeur": 26.0},
	"poteau_exercice": {"largeur": 1.2, "rayon": 0.35, "hauteur": 2.0},
	"forge_sommet": {"largeur": 7.0, "cylindres": [[0, 0, 2.7, 5.0], [0, 4.3, 0.55, 1.0]]},
	"tas_charbon": {"largeur": 2.2, "rayon": 0.7, "hauteur": 0.6},
	"mat_rubans": {"largeur": 1.0, "rayon": 0.35, "hauteur": 5.0},
	"torchere": {"largeur": 0.6, "rayon": 0.24, "hauteur": 1.5},
	"pin_tordu": {"largeur": 4.4, "rayon": 0.45, "hauteur": 3.0},
	"pin_tordu_b": {"largeur": 4.4, "rayon": 0.45, "hauteur": 3.0},
	"pin_droit": {"largeur": 4.2, "rayon": 0.4, "hauteur": 6.0},
	"rocher_monts": {"largeur": 3.2, "rayon": 1.3, "hauteur": 1.4},
	"nid_aigle": {"largeur": 4.0, "rayon": 1.7, "hauteur": 8.0},
	"mat_chasseurs": {"largeur": 1.6, "rayon": 0.25, "hauteur": 3.0},
	"jarres_monts": {"largeur": 2.6, "boites": [[0, 0, 0, 2.4, 1.0, 1.4]]},
}
const MOVES: bool = true
const LIGHT: PackedStringArray = ["maison_monts", "maison_etage", "grande_maison", "abri_monts", "porte_monts", "muret_monts", "stele_monts", "grande_stele",
	"cercle_rois", "anneau_souffle", "arene_sable", "dallage_monts", "poteau_exercice", "forge_sommet", "tas_charbon", "mat_rubans", "torchere", "pin_tordu", "pin_tordu_b",
	"pin_droit", "rocher_monts", "nid_aigle", "mat_chasseurs", "jarres_monts"]
const NO_SHADOW: PackedStringArray = ["torchere", "cercle_rois", "arene_sable", "dallage_monts"]
const LOOSE: PackedStringArray = []
const FAR_REACH := {"torchere": 22.0, "muret_monts": 28.0, "tas_charbon": 18.0, "poteau_exercice": 24.0, "jarres_monts": 20.0, "cercle_rois": 36.0,
	"arene_sable": 34.0, "dallage_monts": 40.0, "anneau_souffle": 70.0, "grande_maison": 60.0, "forge_sommet": 60.0, "grande_stele": 60.0, "mat_rubans": 40.0}
const LANDMARKS := {"grande_maison": 90.0, "forge_sommet": 90.0}
