extends GutTest
## Le héros joué (dossier 02) : Kamé, puis Sika dans ses chapitres. Chaque héros garde son
## équipe, son sac et ses Cauris (sauvegarde v6) ; ses voies s'ouvrent par des fragments.


func _kame_game() -> GameState:
	var state := GameState.new()
	state.flags = {"prologue.fini": true, "chapitre1.fini": true}
	state.party.add_member("tidiane")
	state.party.add_item("tonique", 2)
	state.party.add_cauris(140)
	state.party.set_member_value("kame", "xp", 1_080)
	return state


func test_kame_is_the_hero_without_a_flag() -> void:
	assert_eq(HeroSwitch.wanted({}), "kame")
	assert_eq(HeroSwitch.wanted({"heros": "inconnu"}), "kame", "un héros inconnu reste Kamé")
	assert_eq(HeroSwitch.wanted({"heros": "sika"}), "sika")
	var state := GameState.new()
	assert_false(HeroSwitch.sync(state), "une partie neuve suit déjà Kamé")
	assert_eq(state.party.chief, "kame")


func test_sika_starts_with_her_own_party() -> void:
	var state := _kame_game()
	state.flags["heros"] = "sika"
	assert_true(HeroSwitch.sync(state))
	assert_eq(state.party.chief, "sika")
	assert_eq(state.party.active, ["sika"] as Array[String])
	assert_eq(state.party.member_value("sika", "arme"), "baton")
	assert_eq(state.party.count("baume"), 2)
	assert_eq(state.party.count("tonique"), 0, "le sac de Kamé reste à Kamé")
	assert_eq(state.party.cauris, 0)
	assert_false(HeroSwitch.sync(state), "une seconde fois ne change rien")


func test_kame_finds_his_party_back() -> void:
	var state := _kame_game()
	var before := state.party.to_dict()
	state.flags["heros"] = "sika"
	HeroSwitch.sync(state)
	state.party.add_member("ndeye")
	state.party.add_cauris(12)
	state.flags["heros"] = "kame"
	assert_true(HeroSwitch.sync(state))
	assert_eq(state.party.to_dict(), before, "équipe, sac, Cauris et expérience de Kamé intacts")
	state.flags["heros"] = "sika"
	HeroSwitch.sync(state)
	assert_true(state.party.has_member("ndeye"), "Sika retrouve aussi la sienne")
	assert_eq(state.party.cauris, 12)


func test_the_hero_stays_in_the_active_team() -> void:
	var state := _kame_game()
	state.flags["heros"] = "sika"
	HeroSwitch.sync(state)
	for id in ["ndeye", "tano", "ahou", "x"]:
		state.party.add_member(id)
	assert_false(state.party.demote("sika"), "Sika ne quitte jamais l'équipe active")
	assert_false(state.party.swap("sika", "x"))
	assert_true(state.party.demote("ndeye"))


func test_parties_survive_a_save_round_trip() -> void:
	var state := _kame_game()
	state.flags["heros"] = "sika"
	HeroSwitch.sync(state)
	state.party.add_member("ndeye")
	var copy := GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	assert_eq(copy.party.chief, "sika")
	assert_eq(copy.party.to_dict(), state.party.to_dict())
	assert_eq(copy.parties.keys(), ["kame"])
	assert_eq(int(copy.parties["kame"]["cauris"]), 140)
	assert_false(HeroSwitch.sync(copy), "la partie relue suit déjà son héros")


func test_garbage_parties_are_dropped() -> void:
	var copy := GameState.from_dict({"party": {"actifs": ["kame"]}, "equipes": {"sika": 3, "": {}, "kame": {"actifs": ["x"]}}})
	assert_eq(copy.parties, {}, "rien d'illisible, et jamais l'équipe du héros joué")


func test_v5_to_v6_gives_the_party_to_kame() -> void:
	var migrated := SaveMigrations.new().step(5, {"party": {"actifs": ["kame", "alma"]}, "place": "x"})
	assert_eq(migrated.party.chef, "kame")
	assert_eq(migrated.equipes, {})
	assert_eq(SaveMigrations.new().step(5, {"place": "x"}).equipes, {}, "sans équipe")


func test_each_hero_has_a_model_and_a_menu_plate() -> void:
	for id: String in HeroSwitch.heroes():
		var loco := Locomotion.load_hero(id)
		assert_true(ResourceLoader.exists(str(loco.data.get("model", ""))), id)
		assert_gt(loco.natural_speed("walk"), 0.5, id)
		assert_gt(loco.natural_speed("run"), loco.natural_speed("walk"), id)
	var state := _kame_game()
	state.flags["heros"] = "sika"
	HeroSwitch.sync(state)
	var menu := KingdomMenuModel.build(state, "La Cour des novices", {})
	assert_eq(menu.hero["nom"], "Sika")
	assert_false(str(menu.hero).contains("Alma"), "jamais « Alma » avant le chapitre 11")
	assert_false(str(menu.hero).contains("Aube"), "Sika ignore d'où elle vient")
