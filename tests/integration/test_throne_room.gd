extends GutTest
## La salle du trône du socle se construit, tient le budget et bloque le joueur aux murs.

var place: Place


func before_each() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	place = Place.create(state)
	add_child_autofree(place)


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func test_room_is_built() -> void:
	assert_not_null(place.get_node_or_null("Salle/Colonne0"))
	assert_not_null(place.get_node_or_null("Salle/Objets/trone"))
	assert_not_null(place.get_node_or_null("Lumieres/Lune"))
	assert_not_null(place.get_node_or_null("Lumieres/Ambiance"))
	assert_eq(place.player.global_position, Vector3(0, 0, 10))


func test_every_prop_is_placed_on_the_floor() -> void:
	var props: Array = place.layout.data.props
	var placed := place.get_node("Salle/Objets").get_children()
	assert_eq(placed.size(), props.size(), "un objet posé par ligne de données")
	for body: Node3D in placed:
		var size: Vector3 = body.get_meta("size")
		assert_true(size.y > 0.3, "%s a une taille (%s)" % [body.name, size])
		assert_true(body.get_child_count() >= 2, "%s : modèle et collision" % body.name)


func test_architecture_wears_painted_textures() -> void:
	# Sol et marches en marbre, murs en briques gravées, tapis royal : plus de volume uni.
	for path in ["Salle/Sol", "Salle/MurNord", "Salle/MurEst", "Salle/Marche0", "Salle/Tapis"]:
		var node := place.get_node(path)
		var mesh: MeshInstance3D = node if node is MeshInstance3D else node.get_child(0)
		var material := mesh.material_override as StandardMaterial3D
		assert_not_null(material.albedo_texture, "%s est texturé" % path)


func test_banners_hang_on_the_walls() -> void:
	var hangings: Array = place.layout.data.hangings
	assert_eq(place.get_node("Salle/Tentures").get_child_count(), hangings.size())
	var half := place.layout.size / 2.0
	for node: Node3D in place.get_node("Salle/Tentures").get_children():
		var on_wall := absf(absf(node.position.x) - half.x) < 0.05 or absf(absf(node.position.z) - half.z) < 0.05
		assert_true(on_wall, "%s contre un mur (%s)" % [node.name, node.position])


func test_windows_cast_moon_shafts() -> void:
	var shafts := place.get_node("Lumieres/Rayons")
	assert_eq(shafts.get_child_count(), place.layout.data.light_shafts.size())
	for shaft: Node3D in shafts.get_children():
		assert_lt((-shaft.basis.z).y, 0.0, "%s descend vers le sol" % shaft.name)


func test_moon_shaft_volume_only_at_high_tier() -> void:
	var volume := place.get_node("Lumieres/Rayons").get_child(0).get_node("Volume") as Node3D
	Graphics.apply("moyen")
	Graphics.apply_to_scene(place)
	assert_false(volume.visible, "lit la profondeur : trop cher au niveau moyen")
	Graphics.apply("haut")
	Graphics.apply_to_scene(place)
	assert_true(volume.visible)


func test_small_props_cast_no_shadow() -> void:
	# Mesure S21+ du 9 décembre : passes d'ombre trop chargées.
	for prop: Dictionary in place.layout.data.props:
		if "vase" in prop.model or "sphere" in prop.model or "brasero" in prop.model:
			assert_false(prop.get("cast_shadow", true), prop.id)


func test_scene_fits_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for tier in Graphics.tiers.order:
		Graphics.apply(tier)
		Graphics.apply_to_scene(place)
		var stats := SceneStats.collect(place)
		assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s : %s" % [tier, stats])


func test_tiers_switch_scene_effects() -> void:
	Graphics.apply("bas")
	Graphics.apply_to_scene(place)
	var environment := (place.get_node("Lumieres/Ambiance") as WorldEnvironment).environment
	assert_false(environment.glow_enabled)
	assert_false((place.get_node("Lumieres/Torche0") as OmniLight3D).shadow_enabled)
	Graphics.apply("haut")
	Graphics.apply_to_scene(place)
	assert_true(environment.glow_enabled)
	assert_true((place.get_node("Lumieres/Torche0") as OmniLight3D).shadow_enabled)
	assert_false((place.get_node("Lumieres/Torche2") as OmniLight3D).shadow_enabled, "seules les torches marquées")
	# Mesure S24 : l'ombre en cube (six passes) faisait passer le niveau haut à 916 000 triangles.
	assert_eq((place.get_node("Lumieres/Torche0") as OmniLight3D).omni_shadow_mode, OmniLight3D.SHADOW_DUAL_PARABOLOID)


func test_column_blocks_the_player() -> void:
	place.player.global_position = Vector3(-5.0, 0, 3.0)
	place.player.forced_input = Vector2(0, 1)
	await wait_physics_frames(90)
	assert_true(place.player.global_position.z > -0.5 + 0.85, "arrêté devant la colonne (z = %s)" % place.player.global_position.z)


func test_wall_blocks_the_player() -> void:
	place.player.forced_input = Vector2(0, -1)
	await wait_physics_frames(120)
	assert_true(place.player.global_position.z < 13.0, "reste dans la salle")


func test_capture_copies_player() -> void:
	place.player.global_position = Vector3(1, 0, 2)
	place.player.set_facing(0.5)
	var target := GameState.new()
	place.capture(target)
	assert_eq(target.position, Vector3(1, 0, 2))
	assert_eq(target.yaw, 0.5)
	assert_eq(target.place, "salle_du_trone")


## Bug du 9 décembre (capture noire) : au départ, la caméra passait derrière le mur sud.
func test_camera_stays_inside_the_room() -> void:
	await wait_physics_frames(5)
	var at := place.camera_rig.camera.global_position
	var half := place.layout.size / 2.0
	assert_true(absf(at.x) < half.x and absf(at.z) < half.z and at.y < place.layout.size.y,
		"caméra dans la salle : %s" % at)
	for yaw in [PI / 2, PI, -PI / 2]:
		place.camera_rig.rotate_by(yaw - place.camera_rig.yaw)
		await wait_physics_frames(3)
		at = place.camera_rig.camera.global_position
		assert_true(absf(at.x) < half.x and absf(at.z) < half.z, "caméra tournée de %s : %s" % [yaw, at])
