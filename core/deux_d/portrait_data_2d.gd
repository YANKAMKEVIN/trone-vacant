class_name PortraitData2D
extends RefCounted
## Portraits des dialogues en 2D (data/deux_d/portraits.json) : quel fichier, quelle case, quel côté.
## Logique pure : sans fichier peint déclaré pour un personnage, pas de portrait.

const PATH := "res://data/deux_d/portraits.json"
static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Fichier peint de [param who] ("" sans portrait).
static func file_of(who: String, settings: Dictionary = data()) -> String:
	var entry: Variant = (settings.get("personnages", {}) as Dictionary).get(who, {})
	return str((entry as Dictionary).get("fichier", "")) if entry is Dictionary else ""


## Expression peinte pour l'humeur [param mood] (neutre si inconnue).
static func expression_of(mood: String, settings: Dictionary = data()) -> String:
	return str((settings.get("humeurs", {}) as Dictionary).get(mood, "neutre"))


## Index de la case de l'expression [param expression] dans la grille (0 si inconnue).
static func cell_of(expression: String, settings: Dictionary = data()) -> int:
	return maxi(0, (settings.get("expressions", []) as Array).find(expression))


## Kamé parle à gauche, tous les autres à droite.
static func is_left(who: String, settings: Dictionary = data()) -> bool:
	return who in (settings.get("gauche", []) as Array)


## Problèmes de cohérence des données (vide si tout va bien).
static func problems(settings: Dictionary = data()) -> PackedStringArray:
	var out := PackedStringArray()
	var expressions: Array = settings.get("expressions", [])
	for mood: String in settings.get("humeurs", {}):
		if not expressions.has(settings["humeurs"][mood]):
			out.append("humeur %s : expression inconnue" % mood)
	for who: String in settings.get("personnages", {}):
		if not ResourceLoader.exists(file_of(who, settings)):
			out.append("%s : portrait introuvable" % who)
	return out
