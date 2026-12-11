extends RefCounted
var tree: SceneTree


func run(target: SceneTree) -> void:
	tree = target
	tree.root.get_node("Graphics").apply("haut")
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var state := Boot.debug_state("salle_du_trone_combat")
	state.position = Vector3(0, 0, 9)
	var place := Place.create(state)
	tree.root.add_child(place)
	tree.root.get_node("Graphics").apply_to_scene(place)
	var field := place.get_node("Rencontres") as EncounterField
	field.engage(field.guards[0], "avantage")
	var scene := field.battle_scene
	scene.battle.find("kame").weapon = "sabre"
	while not scene.hud.actions.visible:
		await tree.process_frame
	scene.hud.decided.emit(BattleAction.make("technique", "kame", "frapper_sabre", ["garde_essomba#1"]))
	while not scene.attack_view.is_open():
		await tree.process_frame
	await tree.create_timer(0.25).timeout
	_save("combat_timing")
	while scene.battle.log.is_empty():
		if scene.attack_view.is_open() and Time.get_ticks_usec() >= scene.attack_view._impact_us:
			scene.attack_view.press()
		await tree.process_frame
	await tree.create_timer(0.3).timeout
	_save("combat_timing_resultat")
	await tree.create_timer(1.0).timeout
	scene.hud.hide_actions()
	scene.hud.reaction(true)
	# Une défense à plusieurs temps avec annonce du saut, sans changer l'état du combat.
	scene.defense_view.open([scene.stage.head_on_screen("kame", 0.2)] as Array[Vector2], 1.0, 0, true)
	scene.defense_view.set_sequence(2, 3)
	scene.defense_view.tell = BattleMomentum.cue("bond_des_brumes", "sol", false)
	await tree.create_timer(0.2).timeout
	_save("combat_enchainement_sol")
	tree.quit()


func _save(name: String) -> void:
	tree.root.get_viewport().get_texture().get_image().save_png("res://build/captures/%s.png" % name)
	print("Capture : ", name)
