class_name BattleBoss
extends RefCounted
## Les chefs qui frappent les premiers et changent de garde (dossier 09 : Modou) [D] :
## - `premier` (profil) : il joue avant tout le monde au début du combat, et de nouveau au début
##   de chaque phase ;
## - `phases` (profil) : [{seuil, nom, technique, vise}] : sous `seuil` de ses PV, il annonce la
##   phase (`nom`), lance aussitôt `technique` sur lui-même (Garde de fer : un Bouclier), joue
##   tout de suite, et, avec `vise: "plus_faible"`, frappe toujours l'allié qui a le moins de PV ;
## - `plancher` (profil) : ses PV ne descendent jamais sous cette part (Modou à l'embuscade : il
##   ne peut pas être vaincu).

var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()


func _init(battle: Battle) -> void:
	_ref = weakref(battle)


## Début du combat : ceux qui frappent les premiers passent en tête de la file.
func on_start(events: Array[Dictionary]) -> void:
	for c in _battle.side_of(Combatant.ENEMY):
		if c.first_strike:
			_strike_first(c, events)


## Après chaque action : un chef passé sous un seuil change de phase.
func check(events: Array[Dictionary]) -> void:
	for c in _battle.side_of(Combatant.ENEMY):
		if not c.is_up() or c.phase >= c.phases.size():
			continue
		var next: Dictionary = c.phases[c.phase]
		if c.hp > c.max_hp * float(next.get("seuil", 0.5)):
			continue
		c.phase += 1
		if next.has("cycle"):
			c.cycle = (next.cycle as Dictionary).duplicate(true)
		if next.has("techniques"):
			c.techniques.assign(next.techniques)
		events.append({"type": "phase", "uid": c.uid, "nom": String(next.get("nom", ""))})
		var tech := String(next.get("technique", ""))
		if not tech.is_empty():
			var t := _battle.catalog.technique(tech)
			if t.has("bouclier"):
				var amount := BattleFormula.restore(_battle.catalog, c, c, float(t["bouclier"]), false)
				_battle.status.apply(c, c, "bouclier", 1.0, events, {"amount": amount})
		c.focus_weakest = String(next.get("vise", "")) == "plus_faible" or c.focus_weakest
		if c.first_strike:
			_strike_first(c, events)


func _strike_first(c: Combatant, events: Array[Dictionary]) -> void:
	var first := INF
	for f in _battle.fighters:
		if f != c and f.is_fighting():
			first = minf(first, f.ready_at)
	if first < INF:
		c.ready_at = maxf(_battle.queue.now, first - 1.0)
	events.append({"type": "premier", "uid": c.uid})
