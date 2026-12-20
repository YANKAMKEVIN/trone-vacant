class_name UiTokens
extends RefCounted
## Jetons de l'interface (`data/ui/tokens.json`, bible UI/UX v0). Les écrans lisent leurs
## couleurs, tailles et durées ici, jamais en dur. Le thème Godot complet (polices, panneaux à
## coins coupés) se construira dessus en phase 2 (skill ui-theme-trone).

const PATH: String = "res://data/ui/tokens.json"

static var _data: Dictionary = {}
## Taille de texte choisie (Réglages → Accessibilité) : 1,0 / 1,15 / 1,3. Posée par `Settings`.
static var text_scale: float = 1.0
## Couleurs remplacées par les réglages d'accessibilité (daltonisme, contraste) : jeton → couleur.
static var _overrides: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Couleur du jeton [param name] (magenta et une erreur s'il est inconnu, pour se voir).
static func color(name: String) -> Color:
	if _overrides.has(name):
		return _overrides[name]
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


## Taille d'un texte de lecture (dialogue, sous-titre, historique), agrandie selon la taille de
## texte choisie ([member text_scale], poids `echelle_texte`). Menus et boutons gardent
## [method font_size] : ils tiennent dans leur cadre.
static func reading_size(name: String) -> int:
	var weight := float((data().get("echelle_texte", {}) as Dictionary).get(name, 1.0))
	return int(roundf(font_size(name) * (1.0 + (text_scale - 1.0) * weight)))


## Remplace des couleurs par les palettes [param ids] (`palettes` des jetons), dans l'ordre ;
## les ids inconnus ou vides sont ignorés, une liste vide rend les couleurs d'origine.
static func set_palettes(ids: Array) -> void:
	_overrides = {}
	var palettes: Dictionary = data().get("palettes", {})
	for id: Variant in ids:
		var palette: Variant = palettes.get(str(id))
		if palette is Dictionary:
			for key: String in palette:
				if not key.begins_with("_"):
					_overrides[key] = Color(palette[key])


## Palettes actives (pour les tests).
static func palette_overrides() -> Dictionary:
	return _overrides.duplicate()


## Vibration [param name] en millisecondes (0 si inconnue).
static func vibration(name: String) -> int:
	return int((data().get("vibrations", {}) as Dictionary).get(name, 0))
