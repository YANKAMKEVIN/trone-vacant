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
	assert_between(lowest, .04, .16, "les repères osseux restent au-dessus de leur surface skinnée, contrôlée séparément")
	assert_between(float(heights.Hips),.04,.25,"le bassin est soutenu, pas suspendu")
	assert_between(float(heights.Head),.04,.25,"la tête repose sans entrer dans le sol")
	place.free()


func test_her_knees_give_way_before_the_ground_and_she_rises_from_her_back() -> void:
	var takes: Dictionary = DataFile.load_dict(ScenePerformance.STORY_PATH).scenes
	var fall: Array = takes.gorge_dernier_chien.acteurs.ndeye
	var order: Array[String] = []
	for key: Dictionary in fall:
		var pose := str(key.get("pose", ""))
		if pose != "" and (order.is_empty() or order[order.size() - 1] != pose): order.append(pose)
	assert_eq(order, ["bras_garde", "mordue", "flechit", "a_terre", "couchee_bascule", "tombee_main_libre", "tombee_ecarte", "tombee_main_nuque", "tombee_coude_pose", "tombee"] as Array[String])
	var poses: Dictionary = takes.gorge_dernier_chien.poses
	assert_gt(float(poses.flechit.LeftLeg[0]), 80.0, "les genoux plient, elle ne tombe pas d'un bloc")
	var heal: Dictionary = takes.gorge_premier_soin
	var cut := 1.2
	var rise: Array = heal.acteurs.ndeye
	for i in rise.size():
		if str(rise[i].get("pose", "")) != "coude": continue
		assert_almost_eq(float(rise[i].temps), cut, 0.05, "elle rejoint le coude après le roulement soutenu")
		assert_eq(str(rise[i + 1].pose), "appuyee")
		assert_gt(float(rise[i + 1].temps) - float(rise[i].temps), 1.0, "puis se redresse à vue, sans saut")
		return
	fail_test("pas de pose sur le dos avant de s'asseoir")
