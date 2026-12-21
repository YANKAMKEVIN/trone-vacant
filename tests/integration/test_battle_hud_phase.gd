extends GutTest
## Points 69 et 75 : l'interface s'efface à demi pendant une action, revient au choix.

func _scene() -> BattleScene:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 1.0)
	add_child_autofree(scene)
	return scene

func test_action_dims_team_cards_and_order_then_choice_restores_them() -> void:
	var scene := _scene()
	await wait_seconds(1.2)  # apparition de l'interface terminée
	BattleHudReveal.settle(scene.hud)
	var target := BattleHudPhase.set_phase(scene.hud, "action")
	assert_lt(target, 1.0)
	await wait_seconds(0.4)
	for item in BattleHudPhase.parts(scene.hud):
		assert_almost_eq(item.modulate.a, target, 0.02, "%s atténué" % item.name)
	assert_eq(BattleHudPhase.set_phase(scene.hud, "choix"), 1.0)
	await wait_seconds(0.4)
	for item in BattleHudPhase.parts(scene.hud):
		assert_almost_eq(item.modulate.a, 1.0, 0.02, "%s revenu" % item.name)

func test_reveal_keeps_control_while_it_runs() -> void:
	var scene := _scene()
	await wait_process_frames(2)
	if not scene.hud.has_meta(BattleHudReveal.META):
		pending("apparition déjà finie")
		return
	var before := scene.hud.order_bar.modulate.a
	BattleHudPhase.set_phase(scene.hud, "action")
	assert_false(scene.hud.has_meta(BattleHudPhase.META), "aucun tween de phase pendant l'apparition")
	assert_almost_eq(scene.hud.order_bar.modulate.a, before, 0.2)
