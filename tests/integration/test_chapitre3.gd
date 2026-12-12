extends GutTest
## Le chapitre 3 (dossier 02, Sika à 12 ans) dans ses lieux : la Source sous son climat, Sika
## jouée dès l'arrivée, le rêve qui ouvre une voie, l'exercice perdu sans retour à la sauvegarde,
## la Cour fouillée (garde et cachettes), le saut de sept ans qui monte Sika au niveau 7, rien de
## solide sur un point de passage ni sur une place de combat, budget de chaque niveau. Le bot
## (tools/bot.sh chapitre3 --depart=chapitre3) le joue de bout en bout.

const PLACES: Array[String] = ["cour_novices", "maison_soins", "bassin_source", "terrasses_source",
	"gorge_echos", "chemin_pelerins"]
const BOT_PATH: String = "res://data/bot/chapitre3.json"
const START: Dictionary = {"prologue.fini": true, "chapitre1.fini": true, "heros": "sika"}


func after_each() -> void:
	Engine.time_scale = 1.0
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String, flags: Dictionary = {}, at: Variant = null) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = at if at != null else RoomLayout.load_place(place_id).spawn
	var all := START.duplicate()
	all.merge(flags, true)
	state.flags = all
	ChapterCards.mark_seen(state.flags)  # le carton du chapitre a son propre test
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _read_to_end(place: Place, option := 0) -> void:
	var guard := 0
	while place.story.is_playing() and guard < 400:
		guard += 1
		if place.story.choices.visible:
			place.story.choices.tap(option)
			place.story.choices.tap(option)
		elif place.story.panel.visible:
			place.story.panel.tap()
			place.story.panel.tap()
		elif place.story.dream.visible:
			place.story.dream.skip()
		await wait_process_frames(1)


func test_places_are_in_the_source_climate() -> void:
	for id in PLACES:
		var place := await _place(id)
		assert_eq(str(place.climate.get("region", "")), "source", id)
		assert_eq(int(place.climate.get("chapitre", 0)), 3, "%s : niveaux visés du chapitre 3" % id)
		place.free()


func test_sika_wakes_from_the_dream_in_the_novices_yard() -> void:
	var place := await _place("cour_novices", {"ch3.etape": "reve"}, Vector3(-7, 0, 0))
	assert_eq(place.player.hero, "sika")
	assert_eq(place.state.party.chief, "sika")
	assert_true(place.story.is_playing())
	assert_eq(place.story.runner.scene.id, "ch3_01_reve")
	await wait_process_frames(2)
	assert_true(place.story.dream.visible, "la scène s'ouvre sur le rêve")
	# Le rêve et le carton couvrent tout l'écran (bug : ils restaient de taille nulle, le texte
	# collé en haut à gauche, vu sur la capture du rêve).
	var screen := place.get_viewport().get_visible_rect().size
	assert_eq(place.story.dream.size, screen)
	assert_eq(place.story.dream.shade.size, screen)
	assert_eq(place.story.card.size, screen)
	await _read_to_end(place)
	assert_eq(place.state.flags.get("ch3.etape"), "bassin")
	assert_eq(int(place.state.flags.get("allegeance.ndeye", 0)), 10)


func test_the_first_heal_opens_the_soin_way() -> void:
	var place := await _place("gorge_echos", {"ch3.etape": "gorge", "recit.ch3_04_gorge": true},
		Vector3(0.5, 0, -21.5))
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	Engine.time_scale = 8.0
	var guard := 0
	while place.story.is_playing() and not place.state.flags.get("ch3.revenue", false) and guard < 4000:
		guard += 1
		if field.busy:
			await wait_process_frames(1)
			continue
		if place.story.choices.visible:
			place.story.choices.tap(0)
			place.story.choices.tap(0)
		elif place.story.panel.visible:
			place.story.panel.tap()
			place.story.panel.tap()
		elif place.story.dream.visible:
			place.story.dream.skip()
		await wait_process_frames(1)
	assert_true(place.state.flags.get("fragment.1", false))
	assert_true(place.state.flags.get("deblocage.voie.soin", false))
	assert_false(Unlocks.locked(place.state.flags).has("voie.soin"), "Soin s'ouvre")
	assert_true(Unlocks.locked(place.state.flags).has("voie.vision"), "Vision reste fermée")
	assert_eq(int(place.state.flags.get("allegeance.ndeye", 0)), 3, "revenir vers Ndèye : +3")


func test_training_against_ahou_does_not_reload() -> void:
	var place := await _place("cour_novices", {"ch3.etape": "gorge", "recit.ch3_03_exercice": true})
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	var reloaded := []
	field.on_defeat = func() -> void: reloaded.append(true)
	field.engage(field.group("ahou"), "normal")
	assert_has(field.battle_scene.battle.locked, "voie.soin", "aucune voie avant le rêve")
	Engine.time_scale = 8.0
	await wait_for_signal(field.resolved, 120.0)
	assert_eq(reloaded.size(), 0)
	assert_true(place.state.flags.get("combat.ahou", false), "l'exercice ne revient pas")


func test_the_yard_is_searched_with_a_guard_and_hiding_spots() -> void:
	var place := await _place("cour_novices", {"ch3.etape": "fouille", "recit.ch3_06_fouille": true},
		Vector3(2, 0, 12.5))
	var stealth := place.get_node_or_null("Discretion") as StealthField
	assert_not_null(stealth, "la fouille de la Cour se joue en discrétion")
	assert_true(stealth.is_active())
	assert_eq(stealth.guards.size(), 1)
	place.free()
	place = await _place("cour_novices", {"ch3.etape": "mensonge"}, Vector3(-7, 0, 0))
	stealth = place.get_node("Discretion") as StealthField
	assert_false(stealth.is_active(), "plus de garde une fois Owona parti")
	assert_false(stealth.visible)


func test_seven_years_raise_sika_to_level_seven() -> void:
	var place := await _place("cour_novices", {"ch3.etape": "mensonge"}, Vector3(-7, 0, 0))
	assert_eq(place.story.runner.scene.id, "ch3_07_mensonge")
	Engine.time_scale = 8.0
	var guard := 0
	while place.story.is_playing() and guard < 2000:
		guard += 1
		if place.story.panel.visible:
			place.story.panel.tap()
			place.story.panel.tap()
		await wait_process_frames(1)
	assert_true(place.state.flags.get("chapitre3.fini", false))
	assert_eq(PartyProgress.new().level(place.state.party, "sika"), 7)


func test_nothing_solid_on_a_passage_point() -> void:
	for id in PLACES:
		var place := await _place(id)
		for shape in PlaceChecks.solid_shapes(place):
			for point in PlaceChecks.passage_points(id, BOT_PATH):
				assert_false(PlaceChecks.overlaps(shape, point, PlaceChecks.CLEARANCE),
					"%s : %s sur le point %s" % [id, shape.get_parent().name, point])
		place.free()


func test_battle_slots_are_clear() -> void:
	for id in ["cour_novices", "gorge_echos"]:
		var place := await _place(id)
		for shape in PlaceChecks.solid_shapes(place):
			for slot in PlaceChecks.battle_slots(id):
				assert_false(PlaceChecks.overlaps(shape, slot.point, PlaceChecks.FIGHTER_RADIUS),
					"%s, %s : %s sur la place %s" % [id, slot.rencontre, shape.get_parent().name, slot.point])
		place.free()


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

