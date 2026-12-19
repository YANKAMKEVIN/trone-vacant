extends GutTest

func test_weakness_and_damage_do_not_overlap_when_both_hit_the_top_limit() -> void:
	var label := Label.new()
	label.text = "Faiblesse !"
	add_child_autofree(label)
	label.position = Vector2(300, 70)
	var extent := Vector2(65, label.get_combined_minimum_size().y)
	var at := BattleFloatLayout.separate(Vector2(315, 70), extent, [label], 1280)
	assert_false(Rect2(at, extent).intersects(Rect2(label.position, label.get_combined_minimum_size())))
	assert_gte(at.y, 70.0)

func test_right_edge_uses_the_free_space_on_the_left() -> void:
	var label := Label.new()
	label.text = "Faiblesse !"
	add_child_autofree(label)
	label.position = Vector2(1170, 70)
	var extent := Vector2(65, label.get_combined_minimum_size().y)
	var at := BattleFloatLayout.separate(label.position, extent, [label], 1280)
	assert_lt(at.x, label.position.x)
	assert_false(Rect2(at, extent).intersects(Rect2(label.position, label.get_combined_minimum_size())))


func test_final_position_preserves_plate_gap_after_clamping_and_float_separation() -> void:
	var label := Label.new()
	label.text = "Faiblesse !"
	add_child_autofree(label)
	label.position = Vector2(300, 130)
	var extent := Vector2(65, 44)
	var plate := Rect2(360, 190, 250, 70)
	var separated := BattleFloatLayout.separate(Vector2(315, 130), extent, [label], 1280)
	separated.y = maxf(separated.y, 140.0)
	var obstacles: Array[Rect2] = [plate, Rect2(label.position, label.get_combined_minimum_size())]
	var placed := BattleFloatLayout.finish(separated, extent, obstacles,
		Rect2(0, 140, 1280, 580), 36.0)
	var ink := Rect2(placed, extent).grow(12.0)
	assert_false(ink.intersects(plate.grow(24.0)), "24 px conservés après les deux autres contraintes")
	assert_false(ink.intersects(obstacles[1]))
	assert_true(Rect2(0, 140, 1280, 580).encloses(Rect2(placed, extent)))


func test_live_damage_labels_stay_clear_of_real_plates_while_rising() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 1.0)
	add_child_autofree(scene)
	await wait_process_frames(6)
	var hud := scene.hud
	hud.size = Vector2(1920, 1080)
	hud._layout()
	var enemy := scene.battle.side_of(Combatant.ENEMY)[0]
	hud.float_text(enemy.uid, "68")
	hud.float_text(enemy.uid, "Faiblesse !", "faiblesse")
	for frame in 60:
		await wait_process_frames(1)
		for label: Label in hud._float_layer.get_children():
			var ink := Rect2(label.position, label.get_combined_minimum_size()).grow(
				label.get_theme_constant("outline_size"))
			for plate: EnemyPlate in hud._plates.values():
				if plate.visible:
					assert_false(ink.intersects(plate.card_rect().grow(24)),
						"espace réel en montée, image %d" % frame)


func test_secondary_words_keep_2d_style_and_numeric_weakness_keeps_damage_priority() -> void:
	var stage_2d := BattleStage2D.new()
	autofree(stage_2d)
	var stage_3d := BattleStage.new()
	autofree(stage_3d)
	var original := UiStyle.label("Armure brisée", "titre", "combat_chiffre")
	autofree(original)
	var size_before := original.get_combined_minimum_size()
	var font_before := original.get_theme_font("font")
	BattleFloatLayout.style_3d(original, "mot", stage_2d)
	assert_eq(original.get_combined_minimum_size(), size_before)
	assert_eq(original.get_theme_font("font"), font_before)
	var damage := UiStyle.label("117", "titre", "combat_chiffre")
	autofree(damage)
	BattleFloatLayout.style_3d(damage, "faiblesse", stage_3d)
	assert_eq(damage.get_theme_font_size("font_size"), UiTokens.font_size("combat_chiffre"))
	assert_eq(damage.get_theme_font("font"), font_before)
