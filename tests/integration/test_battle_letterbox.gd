extends GutTest
## Point 40 : bandes noires autour d'une attaque liée.
var _flags: Dictionary

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags

func make_stage() -> BattleStage:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.start()
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return stage

func test_bars_slide_in_then_leave() -> void:
	var stage := make_stage()
	var layer := BattleLetterbox.open(stage)
	assert_not_null(layer)
	assert_lt(layer.layer, 1, "sous l'interface")
	var view := stage.get_viewport().get_visible_rect().size
	await wait_seconds(0.5)
	var top := layer.get_node("Haut") as ColorRect
	var bottom := layer.get_node("Bas") as ColorRect
	assert_almost_eq(top.position.y, 0.0, 0.5, "bande du haut posée")
	assert_almost_eq(bottom.position.y + bottom.size.y, view.y, 0.5, "bande du bas posée")
	assert_gt(top.size.y, 0.0)
	BattleLetterbox.close(stage)
	await wait_seconds(0.6)
	assert_false(layer.visible, "refermées")

func test_reopening_reuses_the_same_layer() -> void:
	var stage := make_stage()
	var a := BattleLetterbox.open(stage)
	BattleLetterbox.close(stage)
	var b := BattleLetterbox.open(stage)
	assert_same(a, b)
	await wait_seconds(0.4)

func test_reduced_motion_fades_without_sliding_and_2d_has_none() -> void:
	var stage := make_stage()
	stage.reduced_motion = true
	var layer := BattleLetterbox.open(stage)
	assert_eq((layer.get_node("Haut") as ColorRect).position.y, 0.0, "déjà en place")
	await wait_seconds(0.4)
	var flat := BattleStage2D.new()
	assert_false(BattleLetterbox.enabled(flat))
	flat.free()
