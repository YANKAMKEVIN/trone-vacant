extends RefCounted
## Un acteur de prise nommé `@drapeau|autre_drapeau` est le personnage que le premier de ces
## drapeaux désigne (l'être cher du siège, `fin.etre_cher` : il change d'une partie à l'autre).
## Sans drapeau posé, l'acteur est retiré de la prise, avec ses réglages.

const SECTIONS := ["acteurs", "pieds_au_sol", "vitesses_marche", "allures", "temoins"]


static func resolve(spec: Dictionary, flags: Dictionary, place: Place = null) -> void:
	# Variante de jeu seulement : les choix et drapeaux narratifs ne sont jamais modifiés.
	for variant: Dictionary in spec.get("variantes", []):
		if StoryScene.holds(str(variant.get("si", "")), flags):
			spec.merge(variant.get("jeu", {}), true)
			break
	for section: String in SECTIONS:
		if not spec.get(section) is Dictionary: continue
		var table: Dictionary = spec[section]
		for key: String in table.keys():
			if not key.begins_with("@"): continue
			var value: Variant = table[key]
			table.erase(key)
			var who := named(key, flags)
			if not who.is_empty(): table[who] = value
	# Une main posée sur cet acteur le suit sous son vrai nom ; sans lui, le contact tombe.
	for section: String in ["contacts", "contacts_heros"]:
		if not spec.get(section) is Dictionary: continue
		for hands: Dictionary in (spec[section] as Dictionary).values():
			for side: String in hands.keys():
				var target := str((hands[side] as Dictionary).get("acteur", ""))
				if not target.begins_with("@"): continue
				if named(target, flags).is_empty(): hands.erase(side)
				else: hands[side]["acteur"] = named(target, flags)

	preload("res://game/story/performance_observers.gd").prepare(spec,place)
	preload("res://game/story/performance_witness_clearance.gd").prepare(spec,place)


static func named(key: String, flags: Dictionary) -> String:
	for flag: String in key.substr(1).split("|"):
		var who := str(flags.get(flag, ""))
		if not who.is_empty() and who != "false":
			if flag in ["fin.etre_cher", "fin.etre_cher_blesse"]:
				who = str(SiegeEnding.data().get("etre_cher", {}).get("alias", {}).get(who, who))
			return who
	return ""
