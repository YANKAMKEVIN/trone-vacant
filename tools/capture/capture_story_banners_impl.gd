extends RefCounted
## Une consigne complète en FR/EN et un objectif sur la largeur étroite de référence.

func run(tree: SceneTree) -> void:
	var folder := "res://build/captures/reference_2d/bandeaux"
	DirAccess.make_dir_recursive_absolute(folder)
	I18n.set_language("fr")
	for item: Array in cases():
		var view := SubViewport.new()
		view.size = Vector2i(int(item[2]), 540)
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		tree.root.add_child(view)
		var background := ColorRect.new()
		background.color = UiTokens.color("NUIT")
		background.size = Vector2(view.size)
		view.add_child(background)
		var banner := StoryBanner.new()
		view.add_child(banner)
		banner.set_process(false)
		banner._show({"texte": item[1], "objectif": item[3]})
		for frame in 20:
			await tree.process_frame
		await RenderingServer.frame_post_draw
		var panel := banner.current.get_global_rect()
		if not Rect2(Vector2.ZERO, Vector2(view.size)).encloses(panel):
			push_error("Bandeau hors écran : " + str(item[0]))
			tree.quit(1)
			return
		view.get_texture().get_image().save_png(folder + "/" + str(item[0]) + ".png")
		view.queue_free()
		await tree.process_frame
	print("BANDEAUX NATIFS : quatre vues cadrées, FR/EN, audio Dummy")
	tree.quit()


func cases() -> Array:
	var scene := JSON.parse_string(FileAccess.get_file_as_string(
		"res://data/recit/scenes/ch1_06_epreuve.json")) as Dictionary
	var french := ""
	for step: Dictionary in scene.etapes:
		if step.has("notification"):
			french = str(step.notification)
	var english := JSON.parse_string(FileAccess.get_file_as_string(
		"res://data/i18n/en/recit/scenes/ch1_06_epreuve.json")) as Dictionary
	return [["consigne_fr", french, 1170, false],
		["consigne_en", str(english[french]), 1170, false],
		["consigne_etroite", french, 960, false],
		["objectif_etroit", "Tenir le gué avec Alma", 960, true]]
