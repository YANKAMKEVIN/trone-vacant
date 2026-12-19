extends GutTest
## Lisibilité des combats 2D (QA du 16/12, M5 et M13) : projectiles sans disque noir, rangs serrés
## sur deux lignes, plaques près des têtes, textes contrastés, particules mesurées.


func _stage(id: String) -> BattleStage2D:
	var stage := BattleStage2D.new()
	stage.frame_for(MapLayout2D.load_place("foret_brumes").data.fond_combat)
	add_child_autofree(stage)
	stage.build(Battle.create(BattleCatalog.shared(), id, 1))
	return stage


func test_sling_stone_and_arrows_are_not_black_on_the_unlit_field() -> void:
	var fx := BattleFx2D.new()
	add_child_autofree(fx)
	var stone := fx._orb("pierre", 0.1, Color.WHITE)
	autofree(stone)
	stone.material_override = StandardMaterial3D.new()  # comme [method BattleFx.travel]
	fx._finish_orb(stone)
	assert_eq((stone.material_override as StandardMaterial3D).shading_mode, BaseMaterial3D.SHADING_MODE_UNSHADED)
	var arrow := MeshInstance3D.new()
	autofree(arrow)
	arrow.mesh = ArmamentMesh.arrow()
	fx._finish_orb(arrow)
	for i in arrow.mesh.get_surface_count():
		var mat := arrow.get_surface_override_material(i) as StandardMaterial3D
		assert_eq(mat.shading_mode, BaseMaterial3D.SHADING_MODE_UNSHADED)
		assert_eq((arrow.mesh.surface_get_material(i) as StandardMaterial3D).shading_mode,
			BaseMaterial3D.SHADING_MODE_PER_PIXEL, "le maillage du 3D n'est pas touché")


func test_bursts_are_thinner_than_in_3d() -> void:
	var flat := BattleFx2D.new()
	var deep := BattleFx.new()
	add_child_autofree(flat)
	add_child_autofree(deep)
	for kind: String in ["eclat_lourd", "flammes"]:
		assert_lt(flat._burst(kind, Vector3.ZERO, Color.WHITE).amount,
			deep._burst(kind, Vector3.ZERO, Color.WHITE).amount, kind)


func test_crowded_rank_stands_on_two_lines() -> void:
	assert_eq(RankSpacing2D.rows([1.0, 3.0], [0.9, 0.9]), [], "des corps à l'aise restent en ligne")
	var d := RankSpacing2D.rows([1.1, 1.9, 2.7, 3.5], [1.6, 1.6, 1.6, 1.6])
	assert_eq(d.size(), 4)
	for i in range(1, d.size()):
		assert_ne(d[i], d[i - 1], "deux voisins ne sont pas à la même profondeur")
	var stage := _stage("ch10_bergeries_2")
	var feet: Array = stage._figures.keys().filter(func(uid: String) -> bool: return stage.figure(uid).position.x > 0.0) \
		.map(func(uid: String) -> float: return stage.camera.unproject_position(stage.figure(uid).global_position).y)
	assert_gt(float(feet.max()) - float(feet.min()), 30.0, "les lycaons ne sont plus en file sur une ligne")


func test_plate_anchor_follows_the_painted_head() -> void:
	var stage := _stage("ch10_bergeries_2")
	for uid: String in stage._figures:
		var sprite := stage.figure(uid).get_node("Peint") as Sprite3D
		var top := Painted2D.top_height(sprite)
		assert_between(top, 0.3, float(stage.figure(uid).get_meta("taille")) * 1.25, uid)
		if sprite.get_meta("figure", "") == "lycaon_neiges":
			assert_lt(stage.head_on_screen(uid, 0.25).distance_to(stage.camera.unproject_position(
				stage.figure(uid).global_position)), 260.0, "la plaque reste près de la bête")


func test_close_heads_get_narrow_plates_not_a_staircase() -> void:
	var anchors: Array[Vector2] = [Vector2(1500, 500), Vector2(1700, 500), Vector2(2200, 500)]
	var widths := PlateDock.widths_for(anchors, 250.0, 16.0)
	assert_eq(widths, [184.0, 184.0, 250.0] as Array[float])
	var sizes: Array[Vector2] = []
	for w in widths:
		sizes.append(Vector2(w, 90))
	var rects := PlateLayout.arrange(anchors, sizes, Rect2(0, 100, 2340, 700), 16.0)
	for i in rects.size():
		assert_almost_eq(rects[i].end.y, 500.0, 0.5, "posée sur la tête")


func test_scene_plates_sit_on_their_heads() -> void:
	var scene := BattleScene.create("ch5_camp", 3, "normal", false, 60.0)
	add_child_autofree(scene)
	await wait_physics_frames(4)
	for i in 3:
		scene.hud._process(0.0)
		await wait_physics_frames(1)
	for uid: String in scene.hud._plates:
		var plate: EnemyPlate = scene.hud._plates[uid]
		assert_eq(plate._name.text, scene.battle.find(uid).display_name, "nom entier")
		assert_false(plate._has_point(Vector2(plate.size.x * 0.5, -40)), "la zone transparente ne vole pas le doigt")


func test_big_texts_have_an_outline_and_cues_a_backing() -> void:
	var label := Label.new()
	autofree(label)
	CombatUi.outlined(label)
	assert_gte(label.get_theme_constant("outline_size"), 10)
	var font := UiStyle.font(UiStyle.BOLD_FONT)
	var box := DefenseWindow.cue_panel(font, 34, ["PAREZ", "ENCHAÎNEMENT 1 / 1", ""], Vector2(1000, 128))
	assert_true(box.has_point(Vector2(1000, 120)))
	assert_lt(box.size.y, 3.0 * 50.0 + 16.0, "seulement les lignes écrites")
