class_name BattleMotions
extends RefCounted
## Choix du geste squelettique ; aucun effet sur les règles de dégâts ou les fenêtres de saisie.

const PATH := "res://data/battle/mouvements.json"
const PREFIX := "mouvement:"
static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func usage(id: String, weapon: String, gesture: String, beat: int = 0) -> String:
	return "%s%s:%s:%s:%d" % [PREFIX, id, weapon, gesture, beat]


static func is_motion(value: String) -> bool:
	return value.begins_with(PREFIX)


static func clip_name(value: String) -> String:
	return value.replace(":", "__")


static func recipe(value: String) -> Dictionary:
	if not is_motion(value):
		return {}
	var id := value.get_slice(":", 1)
	var weapon := value.get_slice(":", 2)
	var gesture := value.get_slice(":", 3)
	var beat := int(value.get_slice(":", 4))
	var entry: Dictionary = data().techniques.get(id, {})
	if entry.is_empty():
		return {}
	var sequence: Array = entry.profils
	var profile := String(sequence[posmod(beat, sequence.size())])
	if profile == "arme":
		profile = String(data().armes.get(weapon, {"estoc": "estoc_lance", "bond": "charge",
			"charge_longue": "charge", "tir": "lancer", "fantome": "couteau",
			"cri": "ordre", "soi": "garde"}.get(gesture, "poing")))
	profile = String(data().profils[profile].get("selon_arme", {}).get(weapon, profile))
	if gesture == "incantation" and String(data().profils[profile].geste) != "incantation":
		profile = String(entry.incantation)
	if value.get_slice(":", 5) == "retour":
		profile = String(data().profils[profile].get("retour", profile))
	var out: Dictionary = data().profils[profile].duplicate(true)
	out.merge({"profil": profile, "duree": float(entry.duree),
		"amplitude": float(entry.amplitude), "technique": id, "temps": beat,
		"miroir": bool(out.get("alterner_mains", false)) and posmod(beat, 2) == 1})
	return out


static func gesture(id: String, weapon: String, fallback: String, beat: int = 0) -> String:
	var spec := recipe(usage(id, weapon, fallback, beat))
	return String(spec.get("geste", fallback))


static func legacy(value: String) -> String:
	return String(recipe(value).get("base", "")) if is_motion(value) else value


static func impact(value: String, rig: String = "mixamo") -> float:
	var spec := recipe(value)
	if spec.is_empty():
		return -1.0
	var marker := float(data().natifs.get(rig, {}).get("impact", spec.impact))
	return marker * float(spec.duree)
