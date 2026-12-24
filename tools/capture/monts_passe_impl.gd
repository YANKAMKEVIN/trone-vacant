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
	var found := false
	for frame in 1440:
		await tree.process_frame
		if not scene.hud.actions.visible or scene.battle.current == null: continue
		if scene.battle.current.uid == "kame":
			found = true
			break
		scene.hud.actions.defend_pressed.emit()
	if not found:
		push_error("Le tour réel de Kamé n'a pas été atteint pour le comparatif")
		tree.quit(1)
		return
	for frame in 24: await tree.process_frame
	tree.paused = true  # Deux images fixes du même plan, sans nouveau tour entre les prises.
	var camera := scene.stage.camera
	var same_frame := camera.transform
	var takes: Array[Dictionary] = []
	var trees := _trees(place)
	var folder := "res://build/audit_reference/natif/3d/monts_passe"
	DirAccess.make_dir_recursive_absolute(folder)
	for after in [false, true]:
		stele.position = corrected if after else Vector3(89.6, place.layout.ground_y(89.6, 63), 63)
		for entry in trees:
			(entry.multi as MultiMesh).set_instance_transform(entry.index, entry.corrected if after else entry.before)
		camera.transform = same_frame
		var start := Engine.get_process_frames()
		for frame in 72: await tree.process_frame
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var image := tree.root.get_texture().get_image()
			var error := image.save_png(folder.path_join("apres.png" if after else "avant.png"))
			if error != OK:
				push_error("Capture du défilé impossible : %s" % error)
				tree.quit(1)
				return
		takes.append({"correction": after, "image_debut": start, "image_fin": Engine.get_process_frames(),
			"stele": var_to_str(stele.position), "camera": var_to_str(camera.global_transform),
			"menu_visible": scene.hud.actions.visible, "acteur": scene.battle.current.uid})
	var file := FileAccess.open(folder.path_join("performance.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"etat_construit": true, "audio": "Dummy", "cadence_fixe": 24,
		"vitesse": 1, "pause_photo": true, "controle_headless": DisplayServer.get_name() == "headless",
		"prises": takes, "graphismes": Graphics.tier, "comparaison": "stèle du défilé"}, "  "))
	tree.paused = false
	place.queue_free()
	await tree.process_frame
	await tree.process_frame
	tree.quit()


func _trees(place: Place) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var shifts := [["pin_tordu_", Vector2(99.3, 64.1), Vector2(6, 0)],
		["pin_tordu_b_", Vector2(90.5, 54.7), Vector2(0, -5)]]
	for node: MultiMeshInstance3D in place.get_node("Salle/Semis").find_children("*", "MultiMeshInstance3D", true, false):
		for rule: Array in shifts:
			if not str(node.name).begins_with(rule[0]): continue
			for i in node.multimesh.instance_count:
				var corrected := node.multimesh.get_instance_transform(i)
				var world := node.global_transform * corrected
				if Vector2(world.origin.x, world.origin.z).distance_to(rule[1]) > 0.2: continue
				var old: Vector2 = rule[1] - rule[2]
				world.origin = Vector3(old.x, place.layout.ground_y(old.x, old.y), old.y)
				result.append({"multi": node.multimesh, "index": i, "corrected": corrected,
					"before": node.global_transform.affine_inverse() * world})
	return result
