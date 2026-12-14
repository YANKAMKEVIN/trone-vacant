extends GutTest
## Sauvegardes témoins : chaque version du format, écrite par une build d'alors, doit rester
## lisible par la build courante (règle de [SaveMigrations]).

const DIR := "res://tests/fixtures/save/"


func _fixtures() -> Array[String]:
	var names: Array[String] = []
	for file in DirAccess.get_files_at(DIR):
		if file.begins_with("v") and file.ends_with(".json"):
			names.append(file)
	return names


func test_every_version_has_a_fixture() -> void:
	var names := _fixtures()
	for version in range(1, SaveMigrations.CURRENT + 1):
		assert_has(names, "v%d.json" % version, "témoin de la v%d" % version)


func test_every_older_version_has_a_migration_step() -> void:
	var migrations := SaveMigrations.new()
	if SaveMigrations.CURRENT == 1:
		pass_test("v1 : aucune migration encore")
	for version in range(1, SaveMigrations.CURRENT):
		assert_true(migrations.has_step(version), "étape v%d → v%d" % [version, version + 1])


func test_every_fixture_loads_with_this_build() -> void:
	for name in _fixtures():
		var system := SaveSystem.new(DIR + name)
		var payload := system.read()
		assert_eq(system.last_status, OK, "%s : %s" % [name, system.last_error])
		var state := GameState.from_dict(payload)
		assert_eq(state.place, "salle_du_trone", name)
		assert_true(state.play_time > 0.0, name)


