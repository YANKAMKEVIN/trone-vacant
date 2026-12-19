extends RefCounted
## Même roi, même caméra : comparer rendu continu, pause, puis traitement des squelettes.
## Expérience de banc uniquement ; aucune validation artistique automatique.

func run(tree: SceneTree) -> void:
	I18n.set_language("fr")
	Graphics.setup("haut")
	var folder := "res://build/captures/diagnostic_trone"
	DirAccess.make_dir_recursive_absolute(folder)
	var rows: Array[Dictionary] = []
	for mode: String in ["continu", "pause_1", "pause_2", "pause_squelettes", "continu_sans_flou", "recit_pause", "recit_pause_2", "recit_pause_squelettes"]:
		RenderingServer.render_loop_enabled = mode.begins_with("continu")
		var place := await _place(tree)
		var staging := place.story.staging
		if mode.begins_with("recit_pause"):
			await _history(tree, place)
		else:
			staging._on_started("diagnostic_roi")
			staging.reduced_motion = true
			var line := {"dit": "ndoumbe", "texte": "Va. La fête t'attend.",
				"humeur": "tristesse", "plan": "gros_plan"}
			staging._on_line(line)
			if mode == "continu_sans_flou":
				staging.camera.attributes = null
			place.story.panel.show_line(place.story.catalog.display_name("ndoumbe"), line.texte)
			place.story.panel.tap()
		staging.process_mode = Node.PROCESS_MODE_ALWAYS
		place.story.layer.process_mode = Node.PROCESS_MODE_ALWAYS
		tree.paused = not mode.begins_with("continu")
		if mode.ends_with("squelettes"):
			for skeleton: Skeleton3D in place.find_children("*", "Skeleton3D", true, false):
				skeleton.process_mode = Node.PROCESS_MODE_ALWAYS
		RenderingServer.render_loop_enabled = true
		var frames := 2 if mode in ["pause_2", "pause_squelettes", "recit_pause_2", "recit_pause_squelettes"] else 1
		for frame in frames:
			await RenderingServer.frame_post_draw
		var name := "roi_" + mode + ".png"
		tree.root.get_texture().get_image().save_png(folder + "/" + name)
		rows.append({"image": name, "protocole": mode, "images_dessinees": frames,
			"face_cpu": str(staging._face("ndoumbe")), "face_du_plan": str(staging.shot.face),
			"oeil": str(staging.camera.global_position), "graphismes": Graphics.tier,
			"camera_active": tree.root.get_camera_3d() == staging.camera,
			"flou_actif": staging.camera.attributes != null, "audio": "Dummy"})
		tree.paused = false
		place.queue_free()
		await tree.process_frame
	RenderingServer.render_loop_enabled = true
	var file := FileAccess.open(folder + "/manifest.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(rows, "\t") + "\n")
	print("TRONE NATIF : huit protocoles produits, revue comparative requise")
	tree.quit()


func _place(tree: SceneTree) -> Place:
	Saves.open("diagnostic_trone")
	var state := Boot.debug_state("prologue")
	state.place = "salle_du_trone"
	state.position = Vector3(-5.2, 0, 1)
	state.flags["recit.prologue_03"] = true
	state.flags["prologue.en_cours"] = true
	ChapterCards.mark_seen(state.flags)
	Saves.reset(state)
	var place := Place.create(state)
	tree.root.add_child(place)
	for frame in 5:
		await tree.physics_frame
	# Le lancement automatique est déjà passé ; son drapeau ne doit pas cacher Essomba.
	state.flags.erase("recit.prologue_03")
	place.story.cast.refresh()
	return place


## Rejoue les quatre répliques du vrai directeur, avec le protocole de pause du banc long.
func _history(tree: SceneTree, place: Place) -> void:
	var pending: Array[Dictionary] = []
	place.story.line_presented.connect(func(step: Dictionary) -> void: pending.append(step))
	place.story.play("prologue_03")
	place.story.staging.process_mode = Node.PROCESS_MODE_ALWAYS
	place.story.layer.process_mode = Node.PROCESS_MODE_ALWAYS
	for index in 4:
		while pending.is_empty():
			await tree.process_frame
		var step: Dictionary = pending.pop_front()
		print("TRONE RECIT : ", index, " ", step.get("dit", ""), " ", step.get("texte", ""))
		tree.paused = true
		await tree.create_timer(1.3, true, false, true).timeout
		if not place.story.panel.is_waiting():
			place.story.panel.tap()
			await tree.create_timer(0.3, true, false, true).timeout
		if index == 3:
			return
		place.story.panel.tap()
		tree.paused = false
