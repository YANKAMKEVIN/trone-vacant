class_name ClimateGround
extends Node
## Le milieu sous les pieds de Kamé, à chaque image : les zones du lieu entier (milieu du
## climat) et celles posées dans le lieu ([ZoneMap]), avec la météo du moment, donnent sa
## vitesse et son droit de courir ([ClimateMovement]), et la distance à laquelle le guet des
## ennemis le voit ([method watch_range]).

var place: Place
var map: ZoneMap
## Zones où se trouve Kamé en ce moment.
var zones: Array[String] = []
## Dernier calcul : {vitesse, course, guet} (guet rapporté à 1 m).
var movement: Dictionary = {"vitesse": 1.0, "course": true, "guet": 1.0}
var _weather: Array[String] = []


## Rend null si le lieu n'a ni climat ni zone (salles du socle : rien ne change).
static func create(target: Place) -> ClimateGround:
	var entries: Array = target.layout.data.get("zones_climat", [])
	if target.climate.is_empty() and entries.is_empty():
		return null
	var ground := ClimateGround.new()
	ground.name = "Milieu"
	ground.place = target
	ground.map = ZoneMap.from_data(entries)
	ground.map.trail = target.layout.trail
	ground._weather.assign(target.climate.get("meteo", []))
	# Avant le joueur : sa vitesse de cette image tient déjà compte du sol.
	ground.process_physics_priority = -10
	return ground


func _physics_process(_delta: float) -> void:
	refresh()


func refresh() -> void:
	var player := place.player
	if player == null:
		return
	zones.assign(place.climate.get("zones", []))
	for z in map.zones_at(Vector2(player.global_position.x, player.global_position.z)):
		if not z in zones:
			zones.append(z)
	movement = ClimateMovement.compute(ClimateCatalog.shared(), zones, _weather, player.running, 1.0)
	player.speed_scale = float(movement.vitesse)
	player.run_allowed = bool(movement.course)


## Distance de guet d'un groupe qui voit à [param base] mètres d'ordinaire, là où est Kamé.
func watch_range(base: float) -> float:
	return float(ClimateMovement.compute(ClimateCatalog.shared(), zones, _weather,
		place.player.running, base).guet)