func test_v1_gets_the_starting_party() -> void:
	var system := SaveSystem.new(DIR + "v1.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 1)
	var expected := PartyState.defaults()
	expected.set_member_value("kame", "xp", Progression.shared().xp_for(3))
	assert_eq(state.party.to_dict(), expected.to_dict(), "et l'expérience du niveau 3 (v4)")
	assert_eq(state.flags.get("salle_du_trone.trone_approche"), true, "le reste ne change pas")
	assert_almost_eq(state.position.z, -7.3, 0.001)


func test_v2_keeps_party_bag_and_cauris() -> void:
	var system := SaveSystem.new(DIR + "v2.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 2)
	assert_eq(state.party.active, ["kame", "alma", "fatou"] as Array[String])
	assert_eq(state.party.member_value("kame", "pv"), 87)
	assert_eq(state.party.member_value("kame", "impregnation"), "foudre")
	assert_eq(state.party.count("sel_de_reveil"), 2)
	assert_eq(state.party.cauris, 140)


func test_migration_step_does_not_touch_an_existing_party() -> void:
	var migrated := SaveMigrations.new().step(1, {"party": {"cauris": 5}, "place": "x"})
	assert_eq(migrated.get("party"), {"cauris": 5})
	assert_eq(migrated.get("place"), "x")


func test_v2_gets_the_place_moment() -> void:
	var system := SaveSystem.new(DIR + "v2.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 2)
	assert_eq(state.moment, "", "le lieu garde son moment, comme avant")
	assert_eq(state.party.cauris, 140, "le reste ne change pas")


func test_v3_keeps_the_moment_and_the_climate_flags() -> void:
	var system := SaveSystem.new(DIR + "v3.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 3)
	assert_eq(state.moment, "soir")
	var cat := ClimateCatalog.shared()
	var kossa := ClimateResolver.resolve(cat, "source", "kossa", "jour", 4, state.flags)
	assert_eq(kossa.etat, "", "la digue réparée reste réparée après relecture")
	var lacs := ClimateResolver.resolve(cat, "lacs_de_brume", "rizieres", "jour", 6, state.flags)
	assert_eq(lacs.etat, "brume", "les puits rallumés soufflent toujours la brume")


func test_v2_to_v3_does_not_touch_an_existing_moment() -> void:
	var migrated := SaveMigrations.new().step(2, {"moment": "nuit", "place": "x"})
	assert_eq(migrated.get("moment"), "nuit")
	assert_eq(SaveMigrations.new().step(2, {"moment": 4}).get("moment"), "")


func test_v3_gets_the_experience_of_each_profile_level() -> void:
	var system := SaveSystem.new(DIR + "v3.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 3)
	var progress := PartyProgress.new()
	for id in ["kame", "alma", "fatou"]:
		assert_eq(state.party.member_value(id, "xp"), Progression.shared().xp_for(3), id)
		assert_eq(progress.level(state.party, id), 3, id)
	assert_eq(state.party.member_value("kame", "pv"), 87, "le reste ne change pas")


func test_v4_keeps_the_experience() -> void:
	var system := SaveSystem.new(DIR + "v4.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 4)
	assert_eq(PartyProgress.new().level(state.party, "kame"), 5)
	assert_eq(state.party.member_value("kame", "xp"), 520)


func test_v3_to_v4_does_not_touch_an_existing_experience() -> void:
	var migrated := SaveMigrations.new().step(3, {"party": {"actifs": ["kame"],
		"membres": {"kame": {"xp": 999}}}})
	assert_eq(migrated.party.membres.kame.xp, 999)
	assert_eq(SaveMigrations.new().step(3, {"place": "x"}), {"place": "x"}, "sans équipe")


func test_v4_gets_an_empty_harvest_and_no_forged_weapon() -> void:
	var system := SaveSystem.new(DIR + "v4.json")
	var state := GameState.from_dict(system.read())
	assert_eq(state.harvested, {}, "rien n'a encore été pris")
	assert_eq(state.party.ranks("kame"), {}, "aucune arme forgée")
	assert_eq(state.party.member_value("kame", "xp"), 520, "le reste ne change pas")


func test_v5_keeps_the_harvest_and_the_forge_ranks() -> void:
	var system := SaveSystem.new(DIR + "v5.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 5)
	assert_eq(state.harvested.get("foret_brumes"), ["resine_1", "herbes_1"] as Array[String])
	assert_true(Harvest.is_taken(state, "ecole_monts", "herbes_1"))
	assert_eq(state.party.ranks("kame"), {"lance": 1})
	assert_eq(state.party.count("torche_resine"), 1)
	assert_eq(state.party.count("resine_pin"), 2)


func test_v4_to_v5_does_not_touch_an_existing_harvest() -> void:
	var migrated := SaveMigrations.new().step(4, {"recolte": {"a": ["b"]}, "place": "x"})
	assert_eq(migrated.recolte, {"a": ["b"]})
	assert_eq(SaveMigrations.new().step(4, {"recolte": 3}).recolte, {}, "une valeur fausse est remplacée")


func test_v6_keeps_one_party_per_hero() -> void:
	var system := SaveSystem.new(DIR + "v6.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 6)
	assert_eq(state.party.chief, "sika")
	assert_eq(state.party.active, ["sika", "ndeye"] as Array[String])
	assert_eq(state.party.member_value("sika", "pv"), 120)
	assert_eq(state.party.cauris, 7)
	assert_false(HeroSwitch.sync(state), "la partie suit déjà Sika")
	state.flags["heros"] = "kame"
	HeroSwitch.sync(state)
	assert_eq(state.party.active, ["kame", "alma", "fatou"] as Array[String], "Kamé retrouve la sienne")
	assert_eq(state.party.ranks("kame"), {"lance": 1})
	assert_eq(state.party.cauris, 140)


func test_v7_keeps_mastery_crans() -> void:
	var system := SaveSystem.new(DIR + "v7.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 7)
	state.flags["heros"] = "kame"
	HeroSwitch.sync(state)
	assert_eq(state.party.mastery("kame"), ["lance_1", "lance_2"] as Array[String])
	assert_eq(state.party.mastery("alma"), [] as Array[String])
	assert_eq(Mastery.shared().spent(state.party, "kame"), 3)


func test_v7_gets_an_empty_bestiary_from_its_flags() -> void:
	var system := SaveSystem.new(DIR + "v7.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 7)
	assert_true(state.bestiary.fights.is_empty(), "aucun combat gagné dans ses drapeaux")
	assert_true(state.bestiary.fauna.is_empty())


func test_v8_keeps_the_bestiary() -> void:
	var system := SaveSystem.new(DIR + "v8.json")
	var state := GameState.from_dict(system.read())
	assert_eq(system.read_version, 8)
	assert_eq(state.bestiary.beaten("loup_gris"), 2)
	assert_eq(state.bestiary.weaknesses(), {"loup_gris": ["feu"]})
	assert_eq(state.bestiary.seen("eclaireur_lance"), 1)
	assert_true(state.bestiary.fauna.has("aigle"))
