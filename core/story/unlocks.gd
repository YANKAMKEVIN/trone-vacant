class_name Unlocks
extends RefCounted
## Les systèmes de combat que l'histoire n'a pas encore ouverts (`data/recit/deblocages.json`).
## Logique pure : les drapeaux de la partie → la liste posée dans [member Battle.locked].

const PATH: String = "res://data/recit/deblocages.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Systèmes fermés pour les drapeaux [param flags] (avant « depuis », seulement les techniques
## des secrets du roi).
static func locked(flags: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var systems: Dictionary = data().get("systemes", {})
	if not StoryScene.holds(str(data().get("depuis", "")), flags):
		# Avant « depuis », seules les techniques des secrets du roi restent fermées.
		for key: String in systems:
			if key.begins_with("technique."):
				out.append(key)
		return out
	for key: String in systems:
		if not StoryScene.holds(str((systems[key] as Dictionary).get("drapeau", "")), flags):
			out.append(key)
	return out


## Drapeau qui ouvre le système [param key] ("" s'il n'est pas fermé par l'histoire).
static func flag_of(key: String) -> String:
	return str(((data().get("systemes", {}) as Dictionary).get(key, {}) as Dictionary).get("drapeau", ""))
