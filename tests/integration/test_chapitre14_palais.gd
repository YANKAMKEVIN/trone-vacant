extends GutTest
## La fin du chapitre 14 (dossier 11, sections 6.4 à 6.6 et 8 : le palais, le duel, les trois
## fins), lot 1 : l'antichambre du trône se charge dans la capitale, est sur la carte et tient le budget ;
## la place du duel, au pied de la colonne de la salle du trône, est dégagée ; la grande cour a la
## lumière du soir du siège et celle de l'aube, la salle celle du deuil ; les trois départs directs
## posent la fin écrite au siège et l'équipe commune au niveau 56.

const DUEL_PLACEMENTS: String = "res://data/battle/placements/salle_du_trone.ch14_palais.json"


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String, lighting: String = "") -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = RoomLayout.load_place(place_id).spawn
	if not lighting.is_empty():
		state.flags[Place.LIGHTING_FLAG] = lighting
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func test_antechamber_is_in_the_capital() -> void:
	var map := DataFile.load_dict("res://data/monde/carte.json")
	assert_eq(str(map.lieux.get("antichambre_trone", "")), "capitale")
	var place := await _place("antichambre_trone")
	assert_eq(str(place.climate.get("region", "")), "capitale")
	assert_eq(place.get_node("Salle/Objets").get_child_count(), place.layout.data.props.size())
	place.free()


func test_antechamber_fits_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	var state := GameState.new()
	state.place = "antichambre_trone"
	var place := Place.create(state)
	add_child_autofree(place)
	for tier in Graphics.tiers.order:
		Graphics.apply(tier)
		Graphics.apply_to_scene(place)
		var stats := SceneStats.collect(place)
		assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s : %s" % [tier, stats])
	place.free()


func test_duel_spot_is_clear() -> void:
	var placements := DataFile.load_dict(DUEL_PLACEMENTS)
	assert_eq(placements.rencontres.size(), 5)
	var place := await _place("salle_du_trone")
	var shapes := PlaceChecks.solid_shapes(place)
	for r: Dictionary in placements.rencontres:
		assert_true(bool(r.get("sur_demande", false)), "%s : lancé par le récit" % r.id)
		var centre := PlaceChecks.xz(r.terrain.centre)
		for slot in PlaceChecks.BATTLE_SLOTS:
			var at := centre + slot
			assert_lt(absf(at.x), 6.6, "%s : place %s dans la nef" % [r.id, at])
			for shape in shapes:
				assert_false(PlaceChecks.overlaps(shape, at, PlaceChecks.FIGHTER_RADIUS),
					"%s : %s sur la place %s" % [r.id, shape.get_parent().name, at])
	place.free()


func test_siege_dusk_dawn_and_mourning_lights() -> void:
	for pair in [["grande_cour", "siege"], ["grande_cour", "aube"], ["salle_du_trone", "deuil"]]:
		var layout := RoomLayout.load_place(pair[0], pair[1])
		assert_eq(layout.lighting, pair[1], "%s, %s" % pair)
		var place := await _place(pair[0], pair[1])
		assert_not_null(place.layout, "%s, %s" % pair)
		place.free()
	assert_eq(RoomLayout.load_place("grande_cour", "fete").lighting, "fete", "la fête du prologue reste")


func test_debug_starts_carry_the_ending_written_by_chapter_fourteen() -> void:
	var expected := {"chapitre14_palais": "prix_fort",
		"chapitre14_palais_couronnement": "couronnement", "chapitre14_palais_exil": "exil"}
	for start: String in expected:
		var state := Boot.debug_state(start)
		assert_eq(state.place, "grande_cour", start)
		assert_eq(str(state.flags.get("eclairage", "")), "siege", start)
		assert_eq(str(state.flags.get("ch14.siege", "")), "fini", "%s : le siège est fini" % start)
		assert_false(state.flags.has("chapitre14.fini"), "%s : le chapitre finit après l'épilogue" % start)
		assert_false(state.flags.has("ch14.palais"), "%s : le raccord pose l'étape" % start)
		assert_eq(str(state.flags.get("fin.issue", "")), expected[start], start)
		assert_true(bool(state.flags.get("alma.nommee", false)), start)
		assert_true(bool(state.flags.get("equipe.commune", false)), start)
		assert_eq(state.party.chief, "kame", start)
		assert_true(state.party.active.has("sika"), "%s : Alma dans l'équipe" % start)
		assert_eq(Progression.shared().level_of(int(state.party.members.kame.xp)), 56, start)
	var dearly := Boot.debug_state("chapitre14_palais")
	var fallen := str(dearly.flags.get("fin.etre_cher", ""))
	assert_false(fallen.is_empty(), "prix fort : l'être cher est tombé")
	assert_false(dearly.party.has_member(fallen), "l'être cher n'est plus dans l'équipe")
