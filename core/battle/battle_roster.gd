class_name BattleRoster
extends RefCounted
## Pose les combattants d'une rencontre sur le terrain ([method Battle.create]) : l'équipe (niveaux,
## armes, postures) puis les ennemis (rang, renforts, lettres des doublons).


## Pose l'équipe puis les ennemis de [param data] (une rencontre) dans [member Battle.fighters].
static func spawn(battle: Battle, data: Dictionary) -> void:
	var counts := {}
	for entry: Dictionary in data.get("ennemis", []):
		counts[entry["id"]] = int(counts.get(entry["id"], 0)) + 1
	var seen := {}
	var slot := 0
	for entry: Dictionary in data.get("equipe", []):
		var level := int(battle.levels.get(entry["id"], entry.get("niveau", data.get("niveau_equipe", 0))))
		var c := Combatant.from_profile(entry["id"], battle.catalog.fighters.get(entry["id"], {}),
			Combatant.ALLY, slot, level)
		c.active = slot < 4
		c.weapon = String(entry.get("arme", c.weapon))
		if not c.weapon.is_empty() and not c.weapon in c.weapons:
			c.weapons.append(c.weapon)  # arme prêtée pour ce combat (la torche de l'épreuve)
		c.posture = String(entry.get("posture", c.postures[0] if not c.postures.is_empty() else ""))
		c.imprint = String(entry.get("impregnation", ""))
		_add(battle, c)
		slot += 1
	slot = 0
	for entry: Dictionary in data.get("ennemis", []):
		var id: String = entry["id"]
		var c := Combatant.from_profile(id, battle.catalog.fighters.get(id, {}), Combatant.ENEMY, slot)
		c.row = String(entry.get("rang", "avant"))
		if bool(entry.get("inabattable", false)):
			c.min_hp = maxi(c.min_hp, 1)
		c.active = not bool(entry.get("renfort", false))
		if int(counts[id]) > 1:
			seen[id] = int(seen.get(id, 0)) + 1
			c.uid = "%s#%d" % [id, seen[id]]
			c.display_name += " " + "ABCD"[int(seen[id]) - 1]
		_add(battle, c)
		slot += 1


static func _add(battle: Battle, c: Combatant) -> void:
	c.energy = int(battle.catalog.rule("energie.depart", 40))
	battle.fighters.append(c)
