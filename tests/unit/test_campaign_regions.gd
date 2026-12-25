extends GutTest
## Les raccords du récit doivent rejoindre les régions livrées, pas seulement les départs debug.

const ENTRIES := [
	["ch2_fin", "source_region", "cour_novices"],
	["ch6_00_raccord", "lacs_region", "chenal_roseaux"],
	["ch7_00_raccord", "collines_region", "piste_scories"],
	["ch8_00_raccord", "foret_region", "lisiere"],
	["ch8_12_serment", "fleuve_region", "piste_limon"],
	["ch9_12_serment", "terres_region", "sentier_falaises"],
	["ch10_12_serment", "gue_region", "rive_est"],
]


func _travel(scene_id: String, flags: Dictionary) -> Dictionary:
	var runner := StoryRunner.new(StoryCatalog.shared().scene(scene_id), flags)
	var step := runner.start()
	for i in 200:
		if step.has("lieu"):
			return step
		if runner.finished: break
		step = runner.choose(0) if step.has("choix") else runner.advance()
	fail_test("aucun voyage dans " + scene_id)
	return {}


func test_each_new_chapter_enters_its_real_region() -> void:
	for entry: Array in ENTRIES:
		var flags := {}
		var step := _travel(str(entry[0]), flags)
		assert_eq(str(step.get("lieu", "")), str(entry[2]), "le récit garde son lieu logique")
		assert_eq(str(RegionStory.redirect(step, flags).lieu), str(entry[1]), str(entry[0]))
		assert_true(RoomLayout.load_place(str(entry[1])).data.has("region"))


func test_older_saves_already_in_a_chapter_are_not_migrated_on_load() -> void:
	for entry: Array in ENTRIES:
		var trip := {"lieu": str(entry[2]), "position": [0, 0]}
		assert_eq(RegionStory.redirect(trip, {"chapitre1.fini": true}), trip, str(entry[0]))


func test_rallying_opens_capital_exteriors_but_keeps_palace_interiors() -> void:
	var flags := {"region.gue": true}
	_travel("ch12_00_depart", flags)
	assert_true(flags.get("region.capitale", false), "les missions du chapitre 12 entrent dans la Capitale")
	assert_eq(str(RegionStory.redirect({"lieu": "jardins_fleuve", "position": [0, -9.6]}, flags).lieu), "capitale_region")
	for room in ["antichambre_trone", "salle_du_trone", "chambre_scellee", "couloir_sans_lune"]:
		var trip := {"lieu": room, "position": [0, 0]}
		assert_eq(RegionStory.redirect(trip, flags), trip)


func test_source_routes_wait_for_the_real_next_chapter() -> void:
	var flags := {"chapitre4.fini": true}
	var step := _travel("ch5_00_raccord", flags)
	var arrival := str(RegionStory.redirect(step, flags).lieu)
	for route in ["chapitre4_region"]:
		assert_eq(BotJourney.load_journey(route).legs.back().place, arrival, route)


func test_bot_boundaries_follow_the_same_redirect_as_the_story() -> void:
	for pair: Array in [["ch2_fin", "chapitre2"], ["ch8_12_serment", "chapitre8_bois"],
			["ch9_12_serment", "chapitre9"], ["ch10_12_serment", "chapitre10"]]:
		var flags := {}
		var step := _travel(str(pair[0]), flags)
		var arrival := RegionStory.redirect(step, flags)
		var last: BotRoute = BotJourney.load_journey(str(pair[1])).legs.back()
		assert_eq(last.place, str(arrival.lieu), str(pair[1]))


func test_late_recruitment_keeps_the_places_that_have_its_actual_scenes() -> void:
	var flags := Boot.debug_state("chapitre12_capitale").flags
	for story: Dictionary in RegionStory.all(): flags[str(story.drapeau)] = true
	for destination in ["cercle", "paratonnerres", "lisiere"]:
		var step := Journey.travel_step(destination)
		assert_false(step.is_empty(), destination)
		assert_eq(RegionStory.redirect(step, flags), step, destination + " conserve sa quête de retour")
		assert_true(StoryCatalog.triggers(str(step.lieu)).any(func(t: Dictionary) -> bool:
			return str(t.get("recit", "")).begins_with("ch12_")), destination)
	var capital := Journey.travel_step("faubourgs")
	assert_eq(str(RegionStory.redirect(capital, flags).lieu), "capitale_region", "la Capitale adaptée reste active")


func test_midwife_proof_stays_accessible_after_playing_the_lakes() -> void:
	var flags := Boot.debug_state("chapitre13_region").flags
	flags["region.lacs"] = true
	var trip := {"lieu": "mbanda", "position": [0, 20.4]}
	assert_eq(RegionStory.redirect(trip, flags), trip)
	assert_true(StoryCatalog.triggers("mbanda").any(func(t: Dictionary) -> bool:
		return str(t.get("recit", "")) == "ch13_01_preuve"))


func test_source_review_route_does_not_depend_on_the_dialogue_reading_speed() -> void:
	var data := DataFile.load_dict(StealthField.DIR + "source_region.json")
	var stealth := Stealth.from_data(data.passages[0])
	var leg: BotRoute = BotJourney.load_journey("chapitre3_region").legs[-2]
	var start: int = leg.waypoints.find(Vector2(-34.6, -22.4))
	assert_gte(start, 0)
	if start < 0: return
	var path := leg.waypoints.slice(start)
	assert_lt(path.back().distance_to(stealth.exit_at), stealth.exit_radius)
	for guard: Patrol in stealth.guards:
		var safe := true
		for phase in 40:
			for i in range(1, path.size()):
				for sample in 20:
					var at: Vector2 = path[i - 1].lerp(path[i], sample / 19.0)
					for drift in [Vector2.ZERO, Vector2(0.3, 0), Vector2(-0.3, 0), Vector2(0, 0.3), Vector2(0, -0.3)]:
						if guard.sees(at + drift, phase * guard.cycle() / 40.0): safe = false
		assert_true(safe, "le chemin de revue reste légal quelle que soit la phase de la ronde")


func test_legacy_rallying_does_not_switch_maps_beneath_its_quests() -> void:
	var flags := {}
	_travel("ch12_00_depart", flags)
	assert_false(flags.get("region.capitale", false))
	var trip := {"lieu": "faubourg_teinturiers", "position": [0, 17]}
	assert_eq(RegionStory.redirect(trip, flags), trip)
