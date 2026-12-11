extends GutTest
## Le chapitre 12 (dossier 11, rallier), lot 1 : le camp de l'Aube se charge sous le climat du
## gué avec ses bannières levées, la table de la carte ouvre l'écran des destinations et PARTIR
## envoie l'équipe au sanctuaire ; le menu du royaume lit la même carte sans PARTIR ; les
## départs directs posent l'équipe commune.


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _camp_state() -> GameState:
	return GameState.from_dict(DataFile.load_dict("res://data/debug_start/chapitre12_camp.json"))


func _place(state: GameState) -> Place:
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func test_camp_is_at_the_ford_with_its_banners() -> void:
	var state := _camp_state()
	state.flags["serment.collines_de_fer"] = "jure"
	var place := await _place(state)
	assert_eq(str(place.climate.get("region", "")), "gue_et_camp")
	assert_eq(str(Journey.map_data().lieux.get("camp_aube", "")), "gue_et_camp")
	assert_not_null(place.banners)
	assert_true(place.banners.planted.has("aube"))
	assert_true(place.banners.planted.has("collines_de_fer"))
	assert_true(place.banners.planted.has("nafi"), "Nafi est dans l'équipe")
	assert_false(place.banners.planted.has("tamo"), "Tamo pas encore rallié")
	assert_eq(place.layout.validate(), [] as Array[String])
	place.free()


func test_map_table_travels_to_the_source() -> void:
	var state := _camp_state()
	state.position = Vector3(0, 0, -5.6)
	var place := await _place(state)
	var travelled: Array[Dictionary] = []
	place.travel_requested.connect(func(step: Dictionary) -> void: travelled.append(step))
	await wait_physics_frames(5)
	assert_eq(place.story.offered_id(), "table_carte")
	place.story.act()
	await wait_until(func() -> bool: return place.journey.is_open(), 2.0)
	var screen := place.journey.screen
	assert_true(screen.go.visible, "PARTIR à la table")
	assert_eq(screen.chosen, "source", "la quête ouverte d'abord")
	assert_true(screen.quest_rows.has("aya") and screen.quest_rows.has("mariam"))
	assert_false(place.journey.choose("camp_aube"), "on est déjà au camp")
	assert_true(place.journey.choose("source"))
	await wait_until(func() -> bool: return not travelled.is_empty(), 2.0)
	assert_eq(travelled[0].lieu, "portes_veilleuses")
	assert_false(place.story.is_playing(), "la scène de la table s'est finie")
	place.free()


func test_back_resumes_without_travel() -> void:
	var state := _camp_state()
	state.position = Vector3(0, 0, -5.6)
	var place := await _place(state)
	var travelled: Array[Dictionary] = []
	place.travel_requested.connect(func(step: Dictionary) -> void: travelled.append(step))
	await wait_physics_frames(5)
	place.story.act()
	await wait_until(func() -> bool: return place.journey.is_open(), 2.0)
	place.journey.screen.back.pressed.emit()
	await wait_physics_frames(5)
	assert_false(place.journey.is_open())
	assert_false(place.story.is_playing())
	assert_eq(travelled.size(), 0)
	place.free()


func test_menu_map_reads_without_travel() -> void:
	var state := _camp_state()
	var screen := JourneyScreen.create(state, false)
	add_child_autofree(screen)
	await wait_physics_frames(2)
	assert_false(screen.go.visible, "le menu lit la carte, il ne fait pas voyager")
	assert_false(screen.can_go("source"))
	assert_eq(screen.map.marks.size(), Journey.destinations(state.flags).size(), "une borne par destination")
	var before := JourneyScreen.create(GameState.new(), true)
	add_child_autofree(before)
	await wait_physics_frames(2)
	assert_false(before.go.visible, "avant le chapitre 12, pas de voyage")
	assert_eq(before.map.marks.size(), 0)


func test_debug_starts_hold_the_common_team() -> void:
	for start in ["chapitre12", "chapitre12_camp"]:
		var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/%s.json" % start))
		assert_eq(state.party.chief, "kame", start)
		assert_true(state.party.active.has("sika"), start)
		assert_eq(state.parties.size(), 0, "%s : une seule équipe" % start)
		assert_true(bool(state.flags.get("equipe.commune", false)), start)
		assert_true(bool(state.flags.get("alma.nommee", false)), start)


func test_ford_leads_to_the_camp_after_the_night() -> void:
	var triggers: Array = DataFile.load_dict("res://data/recit/declencheurs/gue_deux_rives.json").declencheurs
	var leave: Dictionary = triggers.filter(func(t: Dictionary) -> bool: return t.id == "vers_camp")[0]
	assert_true(StoryScene.holds(str(leave.si), {"chapitre11.fini": true}))
	assert_false(StoryScene.holds(str(leave.si), {"chapitre11.fini": true, "ch12.etape": "camp"}))
	var scene := DataFile.load_dict("res://data/recit/scenes/%s.json" % leave.recit)
	assert_eq(scene.etapes.back().lieu, "camp_aube")
