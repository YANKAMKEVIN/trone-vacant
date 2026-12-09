class_name EncounterWatch
extends RefCounted
## Le guet d'un groupe d'ennemis visible dans un lieu (logique pure, sur le plan x, z) : un
## regard qui balaie de part et d'autre de sa direction, un cône de vue et une distance de
## contact. Le combat part de [method step] :
## - Kamé arrive au contact sans avoir été vu : il touche le premier → **avantage** ;
## - le guetteur le voit : il charge ; si Kamé lui tournait le dos → **embuscade**, sinon
##   **normal**.
## Orientation (yaw) comme Godot : 0 regarde vers −z, direction = (−sin, −cos).

var position: Vector2
var base_yaw: float
## Réglages (`data/battle/placements/_guet.json` et la rencontre) : portée et demi-angle du
## regard, balayage (amplitude, période), contact, angle au-delà duquel Kamé « tourne le dos ».
var sight_range: float = 6.0
var half_angle: float = deg_to_rad(35.0)
var sweep: float = deg_to_rad(40.0)
var sweep_period: float = 6.0
var contact: float = 1.4
var back_angle: float = deg_to_rad(110.0)
var time: float = 0.0


static func create(at: Vector2, yaw: float, settings: Dictionary) -> EncounterWatch:
	var w := EncounterWatch.new()
	w.position = at
	w.base_yaw = yaw
	w.sight_range = float(settings.get("portee", w.sight_range))
	w.half_angle = deg_to_rad(float(settings.get("demi_angle_deg", 35.0)))
	w.sweep = deg_to_rad(float(settings.get("balayage_deg", 40.0)))
	w.sweep_period = maxf(0.1, float(settings.get("balayage_periode", 6.0)))
	w.contact = float(settings.get("contact", w.contact))
	w.back_angle = deg_to_rad(float(settings.get("dos_deg", 110.0)))
	return w


static func direction(yaw: float) -> Vector2:
	return Vector2(-sin(yaw), -cos(yaw))


## Direction actuelle du regard (le balayage suit le temps).
func gaze_yaw() -> float:
	return base_yaw + sweep * sin(TAU * time / sweep_period)


## [param at] est-il dans le cône de vue ?
func sees(at: Vector2) -> bool:
	var to := at - position
	if to.length() > sight_range:
		return false
	if to.length() < 0.001:
		return true
	return absf(direction(gaze_yaw()).angle_to(to)) <= half_angle


## Avance de [param delta] secondes ; rend l'ouverture du combat qui commence ("avantage",
## "normal", "embuscade"), ou "" si rien ne se passe. [param player_yaw] : orientation de Kamé.
func step(delta: float, player: Vector2, player_yaw: float) -> String:
	time += delta
	if sees(player):
		var to_watcher := position - player
		var away := absf(direction(player_yaw).angle_to(to_watcher)) > back_angle
		return "embuscade" if away else "normal"
	if player.distance_to(position) <= contact:
		return "avantage"
	return ""
