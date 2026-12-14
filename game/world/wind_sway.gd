class_name WindSway
extends Node
## Végétation qui bouge au vent (`data/monde/vent.json`) : les fougères, herbes, fleurs, buissons
## d'un lieu penchent doucement autour de leur pied, chacun à sa phase, avec des rafales plus
## fortes qui traversent le lieu. Un seul nœud et un seul calcul par image pour tout le lieu.
## Les objets inclinés sont ceux de [PropPlacer] dont le modèle figure dans le fichier.

const PATH: String = "res://data/monde/vent.json"

static var _data: Dictionary = {}

var _plants: Array[Node3D] = []
var _rest: Array[Vector3] = []
var _amp: Array[float] = []
var _speed: Array[float] = []
var _time: float = 0.0
var _wind: Vector2 = Vector2.RIGHT
var _gust: float = 0.3


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Réglage du modèle [param model_path], ou {} s'il ne bouge pas.
static func entry_of(model_path: String) -> Dictionary:
	return data().get("modeles", {}).get(model_path.get_file().get_basename(), {})


## Ajoute [param body] aux plantes qui bougent, si son modèle est de la liste.
func add(body: Node3D, model_path: String) -> bool:
	var entry := entry_of(model_path)
	if entry.is_empty():
		return false
	_plants.append(body)
	_rest.append(body.rotation)
	_amp.append(deg_to_rad(float(entry.amplitude_deg)))
	_speed.append(float(entry.vitesse))
	return true


func count() -> int:
	return _plants.size()


func _ready() -> void:
	var wind: Dictionary = data().get("vent", {})
	var angle := deg_to_rad(float(wind.get("direction_deg", 0.0)))
	_wind = Vector2(cos(angle), sin(angle))
	_gust = float(wind.get("rafale", 0.3))


func _process(delta: float) -> void:
	_time += delta
	apply(_time)


## Incline chaque plante pour l'instant [param time] (testable sans image).
func apply(time: float) -> void:
	for i in _plants.size():
		var plant := _plants[i]
		if not is_instance_valid(plant):
			continue
		var at := plant.position
		var phase := (at.x * _wind.x + at.z * _wind.y) * 0.35
		var gust := 1.0 + _gust * sin(time * 0.37 - phase * 0.6)
		var swing := sin(time * _speed[i] + phase) + 0.4 * sin(time * _speed[i] * 2.1 + at.x)
		var lean := swing * _amp[i] * gust
		plant.rotation = _rest[i] + Vector3(lean * _wind.y, 0.0, -lean * _wind.x)
