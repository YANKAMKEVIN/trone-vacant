extends GutTest
## Le vrai raccord régional et le locuteur visible, pas seulement la présence de données.
var _flags: Dictionary

func before_each() -> void:
	_flags = HeroNames.flags

func _director(at: Vector2, phase := "soir") -> StoryDirector:
	var state := Boot.debug_state("chapitre7_region")
	state.flags.merge({"region.collines": true, "ch7.etape": phase, "recit.ch7_02_sombe": true}, true)
	state.moment = "jour" if phase == "mines" else "soir"
	state.position = Vector3(at.x, RoomLayout.load_place(state.place).ground_y(at.x, at.y), at.y)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	place.shots_enabled = true
	add_child_autofree(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	place.player.set_physics_process(false)
	await wait_process_frames(12)
	assert_null(place.story.runner)
	return place.story


func after_each() -> void:
	HeroNames.flags = _flags
	await wait_physics_frames(4)


func test_evening_arrival_is_outside_the_actual_hearth_and_building_colliders() -> void:
	var step := RegionStory.redirect({"lieu": "sombe", "position": [6, 4.6], "moment": "soir"},
		{"region.collines": true, "ch7.etape": "soir", "chapitre6.fini": true}, "collines_region", "jour")
	var point := Vector2(step.position[0], step.position[1])
	var d := await _director(point)
	for shape: CollisionShape3D in PlaceChecks.solid_shapes(d.place):
		assert_false(PlaceChecks.overlaps(shape, point, .28), "arrivée hors de " + str(shape.get_parent().name))


func test_first_abena_line_and_injured_apprentice_frame_their_actual_speakers() -> void:
	var d := await _director(Vector2(12, 10))
	d.play("ch7_03_abena")
	await wait_process_frames(3)
	assert_eq(str(d.staging.shot.get("qui", "")), "abena")
	assert_eq(str(d.staging.shot.get("plan", "")), "rapproche", "la rencontre ne débute pas sur une vue du foyer")
	var apprentice := StagingCast.find(d.place, d.cast, "apprenti")
	assert_false(apprentice.is_empty(), "le locuteur blessé existe réellement dans la scène du soir")
	if not apprentice.is_empty():
		assert_not_null(apprentice.skeleton)
		assert_ne(apprentice.frame, d.place.player.model)
	for i in 80:
		if d.runner == null or str(d.runner.current().get("dit", "")) == "apprenti": break
		if not d._waiting_event: d._next()
		await wait_process_frames(2)
	assert_not_null(d.runner, "le banc s’arrête sur la réplique réelle de l’apprenti")
	if d.runner != null: assert_eq(str(d.runner.current().get("dit", "")), "apprenti")
	assert_eq(str(d.staging.shot.get("qui", "")), "apprenti", "sa réplique ne filme plus Kamé")
	assert_eq(str(d.staging._moods.get("apprenti", "")), "tristesse", "la blessure ne se raconte pas avec une humeur joyeuse")
	d._end(false) # banc de cadrage partiel, pas une fin de chapitre revendiquée
	d.place.queue_free()
	await wait_physics_frames(4)


func test_kallas_request_starts_on_his_face_instead_of_the_foreground_wagon() -> void:
	var d := await _director(Vector2(59, 3), "mines")
	d.play("ch7_04_mines")
	await wait_process_frames(3)
	assert_eq(str(d.staging.shot.get("qui", "")), "kalla")
	assert_eq(str(d.staging.shot.get("plan", "")), "rapproche")
	var speaker := StagingCast.find(d.place, d.cast, "kalla")
	assert_false(speaker.is_empty())
	d._end(false)
	d.place.queue_free()
	await wait_physics_frames(4)


func test_the_same_apprentice_is_present_and_framed_when_the_herb_is_returned() -> void:
	var d := await _director(Vector2(0, -6), "forge")
	d.host.state.flags["objet.herbe_cendre"] = true
	d.play("ch7_07_forge")
	var care := preload("res://tests/helpers/apprenti_fixture.gd").take(d)
	if care != null: care.settle()
	await wait_process_frames(3)
	assert_false(StagingCast.find(d.place, d.cast, "apprenti").is_empty())
	assert_eq(str(d.staging.shot.get("qui", "")), "apprenti", "la main soulagée n'est pas racontée sur Kamé")
	assert_eq(str(d.staging._moods.get("apprenti", "")), "tendresse")
	d._end(false)
	d.place.queue_free()
	await wait_physics_frames(4)
