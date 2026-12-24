extends GutTest
## À la porte du fleuve, la sentinelle parle avec son corps déjà présent dans le monde.

var _flags: Dictionary


func before_each() -> void:
	_flags = HeroNames.flags


func after_each() -> void:
	HeroNames.flags = _flags


func test_the_guard_is_filmed_without_a_duplicate_and_disappears_after_the_fight() -> void:
	var state := Boot.debug_state("prologue")
	state.place = "jardins_fleuve"
	state.position = Vector3(0, 0, 10)
	state.flags["eclairage"] = "nuit"
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	var field := place.get_node("Rencontres") as EncounterField
	assert_eq(field.guards.size(), 1)
	var guards: Array = field.guards[0].figures
	assert_eq(guards.size(), 2, "les deux vrais adversaires, aucun troisième soldat de dialogue")
	var body := StagingCast.find(place, place.story.cast, "soldat_lance")
	assert_false(body.is_empty())
	assert_ne(body.frame, place.player.model)
	assert_true(StagingCast.visible_ids(place, place.story.cast).has("soldat_lance"))
	place.story.staging._on_line({"dit": "soldat_lance", "texte": "Halte !", "humeur": "colere"})
	assert_eq(place.story.staging.shot.get("qui", ""), "soldat_lance")
	for guard: Node3D in guards: guard.visible = false
	assert_true(StagingCast.find(place, place.story.cast, "soldat_lance").is_empty(),
		"on ne filme pas les doublures cachées pendant le combat")
	assert_false(StagingCast.visible_ids(place, place.story.cast).has("soldat_lance"))
	for guard: Node3D in guards: guard.queue_free()
	field.guards.clear()
	await wait_process_frames(2)
	assert_true(place.story.staging._body("soldat_lance").is_empty(), "aucun acteur libéré repris après combat")
	place.story.staging._on_line({"dit": "fatou", "texte": "Courez !"})
	assert_eq(place.story.staging.shot.get("qui", ""), "fatou", "le dialogue reprend après le retrait des soldats")
	place.story.staging._on_finished("prologue_08")
	assert_true(place.story.staging._talk_until.is_empty(), "fin de scène sans référence au soldat détruit")
