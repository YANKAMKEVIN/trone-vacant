extends GutTest
## Point 16 du programme combat : les gardes d'attente des duels adultes respirent et diffèrent.

const GUARDS := {
	"lance (Kamé)": "res://data/battle/duel_adulte_3d.json",
	"sabre (Kamé)": "res://data/battle/duel_sabre_3d.json",
	"masse (Kamé)": "res://data/battle/duel_masse_3d.json",
}
const ADVERSARY := "res://data/battle/garde_adversaire_3d.json"


func _guard(path: String) -> Dictionary:
	return DataFile.load_dict(path).garde


## Pose de départ : soit la garde elle-même, soit sa première clé.
func _start(spec: Dictionary) -> Dictionary:
	return spec.poses[0] if spec.has("poses") else spec


func test_every_guard_breathes_in_a_slow_loop() -> void:
	for name: String in GUARDS:
		var spec := _guard(GUARDS[name])
		assert_between(float(spec.duree_s), 2.5, 5.0, "%s : rythme de respiration" % name)
		var moves := float(spec.get("souffle_deg", 0)) > 0 or float(spec.get("main_souffle_m", 0)) > 0
		if spec.has("poses"):
			var middle: Dictionary = spec.poses[1]
			moves = middle.torse != spec.poses[0].torse or middle.main != spec.poses[0].main
			assert_eq(spec.poses[0].main, spec.poses[-1].main, "%s : boucle sans saut" % name)
		assert_true(moves, "%s : garde figée" % name)
	var other: Dictionary = DataFile.load_dict(ADVERSARY)
	assert_gt(float(other.souffle_deg), 0.0, "le garde adverse respire")
	assert_between(float(other.duree_s), 2.5, 5.0)


func test_each_weapon_and_character_holds_its_own_guard() -> void:
	var seen := {}
	var all := {"garde adverse": DataFile.load_dict(ADVERSARY)}
	for name: String in GUARDS:
		all[name] = _start(_guard(GUARDS[name]))
	for name: String in all:
		var spec: Dictionary = all[name]
		var key := "%s/%s" % [spec.main, spec.axe]
		assert_false(seen.has(key), "%s reprend la garde de %s" % [name, seen.get(key, "")])
		seen[key] = name
