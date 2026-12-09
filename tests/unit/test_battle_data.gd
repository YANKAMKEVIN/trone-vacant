extends GutTest
## Cohérence des données de combat : toute référence pointe vers une entrée qui existe.

var catalog: BattleCatalog


func before_all() -> void:
	catalog = BattleCatalog.shared()


func test_fighters_reference_known_techniques_weapons_and_postures() -> void:
	for id: String in catalog.fighters:
		var f: Dictionary = catalog.fighters[id]
		for key in ["pv", "force", "esprit", "defense", "volonte", "vitesse"]:
			assert_gt(float((f["stats"] as Dictionary).get(key, 0)), 0.0, "%s : %s" % [id, key])
		for t: String in f.get("techniques", []):
			assert_false(catalog.technique(t).is_empty(), "%s : technique %s" % [id, t])
		for w: String in f.get("armes", []):
			assert_false(catalog.technique("frapper_" + w).is_empty(), "%s : FRAPPER %s" % [id, w])
		for p: String in f.get("postures", []):
			assert_true(catalog.postures.has(p), "%s : posture %s" % [id, p])
		for i: String in f.get("impregnations", []):
			assert_true(catalog.imprints.has(i), "%s : imprégnation %s" % [id, i])
		if f.get("armes", []).is_empty():
			assert_false(catalog.technique(String(f.get("frapper", ""))).is_empty(), id)


func test_techniques_are_complete() -> void:
	var weights: Dictionary = catalog.rules["poids"]
	for id: String in catalog.techniques:
		var t: Dictionary = catalog.techniques[id]
		assert_true(weights.has(t.get("poids", "")), "%s : poids" % id)
		assert_true(String(t.get("nom", "")).length() > 0, "%s : nom" % id)
		for e: Dictionary in t.get("effets", []):
			assert_true(catalog.effects.has(e["id"]), "%s : effet %s" % [id, e["id"]])
		if t.has("arme"):
			assert_true(String(t.get("description", "")).length() > 0, "%s : description" % id)


func test_effects_last_three_turns_at_most() -> void:
	for id: String in catalog.effects:
		assert_between(int(catalog.effects[id].get("duree", 0)), 0, 3, id)
		assert_true(String(catalog.effects[id].get("nom", "")).length() > 0, "%s : un mot" % id)


func test_encounters_respect_four_per_side() -> void:
	for id: String in catalog.encounters:
		var e: Dictionary = catalog.encounters[id]
		assert_between((e["ennemis"] as Array).size(), 1, 4, "%s : règle 8" % id)
		for f: Dictionary in e["ennemis"] + e["equipe"]:
			assert_true(catalog.fighters.has(f["id"]), "%s : %s" % [id, f["id"]])
		for item: String in e.get("objets", {}):
			assert_true(catalog.items.has(item), "%s : objet %s" % [id, item])
