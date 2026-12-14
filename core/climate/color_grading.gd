class_name ColorGrading
extends RefCounted
## Étalonnage des couleurs d'un lieu en plein air (`data/climat/etalonnage.json`) : saturation,
## contraste et luminosité de l'étape de tonalité, selon la région et le moment. Logique pure :
## [ClimateSky] pose le résultat sur son environnement.

const PATH: String = "res://data/climat/etalonnage.json"
const KEYS: Array[String] = ["saturation", "contraste", "luminosite"]

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Réglages de [param region] au [param moment] : ceux de la région multipliés par ceux du
## moment ; une région ou un moment inconnu ne change rien.
static func for_place(region: String, moment: String) -> Dictionary:
	var spec := data()
	var base: Dictionary = spec.get("regions", {}).get(region, spec.get("defaut", {}))
	var tweak: Dictionary = spec.get("moments", {}).get(moment, {})
	var result := {}
	for key in KEYS:
		result[key] = float(base.get(key, 1.0)) * float(tweak.get(key, 1.0))
	return result


## Vrai si l'étalonnage change quelque chose (sinon l'étape n'est pas activée).
static func is_neutral(grade: Dictionary) -> bool:
	for key in KEYS:
		if absf(float(grade.get(key, 1.0)) - 1.0) > 0.001:
			return false
	return true
