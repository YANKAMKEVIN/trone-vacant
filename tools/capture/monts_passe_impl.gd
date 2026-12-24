extends RefCounted
## Même combat réel avant/après déplacement de la stèle. État construit ; aucun parcours validé.

func run(tree: SceneTree) -> void:
	Engine.set_meta("qa", true)
	Graphics.setup("haut")
	I18n.set_language("fr")
	Saves.open("qa_capture_passe")
	var state := Boot.debug_state("chapitre2_region")
	state.flags.merge({"ch2.etape": "passe", "ch2.apprentis": "abri",
		"recit.ch2_01_retour": true, "recit.ch2_07_passe": true, "aide.combat": true}, true)
	state.position = Vector3(88, 0, 66)
	state.party.add_member("tidiane")
	state.party.add_member("eleve")
	state.party.add_member("ela")
	ChapterCards.mark_seen(state.flags)
	Saves.reset(state)
	var place := Place.create(state)
	tree.root.add_child(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	place.player.set_physics_process(false)
	var field := place.get_node("Rencontres") as EncounterField
	field.set_physics_process(false)
	for frame in 6: await tree.physics_frame
	place.story.title.hide_now()
	place.story.subtitle.hide_now()
	var stele := place.get_node("Salle/Batisses/stele_passe_2") as Node3D
	var corrected := stele.position
	stele.position = Vector3(89.6, place.layout.ground_y(89.6, 63), 63)
	field.engage(field.group("chasseurs_1_abri"), "normal")
	var scene := field.battle_scene
	for frame in 72: await tree.process_frame
	tree.paused = true  # Deux images fixes du même plan, sans nouveau tour entre les prises.
	var camera := scene.stage.camera
	var same_frame := scene.stage.turn_frame("kame", scene.battle)
	var takes: Array[Dictionary] = []
	for after in [false, true]:
		stele.position = corrected if after else Vector3(89.6, place.layout.ground_y(89.6, 63), 63)
		camera.transform = same_frame
		var start := Engine.get_process_frames()
		for frame in 72: await tree.process_frame
		takes.append({"correction": after, "image_debut": start, "image_fin": Engine.get_process_frames(),
			"stele": var_to_str(stele.position), "camera": var_to_str(camera.global_transform),
			"menu_visible": scene.hud.actions.visible})
	var folder := "res://build/audit_reference/natif/3d/monts_passe"
	DirAccess.make_dir_recursive_absolute(folder)
	var file := FileAccess.open(folder.path_join("performance.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"etat_construit": true, "audio": "Dummy", "cadence_fixe": 24,
		"vitesse": 1, "pause_photo": true, "controle_headless": DisplayServer.get_name() == "headless",
		"prises": takes, "graphismes": Graphics.tier, "comparaison": "stèle du défilé"}, "  "))
	tree.paused = false
	place.queue_free()
	await tree.process_frame
	await tree.process_frame
	tree.quit()
