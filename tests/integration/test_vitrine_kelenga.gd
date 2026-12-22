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
	assert_gt(FarPlain.tree_spots(far, spec).size(), 60)
	var prairie: Dictionary = layout.trail.data.prairie
	var tufts := Meadow.points(layout.field(), prairie)
	assert_eq(tufts, Meadow.points(layout.field(), prairie))
	assert_gt(tufts.size(), 500)
	for tuft in tufts:
		assert_gt(layout.field().sample(layout.field().f, Vector2(tuft.x, tuft.y)), 0.0)


## Les trois parcours du bot et tous les points du récit restent dégagés des objets de cour.
func test_no_yard_object_blocks_a_passage() -> void:
	var place := await _place()
	var shapes := PlaceChecks.solid_shapes(place)
	for bot: String in ["chapitre5_justice", "chapitre5_pardon", "chapitre12_rallier"]:
		for point in PlaceChecks.passage_points(PLACE, "res://data/bot/%s.json" % bot):
			for shape in shapes:
				assert_false(PlaceChecks.overlaps(shape, point, PlaceChecks.CLEARANCE),
					"%s : %s sur le point %s" % [bot, shape.get_parent().name, point])


func test_village_buildings_have_their_shapes_and_collisions() -> void:
	var parent := Node3D.new()
	add_child_autofree(parent)
	var specs := []
	for kind in KitVillage.TYPES:
		specs.append({"id": "essai_" + kind, "type": kind, "position": [0, 0, 0], "motif": "losanges",
			"taille": [2.4, 1.0, 2.2]})
	var root := KitBuildings.build(specs, {}, parent, false)
	assert_eq(root.get_child_count(), KitVillage.TYPES.size())
	for body in root.get_children():
		assert_gt(body.find_children("*", "MeshInstance3D", true, false).size(), 0, str(body.name))
		var solid := body.find_children("*", "CollisionShape3D", true, false).size()
		assert_eq(solid > 0, not str(body.name).ends_with("linge"), "%s : %d collisions" % [body.name, solid])


func test_wall_tufts_leave_the_door_free() -> void:
	var house := {"id": "h", "type": "case_ronde", "position": [3, 0, 4], "yaw_deg": 90, "taille": [4, 4, 2]}
	var tufts := Meadow.wall_tufts([house], 40)
	assert_gt(tufts.size(), 10)
	for tuft in tufts:
		var away := Vector2(tuft.x - 3.0, tuft.y - 4.0)
		assert_gt(away.length(), 2.0, "hors du mur")
		assert_lt(away.normalized().dot(Vector2.RIGHT), cos(0.55), "la porte (vers +x) reste libre")


func test_doors_glow_in_the_evening_only() -> void:
	var layout := _layout()
	var parent := Node3D.new()
	add_child_autofree(parent)
	assert_null(VillageGlow.build(layout, parent, "jour"), "foyers éteints en plein jour")
	var glow := VillageGlow.build(layout, parent, "soir")
	assert_not_null(glow)
	assert_eq(VillageGlow.lit_houses(layout).size(), (layout.data.lueurs.maisons as Array).size(),
		"chaque maison allumée est une case ronde du village")
	assert_eq(glow.find_children("*", "Light3D", true, false).size(), 0, "aucune vraie lumière")
	assert_eq(glow.get_child_count(), 1, "un appel de dessin : les seuils (les cases-fleurs ont leur foyer)")


func test_goats_stay_in_their_pen() -> void:
	var place := await _place()
	var pen := Vector2(-16.0, -15.3)
	var goats := place.fauna.find_children("*", "FaunaBeast", true, false).filter(
		func(b: Node) -> bool: return (b as FaunaBeast).body.id == "belier")
	assert_gt(goats.size(), 0, "des bêtes dans l'enclos")
	for goat: FaunaBeast in goats:
		for i in 600:
			goat.mind.step(0.1, pen)
			assert_lt(goat.mind.position.distance_to(pen), 2.5)


func test_debug_start_opens_the_village_at_sunset() -> void:
	var start := GameState.from_dict(DataFile.load_dict("res://data/debug_start/kelenga_soir.json"))
	assert_eq(start.place, PLACE)
	assert_eq(start.moment, "soir")
	assert_true(_layout().inside(Vector2(start.position.x, start.position.z)))


func test_companions_leave_the_hero_in_sight_on_arrival() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/kelenga_soir.json"))
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(4)
	var hero := place.player.global_position
	var yaw := place.camera_rig.yaw
	assert_gt(place.followers.followers.size(), 0)
	for f: Dictionary in place.followers.followers:
		var gap := (f.body as Node3D).global_position - hero
		var lateral := absf(gap.dot(Vector3(cos(yaw), 0, -sin(yaw))))
		assert_gt(lateral, 0.8, "%s ne cache pas le héros" % f.id)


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


## Pièces du vent ([KitWind]) : deux finesses, des anneaux qui tournent, un grenier qui flotte, et une
## énergie commune que l'histoire peut couper.
func test_wind_pieces_live_and_can_go_dark() -> void:
	var parent := Node3D.new()
	add_child_autofree(parent)
	var specs := []
	for kind in KitWind.TYPES:
		specs.append({"id": "essai_" + kind, "type": kind, "position": [0, 0, 0], "taille": [3.0, 3.0, 3.0]})
		assert_true(ResourceLoader.exists(KitWind.DIR % kind), kind)
		assert_true(ResourceLoader.exists(KitWind.DIR % (kind + "_haut")), kind)
	var root := KitBuildings.build(specs, {}, parent, false)
	assert_eq(root.get_child_count(), KitWind.TYPES.size())
	for body in root.get_children():
		var kind := str(body.get_meta("kind"))
		var solids := body.find_children("*", "CollisionShape3D", true, false).size()
		# L'enceinte est ronde : ses collisions sont les boîtes cachées du lieu.
		assert_eq(solids > 0, kind != "enceinte_vent", str(body.name))
		var motion := body.get_node("Vent") as WindMotion
		var still := ["enceinte_vent", "etal_grains", "etal_tissus", "acacia", "tente", "pierre_rois", "chaos_roche"]
		if kind in still:
			continue
		assert_gt(motion.spinners.size(), 0, "%s a un anneau qui tourne" % body.name)
		var ring := motion.spinners[0].node as Node3D
		motion.advance(0.0)
		var before := ring.basis
		motion.advance(1.5)
		assert_false(ring.basis.is_equal_approx(before), str(body.name))
	var granary := root.get_node("essai_grenier_vent/Vent") as WindMotion
	granary.advance(0.0)
	var low := granary.floating.position.y
	granary.advance(WindMotion.PERIOD / 4.0)
	assert_ne(granary.floating.position.y, low, "le grenier monte et descend")
	KitWind.set_energy(0.0)
	assert_eq(KitWind.material().get_shader_parameter("energie"), 0.0)
	KitWind.set_energy(1.0)
