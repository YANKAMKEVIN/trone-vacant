class_name ReactionFeedback
extends RefCounted
## Diagnostic d'un toucher, séparé du bonus de combat et de son journal déterministe.

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict("res://data/battle/ressenti.json")
	return _data


static func diagnose(result: String, pressed: String, offset: float, attack: bool,
		ground: bool = false) -> String:
	if pressed.is_empty():
		return "absent"
	if not attack and ((pressed == "saut") != ground):
		return "mauvaise_reaction"
	if result in ["parfait", "bien", "parade", "parade_parfaite", "esquive", "saut"]:
		return "reussi"
	var latency := float(BattleTiming.data().latence_s if attack else BattleDefense.data().latence_s)
	return "tot" if offset < latency else "tard"


static func text(key: String) -> String:
	return String(data().textes.get(key, ""))


static func word(judged: Dictionary) -> String:
	return text(String(judged.get("diagnostic", "absent")))
