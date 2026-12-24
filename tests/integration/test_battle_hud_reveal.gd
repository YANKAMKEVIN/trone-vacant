extends GutTest
## Point 78 : l'interface du combat apparaît par étapes, et jamais avec les mouvements réduits.

var _cap: int


func before_each() -> void:
	_cap = Engine.max_fps
	Engine.max_fps = 60


func after_each() -> void:
	Engine.max_fps = _cap


func test_interface_fades_in_by_steps_then_stays_fully_visible() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 1.0)
	add_child_autofree(scene)
	await wait_process_frames(2)
	var items := BattleHudReveal.groups(scene.hud)
	assert_eq(items.size(), 3)
	assert_lt(items[0].modulate.a, 1.0, "l'ordre des tours n'est pas encore là")
	assert_lt(items[2].modulate.a, items[0].modulate.a + 0.001, "les fiches viennent en dernier")
	# Au choix du joueur : la mise en garde décale le premier tour, une durée fixe tombait dans son fondu.
	assert_true(await wait_until(func() -> bool: return scene.hud.actions.visible, 20.0))
	await wait_seconds(0.5)
	for item in items:
		assert_almost_eq(item.modulate.a, 1.0, 0.01, "%s posé" % item.name)


func test_reduced_motion_shows_everything_at_once() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 1.0)
	add_child_autofree(scene)
	await wait_process_frames(1)
	scene.stage.reduced_motion = true
	assert_eq(BattleHudReveal.play(scene.hud), 0.0)
	for item in BattleHudReveal.groups(scene.hud):
		assert_eq(item.modulate.a, 1.0)


func test_a_defense_reaction_takes_over_the_opacities() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 1.0)
	add_child_autofree(scene)
	await wait_process_frames(1)
	BattleHudReveal.play(scene.hud)
	var tweens: Array = scene.hud.get_meta(BattleHudReveal.META)
	scene.hud.reaction(true)
	assert_false(scene.hud.has_meta(BattleHudReveal.META), "apparition terminée")
	for t: Tween in tweens:
		assert_false(t.is_valid(), "aucun fondu ne repassera derrière la réaction")
	assert_almost_eq(scene.hud._plate_layer.modulate.a, UiTokens.size("combat_plaque_dim"), 0.01,
		"la plaque prend l'atténuation de la réaction")
	scene.hud.reaction(false)
