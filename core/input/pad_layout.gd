class_name PadLayout
extends RefCounted
## Disposition de la manette (`data/input/manette.json`, docs/tech/manette.md). Logique pure : les
## liaisons action → bouton ou axe, la réponse du stick droit (caméra), la famille de la manette
## reconnue à son nom et le dessin de chaque bouton. [InputSetup] en tire les événements de
## l'InputMap ; [Manette] et les écrans lisent les dessins.

const PATH: String = "res://data/input/manette.json"

## Boutons par position (convention SDL de Godot : « a » est toujours le bouton du bas).
const BUTTONS: Dictionary = {
	"a": JOY_BUTTON_A, "b": JOY_BUTTON_B, "x": JOY_BUTTON_X, "y": JOY_BUTTON_Y,
	"back": JOY_BUTTON_BACK, "guide": JOY_BUTTON_GUIDE, "start": JOY_BUTTON_START,
	"l3": JOY_BUTTON_LEFT_STICK, "r3": JOY_BUTTON_RIGHT_STICK,
	"lb": JOY_BUTTON_LEFT_SHOULDER, "rb": JOY_BUTTON_RIGHT_SHOULDER,
	"haut": JOY_BUTTON_DPAD_UP, "bas": JOY_BUTTON_DPAD_DOWN,
	"gauche": JOY_BUTTON_DPAD_LEFT, "droite": JOY_BUTTON_DPAD_RIGHT,
}
const AXES: Dictionary = {
	"gauche_x": JOY_AXIS_LEFT_X, "gauche_y": JOY_AXIS_LEFT_Y,
	"droite_x": JOY_AXIS_RIGHT_X, "droite_y": JOY_AXIS_RIGHT_Y,
	"lt": JOY_AXIS_TRIGGER_LEFT, "rt": JOY_AXIS_TRIGGER_RIGHT,
}
## Ordre de recherche des familles : Xbox avant PlayStation (« Xbox Wireless Controller » contient
## le nom Android d'une DualShock 4), la générique en dernier.
const FAMILIES: Array[String] = ["xbox", "nintendo", "playstation", "generique"]
const DRAWN: Array[String] = ["@croix", "@rond", "@carre", "@triangle", "@menu", "@vue"]

## {action, kind: "bouton" | "axe", name, index, sign} dans l'ordre des données.
var bindings: Array[Dictionary] = []
## Zone morte des actions créées par la manette (caméra, zoom…).
var action_dead_zone: float = 0.5
var camera: Dictionary = {"vitesse_rad_s": 2.6, "inclinaison_rad_s": 1.4, "zone_morte": 0.18,
	"courbe": 1.7, "inverser_y": false}
var photo: Dictionary = {"tourner_px_s": 900.0, "zoom_px_s": 520.0}
var navigation: Dictionary = {"seuil": 0.5, "delai_repetition_s": 0.38, "intervalle_repetition_s": 0.11}
var device_threshold: float = 0.5
## famille → {mots: [...], boutons: {nom: dessin}}.
var families: Dictionary = {}
var problems: Array[String] = []


static func load_default() -> PadLayout:
	return from_data(DataFile.load_dict(PATH))


