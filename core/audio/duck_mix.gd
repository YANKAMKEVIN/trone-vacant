class_name DuckMix
extends RefCounted
## Baisses de volume en douceur (`data/audio/ducking.json`) : logique pure, sans bus ni son.
## Des raisons (dialogue, sous-titre, pause) sont allumées ou tenues quelques secondes ; chacune
## baisse des bus d'un certain nombre de dB. Par bus la plus forte l'emporte ; [method step] fait
## descendre le niveau lissé à l'attaque de la raison dominante et le remonte au retour de celle
## qui vient de partir (retour fondu, jamais de saut). [AudioDuck] copie ces niveaux sur les bus.

const PATH: String = "res://data/audio/ducking.json"
const DEFAULT_DEPTH_DB: float = 12.0
const DEFAULT_RETURN_S: float = 1.0

static var _data: Dictionary = {}

## Raisons connues : id → {db: {bus → dB}, attaque_s, retour_s}.
var reasons: Dictionary = {}
## Niveau lissé actuel de chaque bus (dB, 0 = intact).
var current: Dictionary = {}
var _active: Dictionary = {}
var _timers: Dictionary = {}
var _depth: Dictionary = {}
var _return: Dictionary = {}
var _buses: Array[String] = []


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func create(source: Dictionary = {}) -> DuckMix:
	var mix := DuckMix.new()
	mix.reasons = (source if not source.is_empty() else data()).get("raisons", {})
	for bus in mix.buses():
		mix.current[bus] = 0.0
	return mix


## Tous les bus qu'une raison peut baisser.
func buses() -> Array[String]:
	if _buses.is_empty():
		for reason: Dictionary in reasons.values():
			for bus: String in reason.get("db", {}):
				if not _buses.has(bus):
					_buses.append(bus)
	return _buses


## Allume ou éteint la raison [param id] (jusqu'à ce qu'on l'éteigne) ; faux si elle est inconnue.
func set_reason(id: String, on: bool) -> bool:
	if not reasons.has(id):
		return false
	_timers.erase(id)
	if on:
		_active[id] = true
	else:
		_active.erase(id)
	return true


## Allume la raison [param id] pendant [param seconds], puis la laisse partir (prolongée si
## elle est déjà tenue plus longtemps).
func hold(id: String, seconds: float) -> bool:
	if not reasons.has(id):
		return false
	if _active.has(id) and not _timers.has(id):
		return true
	_active[id] = true
	_timers[id] = maxf(float(_timers.get(id, 0.0)), seconds)
	return true


func is_on(id: String) -> bool:
	return _active.has(id)


## Raison qui baisse le plus [param bus] en ce moment ("" : aucune).
func dominant(bus: String) -> String:
	var best := ""
	var depth := 0.0
	for id: String in _active:
		var db := float((reasons[id].get("db", {}) as Dictionary).get(bus, 0.0))
		if db < depth:
			depth = db
			best = id
	return best


## Niveau visé pour [param bus] : la baisse la plus forte des raisons allumées (0 sinon).
func target_db(bus: String) -> float:
	var id := dominant(bus)
	return 0.0 if id.is_empty() else float(reasons[id].db[bus])


## Avance de [param delta] secondes ; vrai si un niveau a bougé.
func step(delta: float) -> bool:
	if _active.is_empty() and _is_flat():
		return false
	for id: String in _timers.keys():
		_timers[id] = float(_timers[id]) - delta
		if float(_timers[id]) <= 0.0:
			_timers.erase(id)
			_active.erase(id)
	var moved := false
	for bus in buses():
		var cur := float(current.get(bus, 0.0))
		var target := target_db(bus)
		var now := cur
		if target < cur:
			var id := dominant(bus)
			var attack := float(reasons[id].get("attaque_s", 0.3))
			_depth[bus] = absf(target)
			_return[bus] = float(reasons[id].get("retour_s", DEFAULT_RETURN_S))
			now = target if attack <= 0.0 else maxf(target, cur - absf(target) / attack * delta)
		elif target > cur:
			var rate := float(_depth.get(bus, DEFAULT_DEPTH_DB)) / maxf(0.01, float(_return.get(bus, DEFAULT_RETURN_S)))
			now = minf(target, cur + rate * delta)
		if not is_equal_approx(now, cur):
			current[bus] = now
			moved = true
	return moved


func _is_flat() -> bool:
	for bus: String in current:
		if not is_zero_approx(float(current[bus])):
			return false
	return true
