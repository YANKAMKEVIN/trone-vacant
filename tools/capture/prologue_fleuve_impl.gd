extends RefCounted
## Comparaison ciblée : état construit au fleuve, mêmes corps et même décor, sans son.

func run(tree: SceneTree) -> void:
	Engine.set_meta("qa", true)
	I18n.set_language("fr")
	Graphics.setup("haut")
	Saves.open("qa_capture_fleuve")
	var state := Boot.debug_state("prologue")
	state.place = "foret_fleuve"
	state.position = Vector3(-4.5, 0, -17)
	state.yaw = 0.0
	state.flags["eclairage"] = "nuit"
	state.flags["prologue.foret_traversee"] = true
	ChapterCards.mark_seen(state.flags)
	Saves.reset(state)
	var place := Place.create(state)
	tree.root.add_child(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	for frame in 12: await tree.process_frame
	place.player.set_physics_process(false)
	place.story.title.hide_now()
	place.story.subtitle.hide_now()
	var scene := StoryCatalog.shared().scene("prologue_08_fleuve")
	place.story.runner = StoryRunner.new(scene, state.flags)
	var staging := place.story.staging
	staging.reduced_motion = true
	var tree_prop := place.get_node("Salle/Objets/fromager_4") as Node3D
	var corrected := tree_prop.position
	var takes: Array[Dictionary] = []
	for after in [false, true]:
		tree_prop.position = corrected if after else Vector3(0.6, corrected.y, corrected.z)
		staging._on_started(scene.id)
		staging._on_line(scene.steps[0])
		place.story.panel.show_line(place.story.catalog.display_name("kame"), "Alma…")
		var start := Engine.get_process_frames()
		for frame in 72: await tree.process_frame
		takes.append({"correction": after, "image_debut": start, "image_fin": Engine.get_process_frames(),
			"oeil": var_to_str(staging.shot.get("oeil", Vector3.ZERO)),
			"plan": staging.shot.get("plan", ""), "decor_masque": false,
			"arbre": var_to_str(tree_prop.position)})
	var folder := "res://build/audit_reference/natif/3d/prologue_fleuve"
	DirAccess.make_dir_recursive_absolute(folder)
	var file := FileAccess.open(folder.path_join("performance.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"etat_construit": true, "audio": "Dummy", "cadence_fixe": 24,
		"vitesse": 1, "prises": takes, "selection": "fleuve", "graphismes": Graphics.tier,
		"comparaison": "placement du fromager"}, "  "))
	place.queue_free()
	await tree.process_frame
	tree.quit()
