extends GutTest
## Le chapitre 14 (dossier 11, sections 6.1 à 6.3 : le conseil, la plaine, la brèche) : ses trois
## lieux (la plaine du siège, la brèche sud, la porte du fleuve) se chargent dans la capitale,
## tiennent le budget de chaque niveau, ne posent rien de solide sur un point de passage ni sur
## une place de combat ; les scènes s'enchaînent du camp à la grande cour ; les départs directs
## posent l'équipe commune au niveau 51.

const PLACES: Array[String] = ["plaine_siege", "breche_sud", "porte_fleuve"]
const BOT_PATH := "res://data/bot/chapitre14.json"
const STARTS: Array[String] = ["chapitre14", "chapitre14_couronnement", "chapitre14_exil", "chapitre14_breche"]


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = RoomLayout.load_place(place_id).spawn
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


## Les arrivées des voyages vers [param id] (dernière étape « lieu » des scènes du chapitre).
func _arrivals(id: String) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for scene_id in ["ch14_01_conseil", "ch14_02_plaine", "ch14_03_breche", "ch14_04_porte"]:
		for step: Dictionary in DataFile.load_dict("res://data/recit/scenes/%s.json" % scene_id).etapes:
			if str(step.get("lieu", "")) == id:
				out.append(PlaceChecks.xz(step.position))
	return out


func test_places_are_in_the_capital() -> void:
	var map := DataFile.load_dict("res://data/monde/carte.json")
	for id in PLACES:
		var place := await _place(id)
		assert_eq(str(map.lieux.get(id, "")), "capitale", id)
		assert_eq(place.get_node("Salle/Objets").get_child_count(), place.layout.data.get("props", []).size(),
			"%s : un objet par ligne" % id)
		place.free()


func test_nothing_solid_on_a_passage_point() -> void:
	for id in PLACES:
		var place := await _place(id)
		var points := PlaceChecks.passage_points(id, BOT_PATH)
		points.append_array(_arrivals(id))
		assert_gt(points.size(), 1, id)
		for shape in PlaceChecks.solid_shapes(place):
			for point in points:
				assert_false(PlaceChecks.overlaps(shape, point, PlaceChecks.CLEARANCE),
					"%s : %s sur le point %s" % [id, shape.get_parent().name, point])
		place.free()


func test_battle_slots_are_clear_and_inside() -> void:
	for id in PLACES:
		var slots := PlaceChecks.battle_slots(id)
		assert_false(slots.is_empty(), "%s : un terrain de combat" % id)
		var place := await _place(id)
		var half: Vector2 = Vector2(place.layout.data.size.width, place.layout.data.size.depth) / 2.0
		for slot in slots:
			assert_true(absf(slot.point.x) < half.x - 1.0 and absf(slot.point.y) < half.y - 1.0,
				"%s, %s : place %s hors du lieu" % [id, slot.rencontre, slot.point])
		for shape in PlaceChecks.solid_shapes(place):
			for slot in slots:
				assert_false(PlaceChecks.overlaps(shape, slot.point, PlaceChecks.FIGHTER_RADIUS),
					"%s, %s : %s sur la place %s" % [id, slot.rencontre, shape.get_parent().name, slot.point])
		place.free()


func test_every_fight_of_the_scenes_is_placed() -> void:
	var placed := {}
	for id in PLACES:
		for path in EncounterField.files(id):
			for entry: Dictionary in DataFile.load_dict(path).rencontres:
				placed[entry.id] = id
				assert_true(bool(entry.get("sur_demande", false)), "%s : lancé par la scène" % entry.id)
	for id in ["plaine_centre", "modou", "breche", "breche_renfort", "bakary", "montee", "kouassi",
			"kouassi_seule"]:
		assert_true(placed.has(id), id)


func test_scenes_chain_from_the_camp_to_the_courtyard() -> void:
	var expected := {"ch14_01_conseil": "plaine_siege", "ch14_02_plaine": "breche_sud",
		"ch14_03_breche": "porte_fleuve", "ch14_04_porte": "grande_cour"}
	for scene_id: String in expected:
		var steps: Array = DataFile.load_dict("res://data/recit/scenes/%s.json" % scene_id).etapes
		assert_eq(str(steps[-1].get("lieu", "")), expected[scene_id], scene_id)
	var last: Array = DataFile.load_dict("res://data/recit/scenes/ch14_05_jonction.json").etapes
	var posed := {}
	for step: Dictionary in last:
		posed.merge(step.get("pose", {}), true)
	assert_eq(str(posed.get("ch14.siege", "")), "fini", "le palais prend la suite")


func test_places_fit_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for id in PLACES:
		var state := GameState.new()
		state.place = id
		var place := Place.create(state)
		add_child_autofree(place)
		for tier in Graphics.tiers.order:
			Graphics.apply(tier)
			Graphics.apply_to_scene(place)
			var stats := SceneStats.collect(place)
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s, %s : %s" % [id, tier, stats])
		place.free()


func test_debug_starts_hold_the_common_team_at_level_51() -> void:
	for start in STARTS:
		var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/%s.json" % start))
		assert_eq(state.party.chief, "kame", start)
		assert_true(state.party.active.has("sika"), start)
		assert_true(bool(state.flags.get("chapitre13.fini", false)), start)
		if start != "chapitre14_breche":
			assert_false(state.flags.has("ch14.etape"), "%s : le conseil reste à jouer" % start)
		for id: String in state.party.members:
			assert_eq(Progression.shared().level_of(int(state.party.members[id].xp)), 51, "%s, %s" % [start, id])


func test_the_three_starts_give_the_three_endings() -> void:
	var issues := {}
	for start in ["chapitre14", "chapitre14_couronnement", "chapitre14_exil"]:
		var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/%s.json" % start))
		state.flags["ch14.bakary"] = "rallie"
		issues[SiegeEnding.compute(state.flags, state.party.members.keys()).issue] = start
	assert_eq(issues.size(), 3, str(issues))
