class_name BestiaryBackfill
extends RefCounted
## Bestiaire d'une partie d'avant la v8, reconstitué depuis ses drapeaux : chaque groupe
## d'ennemis combattu laisse `issue.<groupe>` (et `combat.<groupe>` gagné) ; les groupes des lieux
## (`data/battle/placements/`) disent quelle rencontre ils lancent. Prudent : un même nom de
## groupe posé dans plusieurs lieux avec des ennemis différents ne compte que les ennemis communs
## à toutes ses rencontres ; les renforts ne comptent pas (rien ne dit qu'ils sont venus) ; une
## fuite vers la sortie ou une chaîne d'ennemis ne fait vaincre personne. Les faiblesses ne se
## devinent pas : elles reviendront au prochain combat.

const PLACEMENTS: String = "res://data/battle/placements"


static func from_flags(flags: Dictionary) -> BestiaryLog:
	var log := BestiaryLog.new()
	var groups := group_encounters()
	var encounters: Dictionary = BattleCatalog.shared().encounters
	for group: String in groups:
		var outcome := str(flags.get("issue." + group, ""))
		if outcome.is_empty() and flags.get("combat." + group, false) == true:
			outcome = "victoire"
		if outcome.is_empty():
			continue
		var counts := _common_enemies(groups[group], encounters)
		var won := outcome == "victoire" and _plain(groups[group], encounters)
		for id: String in counts:
			var fact: Dictionary = log.fights.get(id, {"vus": 0, "vaincus": 0, "faiblesses": [] as Array[String]})
			fact.vus = int(fact.vus) + 1
			if won:
				fact.vaincus = int(fact.vaincus) + int(counts[id])
			log.fights[id] = fact
	return log


## Groupe → rencontres qu'il peut lancer, sur tous les lieux.
static func group_encounters() -> Dictionary:
	var out := {}
	for file in DirAccess.get_files_at(PLACEMENTS):
		if not file.ends_with(".json"):
			continue
		for entry: Variant in DataFile.load_dict(PLACEMENTS + "/" + file).get("rencontres", []):
			if not entry is Dictionary:
				continue
			var group := str(entry.get("id", ""))
			var encounter := str(entry.get("rencontre", ""))
			if group.is_empty() or encounter.is_empty():
				continue
			var list: Array = out.get(group, [])
			if not list.has(encounter):
				list.append(encounter)
			out[group] = list
	return out


## Profils présents d'emblée dans chacune des rencontres [param ids] (nombre le plus petit).
static func _common_enemies(ids: Array, encounters: Dictionary) -> Dictionary:
	var common := {}
	var first := true
	for encounter: Variant in ids:
		var counts := {}
		for e: Variant in (encounters.get(str(encounter), {}) as Dictionary).get("ennemis", []):
			if e is Dictionary and not bool(e.get("renfort", false)):
				counts[str(e.get("id", ""))] = int(counts.get(str(e.get("id", "")), 0)) + 1
		if first:
			common = counts
			first = false
			continue
		for id: String in common.keys():
			if counts.has(id):
				common[id] = mini(int(common[id]), int(counts[id]))
			else:
				common.erase(id)
	common.erase("")
	return common


## Vrai si aucune des rencontres ne se gagne autrement qu'en abattant (ou en tenant) l'ennemi.
static func _plain(ids: Array, encounters: Dictionary) -> bool:
	for encounter: Variant in ids:
		var data: Dictionary = encounters.get(str(encounter), {})
		if data.has("fuir") or data.has("victoire_si_tombent"):
			return false
	return true