static func from_data(data: Dictionary) -> PadLayout:
	var layout := PadLayout.new()
	var buttons: Dictionary = data.get("boutons", {})
	for action: String in buttons:
		for button: String in buttons[action]:
			if BUTTONS.has(button):
				layout.bindings.append({"action": action, "kind": "bouton", "name": button,
					"index": BUTTONS[button], "sign": 0.0})
			else:
				layout.problems.append("bouton inconnu « %s » pour %s" % [button, action])
	var axes: Dictionary = data.get("axes", {})
	for action: String in axes:
		for spec: String in axes[action]:
			var axis := spec.left(-1)
			var sign_char := spec.right(1)
			if AXES.has(axis) and sign_char in ["+", "-"]:
				layout.bindings.append({"action": action, "kind": "axe", "name": spec,
					"index": AXES[axis], "sign": 1.0 if sign_char == "+" else -1.0})
			else:
				layout.problems.append("axe inconnu « %s » pour %s" % [spec, action])
	layout.action_dead_zone = float(data.get("zone_morte_axes", layout.action_dead_zone))
	layout.camera.merge(data.get("camera", {}), true)
	layout.photo.merge(data.get("photo", {}), true)
	layout.navigation.merge(data.get("navigation", {}), true)
	layout.device_threshold = float((data.get("appareil", {}) as Dictionary).get("seuil_stick",
		layout.device_threshold))
	layout.families = data.get("familles", {})
	for family in FAMILIES:
		if not layout.families.has(family):
			layout.problems.append("famille absente : %s" % family)
	return layout


## Problèmes des données (vide = tout va bien), y compris les actions de [param known] qui
## n'ont aucun bouton ni axe.
func validate(known: Array = []) -> Array[String]:
	var out: Array[String] = problems.duplicate()
	for action: String in known:
		if button_for(action).is_empty() and axes_for(action).is_empty():
			out.append("action sans manette : %s" % action)
	for family: String in families:
		var drawn: Dictionary = (families[family] as Dictionary).get("boutons", {})
		for button: String in drawn:
			var shape := str(drawn[button])
			if shape.begins_with("@") and not shape in DRAWN:
				out.append("dessin inconnu %s (%s, %s)" % [shape, family, button])
	return out


## Premier bouton lié à [param action] ("" s'il n'y en a pas).
func button_for(action: String) -> String:
	for b in bindings:
		if b.action == action and b.kind == "bouton":
			return str(b.name)
	return ""


func axes_for(action: String) -> Array[String]:
	var out: Array[String] = []
	for b in bindings:
		if b.action == action and b.kind == "axe":
			out.append(str(b.name))
	return out


## Actions qui n'existent que pour la manette (pas dans actions.json) : à créer.
func actions() -> Array[String]:
	var out: Array[String] = []
	for b in bindings:
		if not str(b.action) in out:
			out.append(str(b.action))
	return out


## Famille d'une manette d'après son nom (Android le donne : « Xbox Wireless Controller »…).
func family_of(joy_name: String) -> String:
	var lower := joy_name.to_lower()
	for family in FAMILIES:
		for word: String in (families.get(family, {}) as Dictionary).get("mots", []):
			if not word.is_empty() and lower.contains(word):
				return family
	return "generique"


## Dessin du bouton [param button] pour [param family] : un texte court ou « @forme ».
func glyph(button: String, family: String) -> String:
	var drawn: Dictionary = (families.get(family, families.get("generique", {})) as Dictionary).get("boutons", {})
	return str(drawn.get(button, button.to_upper()))


## Dessin du bouton de [param action] ("" si l'action n'a pas de bouton).
func action_glyph(action: String, family: String) -> String:
	var button := button_for(action)
	return "" if button.is_empty() else glyph(button, family)


## Rotation de caméra pour une image : [param stick] (x à droite, y vers le bas, longueur ≤ 1)
## pendant [param delta] s → (lacet, tangage) en radians, signes de [method FollowCamera.rotate_by]
## et [method FollowCamera.tilt_by]. Zone morte radiale, puis courbe (précis au centre, vif au bout).
func look_delta(stick: Vector2, delta: float) -> Vector2:
	var length := minf(stick.length(), 1.0)
	var dead := float(camera.zone_morte)
	if length <= dead:
		return Vector2.ZERO
	var amount := pow((length - dead) / (1.0 - dead), float(camera.courbe))
	var dir := stick.normalized() * amount
	var pitch := dir.y * (-1.0 if bool(camera.inverser_y) else 1.0)
	return Vector2(-dir.x * float(camera.vitesse_rad_s), -pitch * float(camera.inclinaison_rad_s)) * delta
