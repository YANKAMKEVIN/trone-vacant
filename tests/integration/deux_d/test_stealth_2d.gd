extends GutTest
## Le passage discret en 2D ([StealthField2D]) : la même logique que le jeu 3D sur la carte
## peinte du couloir des servantes. Vu = repris au départ ; caché = invisible ; la sortie pose
## le drapeau du récit.

const FLAGS: Dictionary = {"eclairage": "nuit", "prologue.en_cours": true, "recit.prologue_05": true}


func _place(flags: Dictionary = FLAGS) -> Place2D:
	var state := GameState.new()
	state.place = "couloir_servantes"
	state.flags = flags.duplicate()
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func test_corridor_has_its_guard_and_hideouts() -> void:
	var place := await _place()
	assert_not_null(place.stealth)
	assert_true(place.stealth.is_active())
	assert_eq(place.stealth.guards.size(), 1)
	assert_true(place.stealth.guards[0].visible)
	var ids: Array = []
	for t in place.story.triggers:
		ids.append(t.id)
	assert_has(ids, "cachette_A")
	assert_has(ids, "cachette_B")


func test_seen_in_front_of_the_guard_sends_back_to_start() -> void:
	var place := await _place()
	var caught := [false]
	place.stealth.caught.connect(func() -> void: caught[0] = true)
	var guard: Dictionary = place.stealth.stealth.guards[0].state_at(0.0)
	var look: Vector2 = guard.look
	place.hero.position = place.layout.to_px((guard.at as Vector2) + look * 2.0)
	await wait_physics_frames(3)
	assert_true(caught[0])
	var start := place.layout.to_px(place.stealth.stealth.start)
	assert_almost_eq(place.hero.position.distance_to(start), 0.0, 2.0)


func test_hidden_hero_is_not_seen() -> void:
	var place := await _place()
	var spot: Dictionary = place.stealth.stealth.hideouts[0]
	place.hero.position = place.layout.to_px(spot.at)
	await wait_physics_frames(2)
	assert_eq(place.story.offered_id(), "cachette_" + str(spot.id))
	assert_true(place.story.act())
	assert_true(place.stealth.stealth.is_hidden())
	await wait_physics_frames(2)
	assert_true(place.stealth.stealth.is_hidden())
	assert_lt(place.hero.modulate.a, 1.0)


func test_reaching_the_exit_sets_the_story_flag() -> void:
	var place := await _place()
	var flags := [] as Array[String]
	place.flag_set.connect(func(f: String) -> void: flags.append(f))
	place.hero.position = place.layout.to_px(place.stealth.stealth.exit_at)
	await wait_physics_frames(3)
	assert_true(place.state.flags.get("prologue.couloir_traverse", false))
	assert_has(flags, "prologue.couloir_traverse")
	assert_false(place.stealth.is_active())
	assert_false(place.stealth.guards[0].visible)


func test_exit_and_hideouts_are_walkable_on_the_painting() -> void:
	var place := await _place()
	var s := place.stealth.stealth
	assert_false(place.layout.blocked(place.layout.to_px(s.start)), "départ")
	assert_false(place.layout.blocked(place.layout.to_px(s.exit_at)), "sortie")
	for spot in s.hideouts:
		assert_false(place.layout.blocked(place.layout.to_px(spot.at)), "cachette " + str(spot.id))


func test_veil_button_is_offered_once_the_veil_path_is_open() -> void:
	# Bug (chapitre 6 en 2D) : le bouton VOILE de Sika n'existait qu'en 3D, l'îlot était impassable.
	var flags := {"ch6.etape": "ilot", "recit.ch6_05_fragment": true, "deblocage.voie.voile": true, "eclairage": "nuit"}
	var state := GameState.new()
	state.place = "ilot_pecheurs"
	state.flags = flags
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	assert_true(place.stealth.is_active())
	assert_true(place.stealth.can_veil())
	assert_eq(place.story.offered_id(), "voile_exploration")
	assert_true(place.story.act())
	assert_true(place.stealth.stealth.is_veiled())


func test_hideouts_light_up_when_the_player_searches_too_long() -> void:
	var place := await _place()
	var field := place.stealth
	assert_eq(field.hints.size(), field.stealth.hideouts.size(), "une lueur par cachette")
	assert_false(field.hints[0].visible)
	field._beat_hints(StealthField2D.HINT_AFTER + 1.0)
	assert_true(field.hints[0].visible)
