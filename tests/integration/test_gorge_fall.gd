extends GutTest
## La chute de Ndèye après la morsure : un corps couché, posé au sol, et non une planche qui flotte.

const LOW := ["Hips", "Spine2", "Head", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]


func _place(room: String = "source_region", saved: GameState = null) -> Place:
	var state := saved if saved != null else Boot.debug_state("chapitre3_region")
	state.place = room
	state.flags["ch3.etape"] = "gorge"
	if saved == null:
		state.position = Vector3(-98, 0, 93) if room == "source_region" else Vector3(0, 0, 6)
		state.position.y = RoomLayout.load_place(room).ground_y(state.position.x, state.position.z)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled = true
	place.story.set_process(false)
	place.story.set_physics_process(false)
	place.player.set_physics_process(false)
	await wait_process_frames(6)
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch3_04_soin"), state.flags)
	place.story.cast.refresh()
	return place

func _take(place: Place, key: String) -> ScenePerformance:
	ScenePerformance.play(place.story, key)
	for node: Node in place.get_children():
		if node is ScenePerformance and node.id == key:
			node.set_process(false)
			return node
	return null


func test_ndeye_lies_on_the_ground_after_the_bite() -> void:
	var place := await _place()
	var take := _take(place, "gorge_dernier_chien")
	take._apply(6.0)
	await wait_process_frames(4)
	# Les poses ne se relisent pas hors SkeletonModifier : le correcteur publie ses mesures.
	var heights: Dictionary = take.actors.ndeye.pose.last_lying
	assert_gt(heights.size(), 5, "le corps couché est mesuré")
	var lowest := INF
	for name_: String in heights:
		lowest = minf(lowest, float(heights[name_]))
		if name_ in LOW: assert_lt(float(heights[name_]), .5, name_ + " repose près du sol")
	assert_almost_eq(lowest, .11, .02, "l'appui le plus bas touche le sol sans s'y enfoncer")
	place.free()
