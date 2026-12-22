extends GutTest
## Lot vitrine Kélenga, étape 1 : le village sur sa butte (relief doux, terre battue peinte, prairie),
## la plaine et ses tables rocheuses à l'horizon, le Grand Grenier au loin, le budget tenu.

const PLACE: String = "kelenga"
## Pente la plus forte que Kamé gravit sans peine dans le village (dénivelé sur un mètre) [D].
const MAX_RISE: float = 0.75


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _layout() -> RoomLayout:
	return RoomLayout.load_place(PLACE)


func _place(moment: String = "soir") -> Place:
	var state := GameState.new()
	state.place = PLACE
	state.moment = moment
	state.position = _layout().spawn
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(6)
	return place


func test_trail_is_valid() -> void:
	assert_eq(_layout().validate(), [] as Array[String])


func test_the_whole_village_can_be_walked() -> void:
	var layout := _layout()
	var half := layout.size.x / 2.0 - 1.0
	var steepest := 0.0
	for x in range(-int(half), int(half)):
		for z in range(-int(half), int(half)):
			var y := layout.ground_y(x, z)
			steepest = maxf(steepest, absf(layout.ground_y(x + 1, z) - y))
			steepest = maxf(steepest, absf(layout.ground_y(x, z + 1) - y))
	assert_lt(steepest, MAX_RISE, "aucune marche entre les cours et la place")


func test_houses_and_story_points_stand_on_level_ground() -> void:
	var layout := _layout()
	for house: Dictionary in layout.data.batisses:
		if house.type in ["maison", "abri"]:
			assert_true(layout.trail.flat(Vector2(house.position[0], house.position[2]), 1.5), str(house.id))
			assert_lt(float(layout.trail.probe(Vector2(house.position[0], house.position[2])).f), 0.0,
				"%s est posée dans sa cour" % house.id)


func test_kame_stands_on_the_slope() -> void:
	var place := await _place()
	var feet := place.player.global_position
	assert_almost_eq(feet.y, place.layout.ground_y(feet.x, feet.z), 0.15)


func test_plain_replaces_the_cloud_sea() -> void:
	var place := await _place()
	assert_not_null(place.far, "Kélenga a son lointain")
	assert_null(place.far.sea, "pas de mer de nuages en savane")
	assert_not_null(place.far.plain)
	assert_eq(place.far.find_children("*", "CollisionShape3D", true, false).size(), 0)
	for mesh in place.far.find_children("*", "GeometryInstance3D", true, false):
		assert_eq((mesh as GeometryInstance3D).cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	assert_not_null(place.far.landmarks.find_child("grand_grenier_tour", true, false), "le Grand Grenier au loin")


func test_plain_stays_under_the_village() -> void:
	var layout := _layout()
	var far := FarLayout.for_place(layout.data)
	var half := layout.size.x / 2.0 + layout.trail.marge
	for i in 48:
		var at := Vector2.UP.rotated(TAU * i / 48.0) * half
		assert_lt(FarPlain.height(far, at), layout.ground_y(at.x, at.y) - 0.5, "bord %s" % at)


func test_trees_and_grass_are_the_same_every_time_and_off_the_paths() -> void:
	var layout := _layout()
	var far := FarLayout.for_place(layout.data)
	var spec: Dictionary = far.region.plaine.arbres
	assert_eq(FarPlain.tree_spots(far, spec), FarPlain.tree_spots(far, spec))
	assert_gt(FarPlain.tree_spots(far, spec).size(), 100)
	var prairie: Dictionary = layout.trail.data.prairie
	var tufts := Meadow.points(layout.field(), prairie)
	assert_eq(tufts, Meadow.points(layout.field(), prairie))
	assert_gt(tufts.size(), 500)
	for tuft in tufts:
		assert_gt(layout.field().sample(layout.field().f, Vector2(tuft.x, tuft.y)), 0.0)


func test_every_level_keeps_its_budget() -> void:
	var budget := PerfBudget.load_default()
	for tier: String in ["bas", "moyen", "haut"]:
		Graphics.apply(tier)
		var place := await _place()
		Graphics.apply_to_scene(place)
		var stats := SceneStats.collect(place)
		gut.p("%s : %s" % [tier, stats])
		assert_eq(budget.overruns(tier, stats), [] as Array[String], tier)
		place.free()
