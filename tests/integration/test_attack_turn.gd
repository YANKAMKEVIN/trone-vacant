extends GutTest
## Parcours réel : choisir une action, toucher chaque impact, puis laisser le tour suivant.


func test_two_hit_attack_records_two_inputs_and_resolves_only_once() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false)
	scene.battle.find("kame").weapon = "sabre"
	scene.stage.speed = 8.0
	add_child_autofree(scene)
	await wait_until(func() -> bool: return scene.hud.actions.visible, 5.0)
	var count := [0]
	scene.attack_view.opened.connect(func() -> void: count[0] += 1)
	scene.hud.decided.emit(BattleAction.make("technique", "kame", "frapper_sabre", ["garde_essomba#1"]))
	for i in 600:
		if scene.attack_view.is_open() and Time.get_ticks_usec() >= scene.attack_view._impact_us:
			scene.attack_view.press()
		if not scene.battle.log.is_empty():
			break
		await wait_physics_frames(1)
	assert_eq(count[0], 2)
	assert_eq(scene.battle.log.size(), 1)
	var grades := str(scene.battle.log[0].get("timing", "")).split(",")
	assert_eq(grades.size(), 2)
	assert_false("rate" in grades)
	assert_lt(scene.battle.find("garde_essomba#1").hp, scene.battle.find("garde_essomba#1").max_hp)
	await wait_until(func() -> bool: return scene.hud.actions.visible, 5.0)


func test_auto_mode_needs_no_offensive_input() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false)
	scene.defense_mode = "auto"
	scene.stage.speed = 20.0
	add_child_autofree(scene)
	await wait_until(func() -> bool: return scene.hud.actions.visible, 5.0)
	scene.hud.decided.emit(BattleAction.make("technique", "kame", "frapper_lance", ["garde_essomba#1"]))
	await wait_until(func() -> bool: return not scene.battle.log.is_empty(), 5.0)
	assert_false(scene.attack_view.is_open())
	assert_false(scene.battle.log[0].has("timing"))
	await wait_until(func() -> bool: return scene.hud.actions.visible, 5.0)


func test_linked_attack_announces_its_timing_before_the_cinematic_impact() -> void:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false)
	scene.stage.speed = 8.0
	add_child_autofree(scene)
	await wait_until(func() -> bool: return scene.hud.actions.visible, 5.0)
	scene.battle.find("kame").imprint = "foudre"
	scene.battle.find("kame").energy = 100
	scene.battle.find("alma").energy = 100
	var count := [0]
	scene.attack_view.opened.connect(func() -> void: count[0] += 1)
	scene.hud.decided.emit(BattleAction.make("technique", "kame", "lance_d_orage", ["garde_essomba#1"]))
	for i in 600:
		if scene.attack_view.is_open() and Time.get_ticks_usec() >= scene.attack_view._impact_us:
			scene.attack_view.press()
		if not scene.battle.log.is_empty():
			break
		await wait_physics_frames(1)
	assert_eq(count[0], 1)
	assert_true(scene.battle.log[0].get("timing", "") in ["parfait", "bien"])
	assert_lt(scene.battle.find("alma").energy, 100)
	await wait_until(func() -> bool: return scene.hud.actions.visible or scene.battle.outcome != "", 5.0)
