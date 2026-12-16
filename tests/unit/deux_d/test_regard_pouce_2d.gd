extends GutTest
## 2D : le pouce droit décale la vue (regarder plus loin) et la vue revient au relâchement.


func _stick() -> TouchStick:
	var stick := TouchStick.new()
	add_child_autofree(stick)
	stick.size = Vector2(1920, 1080)
	return stick


func _touch(stick: TouchStick, pressed: bool, at: Vector2) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 1
	e.pressed = pressed
	e.position = at
	stick._input(e)


func _drag(stick: TouchStick, to: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 1
	e.position = to
	e.relative = Vector2(10, 0)
	stick._input(e)


func test_right_thumb_drag_offsets_the_view_and_release_resets_it() -> void:
	var stick := _stick()
	_touch(stick, true, Vector2(1500, 600))
	_drag(stick, Vector2(1600, 600))
	assert_eq(stick.look_offset, Vector2(100, 0))
	_drag(stick, Vector2(2400, 600))
	assert_almost_eq(stick.look_offset.length(), TouchStick.LOOK_MAX, 0.01)
	assert_gt(stick.camera_turned, 0.0)
	_touch(stick, false, Vector2(2400, 600))
	assert_eq(stick.look_offset, Vector2.ZERO)


func test_disabling_the_stick_clears_the_look_offset() -> void:
	var stick := _stick()
	_touch(stick, true, Vector2(1500, 600))
	_drag(stick, Vector2(1600, 600))
	stick.set_enabled(false)
	assert_eq(stick.look_offset, Vector2.ZERO)


func test_gates_use_alma_figure_during_the_prologue() -> void:
	var d := DataFile.load_dict("res://data/deux_d/lieux/portes_veilleuses.json")
	assert_eq(str(d.get("figure_heros", {}).get("figure", "")), "alma")
	assert_true(Figure2D.has_art("alma"))


func test_mountain_paths_keep_kame_readable_on_screen() -> void:
	# Taille à l'écran (px par mètre) : plan × figures × zoom ; Kamé ne doit pas rapetisser en montant.
	for id in ["sentier_brumes", "foret_brumes", "sentier_falaises"]:
		var d := DataFile.load_dict("res://data/deux_d/lieux/%s.json" % id)
		var on_screen: float = float(d.plan.echelle[0]) * float(d.get("taille_figures", 1.0)) * float(d.get("zoom", 1.0))
		assert_gte(on_screen, 125.0, id)
