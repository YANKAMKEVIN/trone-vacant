class_name SiegeBattle
extends RefCounted
## La bataille d'armée de la plaine (dossier 11, sections 6.2, 7.3 et 7.4) : trois couloirs qui
## avancent seuls, un ordre par couloir que le joueur change quand il veut. Logique pure, en pas
## fixes ([method step]) : rejouée à l'identique, testable sans écran. La bataille ne se perd
## jamais : un couloir perdu rend seulement la brèche plus dure. Données :
## `data/armee/bataille.json`.

signal betrayed(lane: String)
signal lane_lost(lane: String)

const PATH: String = "res://data/armee/bataille.json"

static var _data: Dictionary = {}

## Terrain de chaque couloir (0 perdu, « fin » au pied des murs).
var terrain: Dictionary = {}
## Ordre de chaque couloir.
var orders: Dictionary = {}
## Force des unités de chaque couloir.
var strength: Dictionary = {}
var elapsed: float = 0.0
var betrayal_done: bool = false
## Couloir de l'unité qui trahira ("" : aucune trahison).
var traitor_lane: String = ""
var _traitor_force: int = 0
var _pressure: float = 0.0
var _charge: Dictionary = {}
var _tired: Dictionary = {}
var _lost: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func lanes() -> Array[String]:
	var out: Array[String] = []
	for l: Variant in data().get("couloirs", []):
		out.append(str(l))
	return out


## Bataille pour la partie [param flags] : unités placées au conseil ([WarCouncil]), force de
## l'armée, unités ennemies, trahison.
static func from_flags(flags: Dictionary) -> SiegeBattle:
	var placement := WarCouncil.placement(flags)
	var units: Dictionary = {}
	for u in ArmyForce.allied_units(flags):
		units[str(u.id)] = int(u.force)
	var traitor := ""
	if ArmyForce.betrayed(flags):
		traitor = str((ArmyForce.data().get("trahison", {}) as Dictionary).get("province", ""))
	return SiegeBattle.new(placement, units, ArmyForce.total(flags, false),
		ArmyForce.enemy_units(flags), traitor)


## [param placement] : unité → couloir (« camp » : ne se bat pas) ; [param units] : unité → force.
func _init(placement: Dictionary = {}, units: Dictionary = {}, army_force: int = 0,
		enemies: int = 0, traitor: String = "") -> void:
	var d := data()
	for lane in lanes():
		terrain[lane] = float(d.get("depart", 50.0))
		orders[lane] = str(d.get("ordre_depart", "avancer"))
		strength[lane] = 0
		_charge[lane] = 0.0
		_tired[lane] = 0.0
	var team: Dictionary = d.get("equipe", {})
	if strength.has(str(team.get("couloir", ""))):
		strength[str(team.couloir)] += int(team.get("force", 0))
	for id: Variant in units:
		var lane := str(placement.get(id, ""))
		if strength.has(lane):
			strength[lane] += int(units[id])
			if str(id) == traitor:
				traitor_lane = lane
				_traitor_force = int(units[id])
	_pressure = float(d.get("pression", 1.6)) + float(d.get("pression_ennemi", 0.3)) * enemies \
		- float(d.get("allege_force", 0.04)) * maxf(0.0, float(army_force) - 10.0)


func duration() -> float:
	return float(data().get("duree_s", 90.0))


func finished() -> bool:
	return elapsed >= duration() - 0.001


## Donne l'ordre [param order] au couloir [param lane] ; faux si l'un ou l'autre est inconnu.
func give(lane: String, order: String) -> bool:
	if not orders.has(lane) or not (data().get("ordres", {}) as Dictionary).has(order):
		return false
	if orders[lane] != order:
		orders[lane] = order
		_charge[lane] = 0.0
	return true


## Avance la bataille de [param dt] secondes, en pas fixes.
func advance(dt: float) -> void:
	var step_s := float(data().get("pas_s", 0.25))
	var left := dt
	while left > 0.0 and not finished():
		var s := minf(step_s, left)
		step(s)
		left -= s


## Un pas de [param dt] secondes.
func step(dt: float) -> void:
	var d := data()
	if not betrayal_done and not traitor_lane.is_empty() and elapsed >= float(d.get("trahison_s", 54.0)):
		_betray()
	var rates: Dictionary = {}
	for lane in lanes():
		rates[lane] = _rate(lane, dt)
	for lane in lanes():
		var support := _support_to(lane)
		var change := (float(rates[lane]) + support) * dt
		_move(lane, change)
	elapsed += dt


## Couloirs perdus (terrain tombé à 0, pour de bon).
func lost_lanes() -> Array[String]:
	var out: Array[String] = []
	for lane in lanes():
		if _lost.get(lane, false):
			out.append(lane)
	return out


## Couloirs arrivés au pied des murs.
func reached_lanes() -> Array[String]:
	var out: Array[String] = []
	for lane in lanes():
		if float(terrain[lane]) >= float(data().get("fin", 100.0)):
			out.append(lane)
	return out


## Vrai si l'unité du couloir est épuisée (après une charge).
func is_tired(lane: String) -> bool:
	return float(_tired.get(lane, 0.0)) > 0.0


## Joue toute la bataille avec les ordres en cours (le bot, la simulation).
func run_to_end() -> void:
	advance(duration() - elapsed)


func _rate(lane: String, dt: float) -> float:
	var d := data()
	var order: Dictionary = (d.get("ordres", {}) as Dictionary).get(orders[lane], {})
	var base := float(strength[lane]) * float(d.get("force_unite", 0.35)) - _pressure
	if float(_tired[lane]) > 0.0:
		_tired[lane] = maxf(0.0, float(_tired[lane]) - dt)
		var charge: Dictionary = (d.get("ordres", {}) as Dictionary).get("charger", {})
		return base - float(charge.get("recul", 1.2))
	var gain := float(order.get("gain", 0.0))
	if order.has("endurance"):
		_charge[lane] = float(_charge[lane]) + dt
		if float(_charge[lane]) >= float(order.endurance):
			_charge[lane] = 0.0
			_tired[lane] = float(order.get("epuise", 10.0))
	var rate := base + gain
	if order.get("tient", false):
		rate = minf(maxf(rate, 0.0), 0.0)
	return rate


func _support_to(lane: String) -> float:
	var all := lanes()
	var i := all.find(lane)
	var out := 0.0
	for j in [i - 1, i + 1]:
		if j < 0 or j >= all.size():
			continue
		var order: Dictionary = (data().get("ordres", {}) as Dictionary).get(orders[all[j]], {})
		out += float(order.get("soutien", 0.0))
	return out


func _move(lane: String, change: float) -> void:
	if _lost.get(lane, false):
		return
	var top := float(data().get("fin", 100.0))
	terrain[lane] = clampf(float(terrain[lane]) + change, 0.0, top)
	if float(terrain[lane]) <= 0.0:
		_lost[lane] = true
		lane_lost.emit(lane)


func _betray() -> void:
	betrayal_done = true
	strength[traitor_lane] = maxi(0, int(strength[traitor_lane]) - _traitor_force)
	_move(traitor_lane, -float(data().get("trahison_recul", 20.0)))
	betrayed.emit(traitor_lane)
