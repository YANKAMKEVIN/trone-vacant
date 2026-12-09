class_name FireFlicker
extends Node
## Fait vaciller la lumière parente (feu de brasero) : énergie et hauteur légèrement bruitées,
## chaque feu avec sa propre graine pour qu'ils ne battent pas ensemble.

const AMOUNT: float = 0.18
const SPEED: float = 7.0

var _light: Light3D
var _base: float = 1.0
var _origin: Vector3
var _noise := FastNoiseLite.new()
var _time: float = 0.0


func _ready() -> void:
	_light = get_parent() as Light3D
	if _light == null:
		return
	_base = _light.light_energy
	_origin = _light.position
	_noise.seed = int(_origin.x * 97.0 + _origin.z * 31.0)
	_noise.frequency = 1.0


func _process(delta: float) -> void:
	if _light == null:
		return
	_time += delta * SPEED
	var n := _noise.get_noise_1d(_time)
	_light.light_energy = _base * (1.0 + AMOUNT * n)
	_light.position = _origin + Vector3(0, 0.04 * n, 0)
