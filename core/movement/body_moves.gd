class_name BodyMoves
extends RefCounted
## Quand le corps joue l'arrêt et le demi-tour en course (étude face à Expedition 33, section 3,
## « le corps du héros ») : logique pure, réglages `allures` de
## `data/player/clips_exploration.json`.
##
## - arrêt : le joystick est lâché alors que Kamé court (au moins `vitesse_min_part` de la
##   vitesse de course) ;
## - demi-tour : le joystick est tiré à plus de `angle_min_deg` du regard, à la même allure.

const PATH: String = "res://data/player/clips_exploration.json"

var rules: Dictionary = {}


static func load_default() -> BodyMoves:
	return BodyMoves.from_data(DataFile.load_dict(PATH))


static func from_data(data: Dictionary) -> BodyMoves:
	var moves := BodyMoves.new()
	var found: Variant = data.get("allures", {})
	moves.rules = found if found is Dictionary else {}
	return moves


## Réglages de l'allure [param move] (« arret », « demi_tour »), {} si absente.
func rule(move: String) -> Dictionary:
	var found: Variant = rules.get(move, {})
	return found if found is Dictionary else {}


## Clip de l'allure [param move], "" si absente.
func clip_of(move: String) -> String:
	return str(rule(move).get("clip", ""))


## L'allure à jouer maintenant, ou "" : [param speed] vitesse au sol (m/s), [param run_speed]
## vitesse de course, [param input] force du joystick (0 : lâché), [param facing] regard et
## [param wanted] direction demandée (radians, lacet).
func trigger(speed: float, run_speed: float, input: float, facing: float, wanted: float) -> String:
	if input <= 0.0:
		return "arret" if _fast("arret", speed, run_speed) else ""
	var angle := absf(wrapf(wanted - facing, -PI, PI))
	if _fast("demi_tour", speed, run_speed) \
			and angle >= deg_to_rad(float(rule("demi_tour").get("angle_min_deg", 150.0))):
		return "demi_tour"
	return ""


func _fast(move: String, speed: float, run_speed: float) -> bool:
	var r := rule(move)
	return not r.is_empty() and speed >= float(r.get("vitesse_min_part", 0.7)) * run_speed
