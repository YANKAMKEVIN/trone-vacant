class_name DataFile
extends RefCounted
## Lecture des fichiers de `data/` (JSON). Une donnée absente ou illisible est une erreur de
## build, pas de partie : elle est signalée fort ([method push_error]) et `tools/check_data.py`
## la bloque en CI avant même les tests. Les textes reviennent dans la langue du joueur ([I18n]).


## Dictionnaire racine de [param path], ou {} (avec une erreur) s'il est absent ou illisible.
static func load_dict(path: String, localize: bool = true) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Donnée introuvable : %s" % path)
		return {}
	var json := JSON.new()
	var parsed: Variant = json.data if json.parse(file.get_as_text()) == OK else null
	if not parsed is Dictionary:
		push_error("Donnée illisible : %s" % path)
		return {}
	return I18n.localize(path, parsed) if localize else parsed
