extends GutTest
## Bug des régions : un déclencheur `pnj` pose déjà un corps ; avec la même personne ajoutée à côté, on voyait deux Bintou.

const NEAR: float = 3.2


func test_no_talk_trigger_doubles_a_placed_character() -> void:
	var seen := 0
	for file in DirAccess.get_files_at("res://data/recit/declencheurs"):
		if not file.ends_with("_region.json"):
			continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/recit/declencheurs/" + file))
		for trigger: Dictionary in data.declencheurs:
			var npc: Variant = trigger.get("pnj", false)
			if not (npc is String or npc == true):
				continue
			seen += 1
			var who := str(npc) if npc is String else str(trigger.id)
			var at := Vector2(trigger.position[0], trigger.position[1])
			for actor: Dictionary in data.get("acteurs", []):
				if str(actor.personnage) == who and at.distance_to(Vector2(actor.position[0], actor.position[1])) < NEAR:
					for flags in _cases(str(trigger.get("si", ""))):
						assert_false(StoryScene.holds(str(actor.get("si", "")), flags),
							"%s : %s montré deux fois (%s, %s)" % [file, who, trigger.id, actor.id])
	assert_gt(seen, 0)


## Drapeaux les plus simples qui tiennent chaque cas de [param rule].
func _cases(rule: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for case in rule.split("|"):
		var flags := {}
		for word in case.split("&"):
			var part := word.strip_edges()
			if part.is_empty() or part.begins_with("!"):
				continue
			var bits := part.split("=")
			flags[bits[0]] = bits[1] if bits.size() > 1 else true
		out.append(flags)
	return out
