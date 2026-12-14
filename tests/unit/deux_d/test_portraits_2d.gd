extends GutTest
## Portraits des dialogues en 2D : Kamé à gauche, les autres à droite, une expression par humeur.


func test_every_mood_has_a_painted_expression() -> void:
	var settings := PortraitData2D.data()
	for mood: String in DialogueCut.shared().get("humeurs", {}):
		assert_true((settings["humeurs"] as Dictionary).has(mood), "humeur %s sans expression" % mood)
	assert_eq(PortraitData2D.problems(), PackedStringArray())


func test_kame_speaks_on_the_left_and_the_others_on_the_right() -> void:
	assert_true(PortraitData2D.is_left("kame"))
	assert_true(PortraitData2D.is_left("kame_adulte"))
	assert_false(PortraitData2D.is_left("fatou"))
	assert_false(PortraitData2D.is_left("sekou"))


func test_expression_cell_follows_the_grid_order() -> void:
	assert_eq(PortraitData2D.cell_of("neutre"), 0)
	assert_eq(PortraitData2D.cell_of(PortraitData2D.expression_of("colere")), 2)
	assert_eq(PortraitData2D.expression_of("inconnue"), "neutre")


func test_no_portrait_without_a_painting() -> void:
	assert_eq(PortraitData2D.file_of("personne"), "")


## Demande de Kevin (14/12) : le visage de celui qui parle est toujours là. Les voix encore à peindre
## sont nommées dans `sans_visage` ; une nouvelle voix sans visage fait échouer ce test.
func test_every_speaker_of_the_2d_story_has_a_face() -> void:
	var settings := PortraitData2D.data()
	for file in DirAccess.get_files_at("res://data/recit/scenes"):
		if not (file.begins_with("prologue") or file.begins_with("ch1_") or file.begins_with("ch2_")):
			continue
		for who: String in _voices(DataFile.load_dict("res://data/recit/scenes/" + file)):
			if who in (settings.sans_visage as Array):
				continue
			assert_ne(PortraitData2D.file_of(PortraitData2D.figure_of(who, {})), "", "%s : %s sans visage" % [file, who])


func test_grown_ups_show_their_grown_face() -> void:
	var after := {"chapitre1.fini": true}
	assert_eq(PortraitData2D.figure_of("kame", {}), "kame")
	assert_eq(PortraitData2D.figure_of("kame", after), "kame_adulte")
	assert_eq(PortraitData2D.figure_of("tidiane", after), "tidiane_adulte")


func test_the_face_sits_on_the_panel_on_the_speaker_side() -> void:
	var layer := CanvasLayer.new()
	add_child_autofree(layer)
	var panel := DialoguePanel.new()
	layer.add_child(panel)
	var portrait := DialoguePortrait.new(panel)
	layer.add_child(portrait)
	await wait_process_frames(2)
	panel.visible = true
	portrait.present({"dit": "kame", "texte": "Alma !"})
	await wait_seconds(0.4)
	var middle := panel.box.position.x + panel.box.size.x / 2.0
	assert_true(portrait.visible)
	assert_lt(portrait._frame.position.x + portrait._frame.size.x, middle, "Kamé à gauche")
	portrait.present({"dit": "sekou", "texte": "Frappe."})
	await wait_seconds(0.4)
	assert_gt(portrait._frame.position.x, middle, "les autres à droite")
	assert_almost_eq(portrait._frame.position.y + portrait._frame.size.y, panel.box.position.y, 4.0)
	portrait.present({"dit": "", "texte": "La nuit tombe."})
	assert_false(portrait.visible, "une narration n'a pas de visage")


func _voices(node: Variant) -> Array[String]:
	var out: Array[String] = []
	if node is Dictionary:
		if (node as Dictionary).get("dit", "") is String and not str((node as Dictionary).get("dit", "")).is_empty():
			out.append(str(node["dit"]))
		for value: Variant in (node as Dictionary).values():
			out.append_array(_voices(value))
	elif node is Array:
		for value: Variant in node:
			out.append_array(_voices(value))
	return out
