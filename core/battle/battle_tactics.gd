class_name BattleTactics
extends RefCounted
## Formation facultative d'une rencontre : protection, tir et préparation interrompable.
## Tout l'état est propre au combat ; les rencontres sans `tactique` restent inchangées.

var conduit: ConduitCycle
var data: Dictionary
var prepared: Dictionary = {}
var interruptions: int = 0
var volleys: int = 0
var interceptions: int = 0
var fallen: Array[String] = []
var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()


func _init(battle: Battle, spec: Dictionary) -> void:
	_ref = weakref(battle)
	data = spec.duplicate(true)
	conduit = ConduitCycle.new(battle, spec.get("conduit", {}))


func active() -> bool:
	return not data.is_empty()


func role(c: Combatant) -> Dictionary:
	return data.get("roles", {}).get(c.base_id, {})


func on_start(_events: Array[Dictionary]) -> void:
	for c in _battle.fighters:
		var r := role(c)
		if r.has("posture"):
			c.posture = String(r.posture)


func on_turn(c: Combatant, events: Array[Dictionary]) -> void:
	conduit.on_turn(c)
	if prepared.has(c.uid) and (not c.is_up() or c.has_effect("paralysie")):
		_cancel(c, events)


func choose(c: Combatant) -> BattleAction:
	var pilot := conduit.choose(c)
	if pilot != null:
		return pilot
	var r := role(c)
	if r.is_empty():
		return null
	match String(r.type):
		"gardien":
			if c.turns_played % int(r.alternance) == 0:
				return BattleAction.make("defendre", c.uid)
			return null
		"meneur":
			return BattleAction.make("technique", c.uid,
				String(r.salve if prepared.has(c.uid) else r.preparation))
		"tireur":
			var tech := String(r.tir)
			var pool := _battle.targeting.choices(c, _battle.catalog.technique(tech))
			if not pool.is_empty():
				var target := pool[0]
				for other in pool:
					if other.hp_ratio() < target.hp_ratio():
						target = other
				return BattleAction.make("technique", c.uid, tech, [target.uid])
	return null


func after_action(c: Combatant, action: BattleAction, events: Array[Dictionary]) -> void:
	conduit.after_action(c, action, events)
	if not active():
		return
	var r := role(c)
	if String(r.get("type", "")) == "meneur" and action.kind == "technique":
		if action.id == String(r.preparation):
			prepared[c.uid] = true
			_battle.status.apply(c, c, String(data.effet_preparation), 1.0, events)
		elif action.id == String(r.salve):
			_clear(c, events)
			volleys += 1
	for e in events.duplicate():
		var uid := String(e.get("uid", ""))
		if e.type == "protection" and not role(_battle.find(uid)).is_empty():
			interceptions += 1
		if e.type == "tombe" and data.roles.has(uid) and not uid in fallen:
			fallen.append(uid)
	for uid: String in prepared.keys():
		var leader := _battle.find(uid)
		var hit := events.any(func(e: Dictionary) -> bool:
			return e.type == "degats" and e.get("uid", "") == uid and int(e.montant) > 0)
		if not leader.is_up() or leader.has_effect("paralysie") or hit:
			_cancel(leader, events)


## La salve perd la contribution des membres tombés, y compris si le gardien tombe d'abord.
func power_mult(c: Combatant, technique: String) -> float:
	if not active():
		return 1.0
	var r := role(c)
	if String(r.get("salve", "")) != technique:
		return 1.0
	return float(contributors().size()) / maxi(1, (data.roles as Dictionary).size())


func contributors() -> Array[String]:
	var out: Array[String] = []
	for id: String in data.get("roles", {}):
		var c := _battle.find(id)
		if c != null and c.is_fighting():
			out.append(c.uid)
	return out


func report() -> Dictionary:
	return {"salves": volleys, "interruptions": interruptions + conduit.interruptions,
		"interceptions": interceptions, "ordre": fallen.duplicate()}


func _clear(c: Combatant, events: Array[Dictionary]) -> void:
	prepared.erase(c.uid)
	_battle.status.remove(c, String(data.effet_preparation), events)


func _cancel(c: Combatant, events: Array[Dictionary]) -> void:
	_clear(c, events)
	interruptions += 1
	events.append({"type": "tactique_interrompue", "uid": c.uid,
		"nom": String(data.textes.interruption)})
