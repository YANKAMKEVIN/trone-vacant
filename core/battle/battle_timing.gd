class_name BattleTiming
extends RefCounted
## Jugement offensif déterministe ; mêmes décisions et timings = mêmes dégâts.

const PATH: String = "res://data/battle/timing.json"
static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func text(key: String) -> String:
	return str(data().get("textes", {}).get(key, ""))


static func eligible(battle: Battle, action: BattleAction) -> bool:
	var actor := battle.find(action.actor)
	if actor == null or not actor.is_ally() or action.kind != "technique":
		return false
	var tech := battle.resolver.technique_for(actor, action.id)
	return tech.has("puissance") and not str(tech.get("cible", "")).begins_with("allie") \
		and str(tech.get("cible", "")) != "soi"


static func judge(pressed: bool, offset: float, scale: float = 1.0) -> String:
	if not pressed:
		return "rate"
	var error := absf(offset - float(data().get("latence_s", 0.03)))
	for grade in ["parfait", "bien"]:
		if error <= float(data().get("fenetres_s", {}).get(grade, 0.0)) * scale:
			return grade
	return "rate"


static func action_multiplier(battle: Battle, action: BattleAction) -> float:
	if action.timing.is_empty() or not eligible(battle, action):
		return 1.0
	var total := 0.0
	var grades := action.timing.split(",")
	for grade in grades:
		total += float(data().get("multiplicateurs", {}).get(grade, 1.0))
	return total / maxi(1, grades.size())


static func hits(tech: Dictionary) -> int:
	if tech.get("categorie", "") == "liee":
		return 1
	return clampi(int(tech.get("coups", 1)), 1, int(data().get("coups_max", 3)))
