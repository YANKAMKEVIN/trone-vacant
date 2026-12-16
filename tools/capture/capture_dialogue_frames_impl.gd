extends RefCounted
## Positions du récit à la cour : Sékou et Tidiane parlent, Kamé se tient derrière eux.
## Preuve ciblée du cadrage, pas un nouveau parcours complet de la campagne.

func run(tree: SceneTree) -> void:
	var folder := "res://build/captures/dialogue_frames"
	DirAccess.make_dir_recursive_absolute(folder)
	I18n.set_language("fr")
	Graphics.setup("haut")
	var court := await make_court(tree)
	var staging := court.story.staging
	staging.reduced_motion = true
	var manifest: Array[Dictionary] = []
	for who: String in ["sekou", "tidiane", "tidiane_adulte"]:
		if who == "tidiane_adulte":
			court.queue_free()
			await tree.process_frame
			court = await make_adult_party(tree)
			staging = court.story.staging
		for kind: String in ["rapproche", "gros_plan", "epaule"]:
			show_line(court, "tidiane" if who == "tidiane_adulte" else who, kind)
			for frame in 12:
				await tree.process_frame
			await RenderingServer.frame_post_draw
			var body := StagingCast.find(court, court.story.cast, who)
			var forward: Vector3 = -(body.frame as Node3D).global_transform.basis.z
			var toward: Vector3 = staging.camera.global_position - staging.shot.face
			toward.y = 0.0
			if toward.normalized().dot(forward.normalized()) <= 0.1:
				push_error("Visage hors du côté caméra : " + who + kind)
				tree.quit(1)
				return
			var name := who + "_" + kind + ".png"
			tree.root.get_texture().get_image().save_png(folder + "/" + name)
			manifest.append({"image": name, "demande": kind, "plan": staging.shot.plan,
				"locuteur": "tidiane" if who == "tidiane_adulte" else who, "graphismes": Graphics.tier, "audio": "Dummy"})
	var file := FileAccess.open(folder + "/manifest.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "\t") + "\n")
	print("CADRAGES NATIFS : neuf visages contrôlés, niveau haut, audio Dummy")
	tree.quit()


func _line(who: String) -> String:
	return "Chaque coup qui porte te donne du souffle." if who == "sekou" else "… Pas mal. Pour un balai."


func make_court(tree: SceneTree) -> Place:
	Saves.open("capture_dialogue_frames")
	var state := Boot.debug_state("chapitre1")
	state.place = "cour_armes"
	state.position = Vector3(0, 0, 6)
	state.moment = "matin"
	state.flags["ch1.etape"] = "cour"
	state.flags["recit.ch1_03_cour"] = true
	ChapterCards.mark_seen(state.flags)
	Saves.reset(state)
	var court := Place.create(state)
	tree.root.add_child(court)
	for frame in 5:
		await tree.process_frame
	return court


func show_line(court: Place, who: String, kind: String) -> void:
	var staging := court.story.staging
	staging._on_started("capture_" + who + kind)
	staging.reduced_motion = true
	staging._on_line({"dit": who, "texte": _line(who), "plan": kind})
	court.story.panel.show_line(court.story.catalog.display_name(who), _line(who))
	court.story.panel.tap()


func make_adult_party(tree: SceneTree) -> Place:
	var state := Boot.debug_state("chapitre7")
	state.flags["recit.ch7_01_piste"] = true
	ChapterCards.mark_seen(state.flags)
	Saves.reset(state)
	var place := Place.create(state)
	tree.root.add_child(place)
	for frame in 5:
		await tree.process_frame
	return place
