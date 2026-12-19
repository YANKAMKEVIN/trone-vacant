extends GutTest
## Plan 16/20, vague 1 : la colonne des commandes survit aux secousses, la liste reste sous la
## barre du haut, et l'entraînement ne recouvre plus le quart de l'écran.


func after_each() -> void:
	get_tree().paused = false


func test_shake_keeps_the_command_column_framing() -> void:
	var stage := BattleStage2D.new()
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	add_child_autofree(stage)
	stage.build(Battle.create(BattleCatalog.shared(), "essai_gardes", 1))
	stage.camera.h_offset = 0.8
	stage.rest_offset = 0.8
	stage.speed = 10.0
	stage.shake(0.1)
	await wait_seconds(0.2)
	assert_almost_eq(stage.camera.h_offset, 0.8, 0.001, "le cadrage revient, pas le zéro")


func test_long_list_scrolls_inside_its_room() -> void:
	var panel := ActionPanel.new()
	add_child_autofree(panel)
	var entries: Array[Dictionary] = []
	for i in 8:
		entries.append({"label": "Technique %d" % i, "detail": "Effet", "enabled": true,
			"kind": "technique", "id": str(i)})
	panel.show_list(entries)
	panel.list_room = 500.0
	await wait_process_frames(2)
	assert_lte(panel.get_combined_minimum_size().y, 520.0, "la liste ne monte pas sous la barre")
	assert_eq(panel.list_buttons().size(), 8, "toutes les lignes restent")


func test_practice_bar_is_one_low_band() -> void:
	var practice := PracticeScreen.new()
	practice.painted = true
	add_child_autofree(practice)
	practice.start("attaque")
	await wait_process_frames(4)
	var bar := practice.find_child("Bandeau", true, false) as Control
	assert_not_null(bar)
	assert_lte(bar.get_global_rect().end.y, 200.0, "moins d'un cinquième de l'écran")
	assert_true(practice.scene.hud.practice)
	practice.close()
