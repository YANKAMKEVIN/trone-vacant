extends GutTest
## Le combat jouable : l'interface propose ce que permet la logique, le joueur décide au
## toucher, et un combat entier se joue jusqu'à sa fin (IA des deux côtés, animations
## accélérées). C'est le parcours automatisé du jalon combat.

const SPEED: float = 60.0


func _scene(autoplay: bool, encounter: String = "essai_gardes") -> BattleScene:
	var scene := BattleScene.create(encounter, 3, "avantage", autoplay, SPEED)
	add_child_autofree(scene)
	return scene


func _wait_for_player(scene: BattleScene) -> void:
	for i in 600:
		if scene.battle.current != null and scene.battle.current.is_ally() \
				and scene.hud.actions.visible:
			return
		await wait_physics_frames(1)
	fail_test("le tour du joueur n'est jamais venu")


func test_whole_fight_plays_to_the_end() -> void:
	var scene := _scene(true)
	watch_signals(scene)
	for i in 3000:
		if not scene.battle.outcome.is_empty() and get_signal_emit_count(scene, "finished") > 0:
			break
		await wait_physics_frames(2)
	assert_signal_emitted(scene, "finished")
	assert_true(scene.battle.outcome in ["victoire", "defaite"], scene.battle.outcome)
	assert_true(scene.battle.log.size() > 4, "des décisions ont été prises")


func test_player_strikes_by_touching_action_then_target_twice() -> void:
	var scene := _scene(false)
	await _wait_for_player(scene)
	var hud := scene.hud
	var actor := scene.battle.current
	assert_eq(actor.uid, "kame", "avantage : l'équipe commence")
	var labels: Array = hud.actions.command_buttons().map(func(b: Node) -> String:
		return String(b.get_meta("label")))
	assert_eq(labels, ["Frapper", "Techniques", "Posture", "Objets"])
	watch_signals(hud)
	hud.actions.command_pressed.emit("frapper")
	assert_eq(hud.prompt.text, "TOUCHE LA CIBLE")
	var choices := hud.menu.target_choices(actor, "technique", actor.strike_technique())
	assert_eq(hud._pending["picked"], [choices[0]], "une cible est proposée d'emblée")
	var target: String = choices[1]
	hud._on_target(target)
	assert_signal_not_emitted(hud, "decided", "toucher une autre cible déplace l'anneau")
	hud._on_target(target)
	assert_signal_emitted(hud, "decided", "toucher de nouveau la même cible valide")
	await wait_until(func() -> bool: return not scene.battle.log.is_empty(), 8.0)
	assert_eq(scene.battle.log[0]["targets"], [target])
	assert_lt(scene.battle.find(target).hp, scene.battle.find(target).max_hp)


func test_lists_show_costs_and_refusals_and_back_returns() -> void:
	var scene := _scene(false)
	await _wait_for_player(scene)
	var hud := scene.hud
	hud.actions.command_pressed.emit("techniques")
	var rows: Array = hud.actions.list_buttons()
	assert_gt(rows.size(), 1)
	var linked: Dictionary = rows[-1].get_meta("entry")
	assert_eq(linked["id"], "lance_d_orage")
	assert_true(rows[-1].disabled, "sans imprégnation Foudre")
	hud._on_back()
	await wait_physics_frames(1)
	assert_eq(hud.actions.command_buttons().size(), 4)


func test_turn_order_is_shown_and_starts_with_the_actor() -> void:
	var scene := _scene(false)
	await _wait_for_player(scene)
	var bar := scene.hud.order_bar
	await wait_physics_frames(2)
	var first: Control = bar.get_child(0)
	assert_eq(first.get_meta("uid"), scene.battle.current.uid)
	assert_gt(first.custom_minimum_size.x, (bar.get_child(1) as Control).custom_minimum_size.x,
		"celui qui agit est plus grand")
	assert_eq(bar.get_child_count(), int(scene.battle.catalog.rule("file_apercu", 8)))


func test_touch_targets_respect_the_bible() -> void:
	var scene := _scene(false)
	await _wait_for_player(scene)
	for b: Control in scene.hud.actions.command_buttons():
		assert_true(b.custom_minimum_size.y >= UiTokens.size("cible_min"), "≥ 128 px")


func test_battle_fits_every_tier_budget() -> void:
	var scene := _scene(false, "essai_capitaine")
	await wait_physics_frames(2)
	var budget := PerfBudget.load_default()
	var stats := SceneStats.collect(scene.stage)
	for tier in Graphics.tiers.order:
		assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s : %s" % [tier, stats])


## Lot A1 : l'interface laisse la scène aux personnages (moins d'un quart de l'écran) et ses
## cibles gardent 48 dp (128 px), bandeau d'équipe compris.
func test_interface_leaves_three_quarters_of_the_screen() -> void:
	var scene := _scene(false)
	await _wait_for_player(scene)
	await wait_physics_frames(20)
	var screen := scene.hud.get_viewport_rect().size
	var area := 0.0
	for r: Rect2 in scene.hud.footprint():
		area += r.get_area()
	gut.p("Interface : %.1f %% de l'écran %s" % [100.0 * area / (screen.x * screen.y), screen])
	assert_lt(area / (screen.x * screen.y), 0.25, "interface : %.0f %% de l'écran" % (100.0 * area / (screen.x * screen.y)))
	for card: Control in scene.hud._cards.values():
		assert_gte(card.size.y, UiTokens.size("cible_min"), "une carte se touche (soin, objet)")
		assert_gt(card.global_position.y, screen.y * 0.6, "le bandeau est en bas")
	for b: Control in scene.hud.actions.command_buttons():
		assert_gt(b.global_position.x, screen.x * 0.7, "les actions tiennent le bord droit")


## Lot A1 : au tour d'un allié, la caméra quitte le plan de base et se rapproche de lui.
func test_camera_comes_closer_to_the_ally_whose_turn_it_is() -> void:
	var scene := _scene(false)
	var base := scene.stage.camera.transform
	await _wait_for_player(scene)
	await wait_seconds(1.0)
	var feet := scene.stage.home_of(scene.battle.current.uid).origin
	assert_lt(scene.stage.camera.transform.origin.distance_to(feet), base.origin.distance_to(feet) - 0.2)
	assert_eq(scene.director.cam.shot, "tour")


## Lot A1 : une caméra qui traverserait un mur du lieu est ramenée devant lui.
func test_camera_is_pulled_in_front_of_a_wall() -> void:
	var stage := BattleStage.new()
	add_child_autofree(stage)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.2, 6, 6)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(-4.0, 0, 0)
	add_child_autofree(wall)
	await wait_physics_frames(2)
	var xf := Transform3D(Basis(), Vector3(-6.0, 1.5, 0)).looking_at(Vector3.ZERO, Vector3.UP)
	var safe := stage.clear_of_walls(xf, Vector3(-2.0, 1.5, 0))
	assert_gt(safe.origin.x, -4.0, "devant le mur")
	assert_lt(safe.origin.x, -3.0)
	var open := stage.clear_of_walls(xf, Vector3(-5.0, 1.5, 0))
	assert_eq(open.origin, xf.origin, "rien entre lui et la caméra : elle ne bouge pas")
