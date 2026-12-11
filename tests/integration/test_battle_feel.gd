extends GutTest
## Sensation et confort du combat : ralenti toujours rendu, mouvements réduits respectés,
## bouton de vitesse gardé, bilan de fin fermé d'un toucher.


func after_each() -> void:
	Engine.time_scale = 1.0
	DirAccess.remove_absolute(BattleSettings.PATH)


func _scene() -> BattleScene:
	var scene := BattleScene.create("essai_gardes", 3, "avantage", false, 1.0)
	add_child_autofree(scene)
	return scene


func test_slow_motion_ends_by_itself_and_on_exit() -> void:
	var scene := _scene()
	scene.stage.speed = 1.0
	scene.stage.slow_motion(0.3, 0.1)
	assert_almost_eq(Engine.time_scale, 0.3, 0.001)
	await get_tree().create_timer(0.2, true, false, true).timeout
	assert_eq(Engine.time_scale, 1.0, "rendu après sa durée réelle")
	scene.stage.slow_motion(0.3, 5.0)
	scene.free()
	assert_eq(Engine.time_scale, 1.0, "rendu si le combat disparaît")


func test_reduced_motion_skips_shake_and_slow_motion() -> void:
	var scene := _scene()
	scene.stage.reduced_motion = true
	scene.stage.slow_motion(0.3, 1.0)
	scene.stage.shake(0.5)
	assert_eq(Engine.time_scale, 1.0)
	assert_eq(scene.stage.camera.h_offset, 0.0)


func test_speed_button_cycles_and_is_kept() -> void:
	var scene := _scene()
	var button: Button = scene.hud.get_node("Vitesse")
	assert_eq(button.text, "×1")
	button.pressed.emit()
	assert_eq(button.text, "×1,5")
	assert_eq(scene.stage.speed, 1.5)
	assert_eq(BattleSettings.load_from().speed(), 1.5, "gardée pour le prochain combat")


func test_results_panel_lists_team_and_closes_on_tap() -> void:
	var catalog := BattleCatalog.shared()
	var results := {"resultat": "victoire", "tours": 7, "equipe": [
		{"id": "kame", "pv": 120, "pv_max": 230}, {"id": "alma", "pv": 0, "pv_max": 180}],
		"bestiaire": {"garde_essomba": ["foudre"]}}
	var panel := ResultsPanel.create(results, catalog, ["garde_essomba", "porte_brandon"])
	add_child_autofree(panel)
	var texts: Array = panel.find_children("*", "Label", true, false).map(
		func(l: Label) -> String: return l.text)
	assert_has(texts, "VICTOIRE")
	assert_has(texts, "En 7 tours")
	assert_has(texts, "120 / 230 PV")
	assert_has(texts, "Faible : Foudre")
	watch_signals(panel)
	panel.button.pressed.emit()
	assert_signal_emitted(panel, "closed")
	assert_eq(panel.button.text, "CONTINUER")


func test_scripted_moment_waits_for_the_story_line() -> void:
	var scene := BattleScene.create("essai_imperdable", 5, "normal", true, 60.0)
	var heard: Array[String] = []
	scene.script_pause = func(id: String) -> void:
		heard.append(id)
		await get_tree().create_timer(0.05).timeout
	add_child_autofree(scene)
	watch_signals(scene)
	for i in 3000:
		if get_signal_emit_count(scene, "finished") > 0:
			break
		await wait_physics_frames(2)
	assert_signal_emitted_with_parameters(scene, "scripted", ["etincelle_alma"])
	assert_eq(heard, ["etincelle_alma"], "la réplique est jouée une fois, combat en pause")
	assert_eq(scene.battle.outcome, "victoire", "imperdable")


## Lot A2 : une frappe d'humain attend l'élan de son clip (anticipation lisible) avant de fondre
## sur sa cible ; l'impact tombe au coup du clip.
func test_a_strike_waits_for_its_clip_windup() -> void:
	var scene := _scene()
	await get_tree().process_frame
	var ally: Combatant = scene.battle.side_of(Combatant.ALLY)[0]
	var foe: Combatant = scene.battle.side_of(Combatant.ENEMY)[0]
	var lead := scene.director._gesture(ally.uid, "melee", foe.uid)
	var usage := "frappe_" + ally.weapon if CombatClips.impact_of("frappe_" + ally.weapon) > 0.0 \
		else "frappe"
	assert_almost_eq(lead, maxf(0.28, CombatClips.impact_of(usage)), 0.001,
		"l'impact arrive au coup du clip")
	assert_gt(lead, 0.5, "anticipation lisible (plus d'une demi-seconde)")
