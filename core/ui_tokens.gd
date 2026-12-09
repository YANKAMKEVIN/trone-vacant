class_name UiTokens
extends RefCounted
## Jetons de l'interface (`data/ui/tokens.json`, bible UI/UX v0). Les écrans lisent leurs
## couleurs, tailles et durées ici, jamais en dur. Le thème Godot complet (polices, panneaux à
## coins coupés) se construira dessus en phase 2 (skill ui-theme-trone).

const PATH: String = "res://data/ui/tokens.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Couleur du jeton [param name] (magenta et une erreur s'il est inconnu, pour se voir).
static func color(name: String) -> Color:
	var colors: Dictionary = data().get("colors", {})
	if not colors.has(name):
		push_error("Jeton de couleur inconnu : %s" % name)
		return Color.MAGENTA
	return Color(colors[name])


static func size(name: String) -> float:
	return float((data().get("sizes", {}) as Dictionary).get(name, 0.0))


static func duration(name: String) -> float:
	return float((data().get("motion", {}) as Dictionary).get(name, 0.0))


## Couleur de l'élément ou de la voie [param id] (pastilles d'effet), IVOIRE_DOUX s'il n'en a pas.
static func element_color(id: String) -> Color:
	var colors: Dictionary = data().get("elements", {})
	return Color(colors[id]) if colors.has(id) and not id.begins_with("_") else color("IVOIRE_DOUX")


static func font_size(name: String) -> int:
	return int((data().get("font_sizes", {}) as Dictionary).get(name, size("texte_min")))


## Vibration [param name] en millisecondes (0 si inconnue).
static func vibration(name: String) -> int:
	return int((data().get("vibrations", {}) as Dictionary).get(name, 0))
