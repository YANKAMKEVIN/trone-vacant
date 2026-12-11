class_name VerbLabels
extends RefCounted
## Libellé affiché d'un verbe du bouton d'action (`data/ui/verbes.json`, traduit comme toute
## donnée) : le verbe lui-même reste l'identifiant des déclencheurs (PARLER, SE CACHER…).

const DATA_PATH: String = "res://data/ui/verbes.json"

static var _data: Dictionary = {}


static func text(verb: String) -> String:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA_PATH)
	return str(_data.get("verbes", {}).get(verb, verb))
