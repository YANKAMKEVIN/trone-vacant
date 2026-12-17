class_name ConduitCycle
extends RefCounted
## Cycle propre au pilote : aucune cible remplacée pendant la charge.

var phase: String = "pointe"
var target: String = ""
var ally_acted: bool = true
var interruptions: int = 0
var spec: Dictionary
var _ref: WeakRef
var battle: Battle:
	get:
		return _ref.get_ref()


func _init(b: Battle, data: Dictionary) -> void:
	_ref = weakref(b)
	spec = data.duplicate(true)


func owns(c: Combatant) -> bool:
	return c != null and c.base_id == String(spec.get("id", ""))


func choose(c: Combatant) -> BattleAction:
	if not owns(c):
		return null
	if phase == "charge":
		var victim := battle.find(target)
		if victim == null or not victim.is_fighting() or c.has_effect("paralysie") \
				or not victim in battle.targeting.choices(c, battle.catalog.technique(String(spec.frappe))):
			_cancel()
		elif not ally_acted:
			return BattleAction.make("defendre", c.uid)
	if phase == "pointe" and not ally_acted:
		return BattleAction.make("technique", c.uid, String(spec.purge))
	match phase:
		"charge":
			return BattleAction.make("technique", c.uid, String(spec.frappe), [target])
		"purge":
			return BattleAction.make("technique", c.uid, String(spec.purge))
		"preparation":
			return BattleAction.make("technique", c.uid, String(spec.preparation))
	var pool := battle.targeting.choices(c, battle.catalog.technique(String(spec.pointe)))
	return BattleAction.make("technique", c.uid, String(spec.pointe), [pool[0].uid]) \
		if not pool.is_empty() else BattleAction.make("defendre", c.uid)


func after_action(c: Combatant, action: BattleAction, events: Array[Dictionary]) -> void:
	if spec.is_empty():
		return
	if c.is_ally() and battle.rules.ends_turn(action):
		ally_acted = true
	if owns(c) and action.kind == "technique":
		if action.id == String(spec.pointe):
			phase = "preparation"
		elif action.id == String(spec.preparation):
			var pool := battle.targeting.opponents(c)
			target = pool[0].uid if not pool.is_empty() else ""
			phase = "charge" if not target.is_empty() else "purge"
			ally_acted = false
		elif action.id == String(spec.frappe):
			phase = "purge"
			ally_acted = false
		elif action.id == String(spec.purge):
			phase = "pointe"
			target = ""
	if phase != "charge":
		return
	var bearer := battle.find(String(spec.id))
	var victim := battle.find(target)
	var hit := events.any(func(e: Dictionary) -> bool:
		return e.type == "degats" and e.get("uid", "") == String(spec.id) \
			and int(e.montant) > 0)
	var breaking := action.kind == "technique" and bool(
		battle.resolver.technique_for(c, action.id).get("brise_bouclier", false))
	if bearer == null or not bearer.is_fighting() or bearer.has_effect("paralysie") \
			or victim == null or not victim.is_fighting() or (hit and breaking):
		_cancel()
		events.append({"type": "tactique_interrompue", "uid": String(spec.id),
			"nom": String(spec.interruption)})


func on_turn(c: Combatant) -> void:
	if owns(c) and phase == "charge" and (not c.is_fighting() or c.has_effect("paralysie")):
		_cancel()


func _cancel() -> void:
	if phase == "charge":
		interruptions += 1
	phase = "purge"
