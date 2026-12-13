class_name BattleMotionWarm
extends RefCounted
## Prépare les gestes usuels pendant la construction de la scène, pas au premier contact.


static func prepare(battle: Battle, figures: Dictionary) -> void:
	var limit := int(BattleMotions.data().get("preparer_max", 3))
	for c in battle.fighters:
		if not c.active or not figures.has(c.uid):
			continue
		var ids: Array[String] = [c.strike_technique()]
		for id in c.techniques:
			if not id in ids and ids.size() < limit:
				ids.append(id)
		for id in ids:
			var gesture := BattleMotions.gesture(id, c.weapon, "melee")
			var usage := BattleMotions.usage(id, c.weapon, gesture)
			for child in (figures[c.uid] as Node3D).get_children():
				if child.has_method("prepare_combat"):
					child.call("prepare_combat", usage)
