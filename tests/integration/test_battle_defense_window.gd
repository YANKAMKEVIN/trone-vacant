extends GutTest
## La fenêtre d'esquive et de parade au toucher ([DefenseWindow]) et le coup ennemi gardé dans le
## vrai combat ([DefenseTurn]) : un toucher pile à l'impact pare parfaitement, un toucher sur
## ESQUIVE esquive, sans toucher le coup porte, et le bot qui pare finit le combat.


func _window() -> DefenseWindow:
	var view := DefenseWindow.new()
	view.size = Vector2(1920, 1080)
	add_child_autofree(view)
	return view


func _touch(view: DefenseWindow, at: Vector2) -> void:
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = at
	view._gui_input(touch)


func test_touch_at_impact_is_a_perfect_parry() -> void:
	var view := _window()
	view.open([Vector2(500, 400)] as Array[Vector2], 0.1)
	assert_true(view.is_open())
	_touch(view, Vector2(900, 500))
	var judged: Dictionary = await view.resolve()
	assert_eq(judged["toucher"], "parade", "toucher ailleurs que sur ESQUIVE : parade")
	assert_eq(judged["resultat"], "parade_parfaite")
	assert_false(view.is_open())


func test_touch_on_dodge_button_dodges() -> void:
	var view := _window()
	view.open([Vector2(500, 400)] as Array[Vector2], 0.1)
	_touch(view, view._dodge_center())
	_touch(view, Vector2(900, 500))
	var judged: Dictionary = await view.resolve()
	assert_eq(judged["toucher"], "esquive", "le premier toucher seul compte")
	assert_eq(judged["resultat"], "esquive")


func test_no_touch_lets_the_hit_land() -> void:
	var view := _window()
	view.open([] as Array[Vector2], 0.05)
	var judged: Dictionary = await view.resolve()
	assert_eq(judged["resultat"], "rate")


func test_touch_far_too_early_misses() -> void:
	var view := _window()
	view.open([] as Array[Vector2], 0.6)
	_touch(view, Vector2(900, 500))
	await wait_seconds(0.45)
	var judged: Dictionary = await view.resolve()
	assert_eq(judged["resultat"], "rate")
	assert_lt(float(judged["ecart_s"]), 0.0, "trop tôt")


func test_left_handed_buttons_move_to_the_left() -> void:
	var view := _window()
	assert_gt(view._parry_center().x, 960.0)
	view.left_handed = true
	assert_lt(view._parry_center().x, 960.0)


func test_bot_parrying_every_blow_finishes_the_fight() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "normal", true, 8.0)
	scene.bot_defense = "parade"
	add_child_autofree(scene)
	watch_signals(scene)
	for i in 4000:
		if get_signal_emit_count(scene, "finished") > 0:
			break
		await wait_physics_frames(2)
	assert_signal_emitted(scene, "finished")
	var defended: Array = scene.battle.log.filter(func(d: Dictionary) -> bool: return d.has("defense"))
	assert_gt(defended.size(), 0, "des coups ont été gardés")
	assert_true(defended.all(func(d: Dictionary) -> bool: return d["defense"] == "parade_parfaite"),
		str(defended))


func test_ground_blow_tap_anywhere_jumps() -> void:
	var view := _window()
	view.open([Vector2(500, 400)] as Array[Vector2], 0.1, 0.0, true)
	_touch(view, Vector2(900, 500))
	var judged: Dictionary = await view.resolve()
	assert_eq(judged["toucher"], "saut", "coup au sol : toucher ailleurs saute")
	assert_eq(judged["resultat"], "saut")


func test_ground_blow_has_a_jump_button() -> void:
	var view := _window()
	view.open([Vector2(500, 400)] as Array[Vector2], 0.1, 0.0, true)
	_touch(view, view._jump_center())
	var judged: Dictionary = await view.resolve()
	assert_eq(judged["toucher"], "saut")
	assert_gt(view._parry_center().distance_to(view._jump_center()),
		DefenseWindow.PARRY_RADIUS * 1.15 + DefenseWindow.JUMP_RADIUS * 0.5,
		"SAUTER ne chevauche pas PARADE")


func test_feint_hides_the_ring_until_the_real_blow() -> void:
	var view := _window()
	view.open([Vector2(500, 400)] as Array[Vector2], 0.7, 0.5)
	assert_gt(view._ring_from_us, Time.get_ticks_usec() + 400_000, "pas de cercle pendant la feinte")
	_touch(view, Vector2(900, 500))
	await wait_seconds(0.6)
	var judged: Dictionary = await view.resolve()
	assert_eq(judged["resultat"], "rate", "parer pendant la feinte, c'est trop tôt")


func test_jumping_a_normal_blow_is_not_a_defense() -> void:
	assert_false(BattleDefense.fits("saut", "coup"), "on ne saute pas un coup d'arme")
	assert_false(BattleDefense.fits("parade", "sol"), "on ne pare pas une onde au sol")
	assert_true(BattleDefense.fits("saut", "sol"))


func test_window_under_canvas_layer_covers_the_screen() -> void:
	# Bug trouvé en QA 2D : posée sous la couche d'interface du combat, la fenêtre restait à
	# 0 × 0 (ancres sans décalages) et ne recevait aucun toucher : ESQUIVE et PARADE étaient mortes.
	var layer := CanvasLayer.new()
	add_child_autofree(layer)
	var view := DefenseWindow.new()
	layer.add_child(view)
	await wait_frames(2)
	assert_gt(view.size.x, 100.0, "la fenêtre de défense couvre l'écran")
	assert_gt(view.size.y, 100.0)


func test_window_texts_fade_out_after_the_verdict() -> void:
	assert_eq(DefenseWindow.fade(true, 5_000_000, 0), 1.0, "ouverte : opaque")
	assert_almost_eq(DefenseWindow.fade(false, 1_000_000, 1_130_000), 0.5, 0.001)
	assert_eq(DefenseWindow.fade(false, 2_000_000, 1_000_000), 0.0, "jugée depuis longtemps : éteinte")
