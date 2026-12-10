extends GutTest
## Le chapitre 1 (dossier 01) dans ses lieux en volumes neutres : le foyer (repos, SE REPOSER),
## les systèmes fermés dans les combats sur place, le duel d'entraînement perdu sans retour à la
## sauvegarde, le carton du saut de 7 ans, rien de solide sur un point de passage, budget de
## chaque niveau. Le bot (tools/bot.sh chapitre1 --depart=chapitre1) le joue de bout en bout.

const PLACES: Array[String] = ["sentier_brumes", "refuge_maitres", "ecole_monts", "cour_armes",
	"cercle_rois", "foret_brumes"]
const CLEARANCE: float = 0.3


func after_each() -> void:
	Engine.time_scale = 1.0
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String, flags: Dictionary, at := Vector3.ZERO) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = at
	state.flags = flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _read_to_end(place: Place, option := 0) -> void:
	var guard := 0
	while place.story.is_playing() and guard < 200:
		guard += 1
		if place.story.choices.visible:
			place.story.choices.tap(option)
			place.story.choices.tap(option)
		elif place.story.panel.visible:
			place.story.panel.tap()
			place.story.panel.tap()
		await wait_process_frames(1)


func test_climb_starts_at_night_in_the_mountains() -> void:
	var place: Place = await _place("sentier_brumes", {"prologue.fini": true, "ch1.etape": "montee"},
		Vector3(0, 0, 27))
	assert_true(place.story.is_playing())
	assert_eq(place.story.runner.scene.id, "ch1_01_montee")
	assert_eq(str(place.climate.get("region", "")), "monts_voiles")


func test_hearth_heals_the_party_and_is_offered_by_the_fire() -> void:
	var place: Place = await _place("refuge_maitres", {"prologue.fini": true, "ch1.etape": "cour",
		"recit.ch1_02_foyer": true, "recit.ch1_03_lance": true}, Vector3(0, 0, 1.4))
	place.state.party.set_member_value("kame", "pv", 12)
	place.player.set_facing(0.0)
	await wait_physics_frames(2)
	assert_eq(place.story.offered_id(), "foyer")
	assert_eq(place.story.button.verb, "SE REPOSER")
	assert_true(place.story.act())
	await _read_to_end(place)
	assert_null(place.state.party.member_value("kame", "pv"), "PV pleins après le repos")
	assert_false(place.state.flags.has("recit.ch1_foyer"), "le foyer sert à chaque fois")


func test_story_fights_close_what_the_story_has_not_opened() -> void:
	var place: Place = await _place("cour_armes", {"prologue.fini": true, "deblocage.lance": true,
		"recit.ch1_03_cour": true}, Vector3(0, 0, 7))
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	assert_eq(field.guards.size(), 0, "les leçons attendent la scène")
	field.engage(field.group("poteau"), "normal")
	assert_has(field.battle_scene.battle.locked, "defendre")
	assert_has(field.battle_scene.battle.locked, "objets")
	assert_does_not_have(field.battle_scene.battle.locked, "arme.lance")
	Engine.time_scale = 8.0
	await wait_for_signal(field.resolved, 60.0)


## Le premier duel se perd : le monde ne revient pas à la sauvegarde et l'histoire continue.
func test_training_loss_does_not_reload() -> void:
	var place: Place = await _place("cour_armes", {"prologue.fini": true, "deblocage.lance": true,
		"recit.ch1_03_cour": true}, Vector3(0, 0, 7))
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	var reloaded := []
	field.on_defeat = func() -> void: reloaded.append(true)
	field.engage(field.group("tidiane_1"), "normal")
	Engine.time_scale = 8.0
	await wait_for_signal(field.resolved, 90.0)
	assert_eq(reloaded.size(), 0)
	assert_eq(place.state.flags.get("issue.tidiane_1"), "defaite")
	assert_true(place.state.flags.get("combat.tidiane_1", false), "la leçon ne revient pas")
	assert_true(place.state.flags.get("tombe.tidiane_1.kame", false))
	assert_false(field.busy)


func test_seven_years_card_ends_the_chapter() -> void:
	var place: Place = await _place("ecole_monts", {"prologue.fini": true, "ch1.etape": "saut",
		"trace.misericorde": true}, Vector3(0, 0, -11))
	assert_eq(place.story.runner.scene.id, "ch1_07_saut")
	var guard := 0
	while not place.story.card.is_showing() and guard < 60:
		guard += 1
		place.story.panel.tap()
		place.story.panel.tap()
		await wait_process_frames(1)
	assert_true(place.story.card.is_showing())
	assert_eq(place.story.card.line.text, "Sept ans plus tard.")
	await wait_for_signal(place.story.card.done, 8.0)
	await _read_to_end(place)
	assert_true(place.state.flags.get("chapitre1.fini", false))


func test_no_column_blocks_a_passage_point() -> void:
	for id in PLACES:
		var layout := RoomLayout.load_place(id)
		var points := _passage_points(id)
		points.append(Vector2(layout.spawn.x, layout.spawn.z))
		for column: Variant in layout.data.get("columns", {}).get("positions", []):
			var at := Vector2(float(column[0]), float(column[1]))
			for point in points:
				assert_gt(at.distance_to(point), layout.column_radius + CLEARANCE + 0.25,
					"%s : colonne %s sur le point %s" % [id, at, point])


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


func _passage_points(id: String) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for trigger in StoryCatalog.triggers(id):
		points.append(_xz(trigger.get("position", [0.0, 0.0])))
	for actor in StoryCatalog.actors(id):
		points.append(_xz(actor.get("position", [0.0, 0.0])))
	for step: Dictionary in DataFile.load_dict("res://data/bot/chapitre1.json").get("etapes", []):
		if step.get("place", "") != id:
			continue
		for waypoint: Variant in step.get("waypoints", []):
			points.append(_xz(waypoint.position if waypoint is Dictionary else waypoint))
	return points


func _xz(at: Array) -> Vector2:
	return Vector2(float(at[0]), float(at[1]))
