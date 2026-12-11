class_name BattleStatus
extends RefCounted
## Effets de combat (dossier des systèmes v0, « Les effets ») : pose, durée, tic de début de
## tour, fin, Purifié, et l'effet Protégé tenu à jour par la posture Garde. Chaque changement
## renvoie des événements, que la présentation joue dans l'ordre. Les changements de Vitesse
## (Ralenti) sont reportés dans la file par [Battle] à la fin de chaque action.

## Lien faible vers le combat (pas de cycle de références : le combat se libère seul).
var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()


func _init(battle: Battle) -> void:
	_ref = weakref(battle)


## Tente de poser [param id] (chance [param chance]) de [param source] sur [param target].
func apply(source: Combatant, target: Combatant, id: String, chance: float,
		events: Array[Dictionary], extra: Dictionary = {}) -> bool:
	var catalog := _battle.catalog
	var data := catalog.effect(id)
	if data.is_empty() or not target.is_up():
		return false
	chance = _battle.terrain.effect_chance(id, chance)
	if chance < 1.0 and _battle.rng.randf() >= chance:
		return false
	if id == "paralysie" and target.turns_since_paralysis < int(data.get("immunite_tours", 2)):
		return false
	var entry := {"turns": BattleFormula.effect_turns(catalog, source, target, id),
		"source": source.uid if source != null else ""}
	entry.merge(extra, true)
	var bonus := _battle.terrain.duration_bonus(id)
	if bonus > 0:
		if int(entry["turns"]) > 0:
			entry["turns"] = int(entry["turns"]) + bonus
		else:
			entry["restant"] = bonus
	target.effects[id] = entry
	events.append({"type": "effet", "uid": target.uid, "effet": id, "nom": data.get("nom", id)})
	return true


## Retire [param id] de [param target] (fin de durée, Purifié, Voile consommé…).
func remove(target: Combatant, id: String, events: Array[Dictionary]) -> void:
	if not target.effects.has(id):
		return
	target.effects.erase(id)
	events.append({"type": "effet_fini", "uid": target.uid, "effet": id})


## Purifié : retire tous les effets négatifs.
func purify(target: Combatant, events: Array[Dictionary]) -> void:
	for id: String in target.effects.keys():
		if bool(_battle.catalog.effect(id).get("negatif", false)):
			remove(target, id, events)
	events.append({"type": "purifie", "uid": target.uid})


## Début du tour de [param c] : la Brûlure le ronge.
func on_turn_start(c: Combatant, events: Array[Dictionary]) -> void:
	if c.has_effect("brulure"):
		var share := float(_battle.catalog.effect("brulure").get("pv_max_par_tour", 0.06))
		var amount := maxi(1, roundi(c.max_hp * share))
		_battle.resolver.hurt(c, amount, null, events, {"cause": "brulure"})


## Fin du tour de [param c] : les durées s'écoulent.
func on_turn_end(c: Combatant, events: Array[Dictionary]) -> void:
	for id: String in c.effects.keys():
		var entry: Dictionary = c.effects[id]
		if int(entry.get("turns", 0)) <= 0:
			continue
		entry["turns"] = int(entry["turns"]) - 1
		if int(entry["turns"]) <= 0:
			remove(c, id, events)


## Garde de Kamé : l'allié le plus faible de son camp porte Protégé, et lui seul.
func sync_protection(events: Array[Dictionary]) -> void:
	for side in [Combatant.ALLY, Combatant.ENEMY]:
		var guard := _battle.guard_of(side)
		var weakest: Combatant = null
		if guard != null:
			for c in _battle.fighters:
				if c.side == side and c.is_fighting() and c != guard \
						and (weakest == null or c.hp_ratio() < weakest.hp_ratio()):
					weakest = c
		for c in _battle.fighters:
			if c.side != side:
				continue
			if c == weakest and not c.has_effect("protege"):
				c.effects["protege"] = {"turns": 0, "source": guard.uid}
				events.append({"type": "effet", "uid": c.uid, "effet": "protege", "nom": I18n.t("Protégé")})
			elif c != weakest and c.has_effect("protege"):
				remove(c, "protege", events)


## Un combattant tombe : ses effets s'éteignent.
func clear(c: Combatant, events: Array[Dictionary]) -> void:
	for id: String in c.effects.keys():
		remove(c, id, events)
