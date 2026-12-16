extends GutTest
## Mise en scène des techniques (`mises_en_scene.json`, [BattleStaging]) : chaque technique a
## un plan complet et valide, les familles se distinguent, les liées ont leur cinématique.

var staging: BattleStaging
var catalog: BattleCatalog


func before_all() -> void:
	staging = BattleStaging.shared()
	catalog = BattleCatalog.shared()


func _sounds() -> Array:
	return (DataFile.load_dict("res://data/audio/audio.json").get("sons", {}) as Dictionary).keys()


func _vibrations() -> Array:
	var v: Dictionary = DataFile.load_dict("res://data/ui/tokens.json").get("vibrations", {})
	return v.keys().filter(func(k: String) -> bool: return not k.begins_with("_"))


func test_every_reference_is_known() -> void:
	var problems := staging.problems(catalog.techniques, _sounds(), _vibrations())
	assert_eq(problems, [] as Array[String], "\n".join(problems))


func test_every_technique_has_a_complete_plan() -> void:
	var base: Dictionary = staging.data["base"]
	for id: String in catalog.techniques:
		var plan := staging.plan_for(id, catalog.techniques[id])
		for key: String in base:
			assert_true(plan.has(key), "%s : %s" % [id, key])
		assert_true(Color.html_is_valid(String(plan["couleur"])), "%s : couleur" % id)


func test_families_tell_the_techniques_apart() -> void:
	var family := func(id: String, weapon: String = "") -> String:
		return String(staging.plan_for(id, catalog.technique(id), weapon)["famille"])
	assert_eq(family.call("frapper_lance"), "lance")
	assert_eq(family.call("frapper_sabre"), "sabre")
	assert_eq(family.call("frapper_masse"), "masse")
	assert_eq(family.call("soin"), "soin")
	assert_eq(family.call("foudre"), "foudre")
	assert_eq(family.call("rempart"), "rempart")
	assert_eq(family.call("voile"), "voile")
	assert_eq(family.call("lien"), "lien")
	assert_eq(family.call("vision"), "vision")
	assert_eq(family.call("morsure"), "griffes")
	assert_eq(family.call("garde_lointaine"), "large")
	assert_eq(family.call("lance_d_orage"), "liee")


func test_plain_strike_takes_the_fighters_weapon() -> void:
	var tech := {"categorie": "frapper", "cible": "ennemi"}
	assert_eq(staging.family_of("frapper_x", tech, "sabre"), "sabre")
	assert_eq(staging.family_of("frapper_x", tech, "masse"), "masse")
	assert_eq(staging.family_of("frapper_x", tech, ""), "coup")


func test_imprint_tints_strikes_only() -> void:
	var fire := staging.plan_for("frapper_lance", catalog.technique("frapper_lance"), "", "feu")
	assert_true("flammes" in fire["impact"], "le feu de Kamé enflamme ses coups")
	assert_eq(fire["son_impact"], "feu")
	var heal := staging.plan_for("soin", catalog.technique("soin"), "", "feu")
	assert_false("flammes" in heal["impact"], "une voie n'est pas teintée")


func test_multi_hit_techniques_show_each_hit() -> void:
	assert_eq(int(staging.plan_for("danse_des_lames", catalog.technique("danse_des_lames"))["coups"]),
		int(catalog.technique("danse_des_lames").get("coups", 4)))


func test_linked_attacks_have_a_short_scene_with_an_impact() -> void:
	var linked := 0
	for id: String in catalog.techniques:
		if String(catalog.techniques[id].get("categorie", "")) != "liee":
			continue
		linked += 1
		var plan := staging.plan_for(id, catalog.techniques[id])
		assert_true(plan.has("temps"), id)
		assert_lte(BattleStaging.scene_length(staging.linked(id)), 2.0, "%s : 2 s au plus" % id)
		var impacts := (plan["temps"] as Array).filter(func(b: Dictionary) -> bool: return b.get("impact", false))
		assert_eq(impacts.size(), 1, "%s : un seul impact" % id)
	assert_gte(linked, 9, "au moins les neuf attaques liées du dossier")


func test_a_new_linked_attack_plays_the_model_scene() -> void:
	var plan := staging.plan_for("liee_future", {"categorie": "liee", "cible": "ennemis"})
	assert_eq(plan["famille"], "liee")
	assert_eq(plan["temps"], staging.linked("modele")["temps"])


func test_unknown_references_are_reported() -> void:
	var broken := BattleStaging.new({
		"base": {"geste": "melee", "impact": ["eclat"], "camera": "large"},
		"familles": {"x": {"geste": "voler", "impact": ["arc_en_ciel"], "son_impact": "boum"}},
		"regles": [{"si": {}, "famille": "x"}],
		"liees": {"l": {"temps": [{"a": 3.0, "qui": "acteur"}]}},
	})
	var problems := broken.problems({"t": {"categorie": "liee"}}, ["elan"], [])
	var text := "\n".join(problems)
	for needle in ["voler", "arc_en_ciel", "boum", "liée inconnue : l"]:
		assert_true(needle in text, needle)


func test_graphics_tiers_scale_the_effects() -> void:
	assert_gt(float(staging.load_for("haut")["particules"]), float(staging.load_for("bas")["particules"]))
	assert_false(bool(staging.load_for("bas")["lumieres"]), "pas de lumière d'impact au niveau bas")
	assert_false(staging.load_for("inconnu").is_empty())


func test_camera_shot_stays_on_the_wide_shot_side() -> void:
	var cam := Camera3D.new()
	cam.transform = Transform3D(Basis(), Vector3(0, 4.4, 8.6))
	var bc := BattleCamera.new(cam, staging)
	var xf := bc.frame(staging.camera_shot("epaule"), Vector3(2.1, 1.0, 1.4), Vector3(-2.1, 0, 1.2))
	assert_gt(xf.origin.z, 1.4, "la caméra reste devant le terrain, du côté du plan large")
	assert_gt(xf.origin.y, 0.5, "au-dessus du sol")
	var toward := -xf.basis.z
	assert_gt(toward.dot((Vector3(2.1, 1.9, 1.4) - xf.origin).normalized()), 0.8, "regarde la cible")
	cam.free()


## Un plan de caméra de combat ne finit plus dans une colonne ou derrière un brasero (QA 3D :
## fût plein cadre dans le palais) : il passe par le dégagement du lieu.
func test_camera_shot_goes_through_the_wall_clearing() -> void:
	var cam := Camera3D.new()
	var bc := BattleCamera.new(cam, staging)
	var xf := Transform3D(Basis(), Vector3(1, 2, 3))
	assert_eq(bc.cleared(xf, Vector3.ZERO).origin, xf.origin, "sans dégagement, le plan reste tel quel")
	bc.clear = func(plan: Transform3D, subject: Vector3) -> Transform3D:
		return Transform3D(plan.basis, subject + Vector3(0, 0, 2))
	assert_eq(bc.cleared(xf, Vector3(5, 0, 0)).origin, Vector3(5, 0.9, 2), "le plan est ramené devant l'obstacle")
	cam.free()
