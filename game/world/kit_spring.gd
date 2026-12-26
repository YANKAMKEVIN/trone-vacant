class_name KitSpring
extends RefCounted
## Pièces de la science de l'eau qui soigne (la Source et Kossa, chapitres 3 et 4), modelées dans Blender (`tools/blender/source.py`,
## `source_kossa.py`, exportées par `jeu_source.py`). Voir [RegionKits].

const DIR: String = "res://assets/decor/source/%s.glb"
## Mêmes champs que [constant KitWind.SHAPES].
const SHAPES := {
	"case_source": {"largeur": 6.5, "cylindres": [[0, 0, 2.6, 3.0]]},
	"case_source_haute": {"largeur": 7.5, "cylindres": [[0, 0, 3.1, 3.8]]},
	"maison_soins": {"largeur": 13.0, "boites": [[0, -0.5, 0, 11.2, 3.8, 5.4]]},
	"bassin_sacre": {"largeur": 9.2, "cylindres": [[0, 0, 3.9, 1.3]]},
	"pilier_glyphes": {"largeur": 1.6, "rayon": 0.8, "hauteur": 4.6},
	"pierre_glyphes": {"largeur": 1.5, "rayon": 0.65, "hauteur": 1.9},
	"autel_pelerins": {"largeur": 2.0, "boites": [[0, 0, 0, 2.0, 1.2, 1.4]]},
	"ruche": {"largeur": 1.2, "rayon": 0.5, "hauteur": 1.4},
	"frangipanier": {"largeur": 3.6, "rayon": 0.3, "hauteur": 2.4, "ramure": [1.9, 1.7, 2.5, 1.0, 1.0, 0.7]},
	"canal": {"largeur": 8.0},
	"muret_moussu": {"largeur": 8.0, "boites": [[0, -0.7, 0, 8.0, 1.75, 0.6]]},
	"jardin": {"largeur": 6.0},
	"lampe_source": {"largeur": 0.6, "rayon": 0.24, "hauteur": 1.2},
	"pont_emporte": {"largeur": 4.0, "boites": [[0.1, -1, 0, 0.4, 3.0, 3.0]]},
	"grotte": {"largeur": 8.0, "boites": [[0, 0, -0.4, 5.6, 4.6, 1.4], [-3.0, 0, 0, 2.0, 3.4, 2.6], [3.0, 0, 0, 2.0, 3.4, 2.6]]},
	"case_kossa": {"largeur": 6.4, "cylindres": [[0, -2.0, 3.0, 5.4]]},
	"arbre_kossa": {"largeur": 9.0, "cylindres": [[0, 0, 1.7, 5.0]]},
	"claie_digue": {"largeur": 6.0, "boites": [[0, -0.6, 0, 6.0, 1.7, 0.3]]},
	"arbre_marais": {"largeur": 4.0, "rayon": 0.45, "hauteur": 3.0, "ramure": [2.6, 1.8, 3.6, 1.2, 1.1, 0.7]},
	"passerelle_kossa": {"largeur": 8.0, "boites": [[0, -0.14, 0, 8.0, 0.14, 2.3]]},
	"buisson_fleuri": {"largeur": 1.8},
	"eboulis": {"largeur": 12.0, "boites": [[0, -1, 0, 12.0, 6.0, 3.0]]},
	"jarres_source": {"largeur": 2.6, "boites": [[0, 0, 0, 2.4, 1.0, 1.4]]},
}
const MOVES: bool = true
const LIGHT: PackedStringArray = ["case_source", "case_source_haute", "maison_soins", "bassin_sacre", "pilier_glyphes", "pierre_glyphes", "autel_pelerins",
	"ruche", "frangipanier", "canal", "muret_moussu", "jardin", "lampe_source", "pont_emporte", "grotte", "case_kossa", "arbre_kossa", "claie_digue",
	"arbre_marais", "passerelle_kossa", "buisson_fleuri", "eboulis", "jarres_source"]
const NO_SHADOW: PackedStringArray = ["lampe_source", "canal", "jardin", "claie_digue", "buisson_fleuri"]
const LOOSE: PackedStringArray = []
const FAR_REACH := {"lampe_source": 22.0, "canal": 30.0, "muret_moussu": 34.0, "jardin": 26.0, "claie_digue": 20.0, "buisson_fleuri": 20.0, "ruche": 24.0,
	"jarres_source": 20.0, "pierre_glyphes": 30.0, "autel_pelerins": 30.0, "bassin_sacre": 60.0, "maison_soins": 70.0, "arbre_kossa": 80.0, "grotte": 60.0}
const LANDMARKS := {"bassin_sacre": 70.0}
