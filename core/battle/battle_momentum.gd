class_name BattleMomentum
extends RefCounted
## Déséquilibre et appui des compagnons : état transitoire, jamais écrit dans la sauvegarde.

static var _data: Dictionary = {}
var enabled: bool = false
var flags: Dictionary = {}
var gauges: Dictionary = {}
var protected_by: Array[String] = []
var prepared_by: Array[String] = []
var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()


func _init(battle: Battle) -> void:
	_ref = weakref(battle)


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict("res://data/battle/elan.json")
	return _data


static func text(id: String) -> String:
	return String(data().get("textes", {}).get(id, ""))


## Le récit suit l'interrupteur « actif » de elan.json (coupé tant que Kevin ne l'a pas essayé,
## décision du 12 décembre) ; l'arène d'entraînement le force pour qu'on puisse l'essayer.
static func active_by_default() -> bool:
	return bool(data().get("actif", false))


func configure(state_flags: Dictionary = {}, force: bool = false) -> void:
	enabled = force or active_by_default()
	flags = state_flags.duplicate(true)
	if not enabled:
		return
	for c in _battle.side_of(Combatant.ENEMY):
		if c.base_id == "capitaine_essomba" and c.phases.is_empty():
			c.phases = data().phases.duplicate(true)
			c.techniques.clear()


func ratio(c: Combatant) -> float:
	return float(gauges.get(c.uid, 0.0)) / float(data().maximum) if enabled else 0.0


func is_open(c: Combatant) -> bool:
	return ratio(c) >= 1.0


func add(target: Combatant, amount: float, events: Array[Dictionary]) -> void:
	if not enabled or target.is_ally() or not target.is_fighting() or is_open(target):
		return
	gauges[target.uid] = minf(float(data().maximum), float(gauges.get(target.uid, 0)) + amount)
	if is_open(target):
		events.append({"type": "desequilibre", "uid": target.uid})


func consume(actor: Combatant, target: Combatant, events: Array[Dictionary]) -> float:
	if not actor.is_ally() or not is_open(target):
		return 1.0
	gauges[target.uid] = 0.0
	events.append({"type": "ouverture", "uid": target.uid})
	return float(data().ouverture)


func hit(actor: Combatant, target: Combatant, weakness: bool, lost: int,
		events: Array[Dictionary]) -> void:
	if actor.is_ally() and lost > 0:
		add(target, float(data().faiblesse if weakness else data().coup), events)


func parry(defender: Combatant, enemy: Combatant, events: Array[Dictionary]) -> void:
	if not enabled:
		return
	add(enemy, float(data().parade), events)
	var companion := _supporter(defender, prepared_by)
	if companion != null:
		prepared_by.append(companion.uid)
		_battle.gain_energy(defender, int(data().energie), events)
		_battle.gain_energy(companion, int(data().energie), events)
		events.append({"type": "appui_lie", "uid": companion.uid, "nom": companion.display_name})


func protect(target: Combatant, amount: int, source: Combatant,
		events: Array[Dictionary]) -> int:
	if not enabled or source == null or source.is_ally() or amount < target.hp:
		return amount
	var companion := _supporter(target, protected_by)
	if companion == null:
		return amount
	protected_by.append(companion.uid)
	events.append({"type": "intervention", "uid": companion.uid,
		"protege": target.uid, "nom": companion.display_name})
	return roundi(amount * (1.0 - float(data().protection)))


func _supporter(hero: Combatant, used: Array[String]) -> Combatant:
	if not hero.base_id in ["kame", "sika", "alma"]:
		return null
	for c in _battle.side_of(Combatant.ALLY):
		if c == hero or not c.is_fighting() or c.uid in used:
			continue
		if float(flags.get("allegeance." + c.base_id, 0)) >= float(data().loyaute):
			return c
	return null


## Annonce les gestes de la partition, sans dépendre de l'aléatoire ni révéler le timing exact.
static func cue(id: String, kind: String, feints: bool) -> String:
	var key := "sol" if kind == "sol" else ("feinte" if feints else
		("chaine" if BattleDefense.strikes(id).size() > 1 else "coup"))
	return String(data().signaux.get(key, ""))
