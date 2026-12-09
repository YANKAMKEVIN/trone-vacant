class_name BattleSettings
extends RefCounted
## Réglages du combat choisis par le joueur (vitesse des animations, mouvements réduits), gardés
## dans `user://combat.json`. Un fichier absent ou abîmé redonne les valeurs par défaut : ce
## n'est pas une partie, rien ne s'y perd.

const PATH: String = "user://combat.json"
const PRESENTATION: String = "res://data/battle/presentation.json"

static var _presentation: Dictionary = {}

var speed_index: int = 0
## Coupe les secousses et les ralentis (bible UI/UX, accessibilité).
var reduced_motion: bool = false
var _path: String = PATH


static func presentation() -> Dictionary:
	if _presentation.is_empty():
		_presentation = DataFile.load_dict(PRESENTATION)
	return _presentation


static func load_from(path: String = PATH) -> BattleSettings:
	var s := BattleSettings.new()
	s._path = path
	if FileAccess.file_exists(path):
		var json := JSON.new()
		var parsed: Variant = null
		if json.parse(FileAccess.get_file_as_string(path)) == OK:
			parsed = json.data
		if parsed is Dictionary:
			s.speed_index = clampi(int(parsed.get("vitesse", 0)), 0, s.speeds().size() - 1)
			s.reduced_motion = bool(parsed.get("mouvements_reduits", false))
	return s


func speeds() -> Array:
	return presentation().get("vitesses", [1.0])


func speed() -> float:
	return float(speeds()[speed_index])


## Passe à la vitesse suivante (×1 → ×1,5 → ×2 → ×1) et l'enregistre.
func cycle_speed() -> float:
	speed_index = (speed_index + 1) % speeds().size()
	save()
	return speed()


func save() -> void:
	var file := FileAccess.open(_path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"vitesse": speed_index,
			"mouvements_reduits": reduced_motion}))
