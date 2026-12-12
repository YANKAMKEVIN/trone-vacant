extends SceneTree
## Captures de la mise en scène des dialogues (docs/tech/mise_en_scene.md) pour relecture : chaque
## réplique de quelques scènes témoins, une fois sa caméra posée. Interface gardée (le panneau
## montre que le visage tient au-dessus). Résultat : build/captures/dialogue_<scène>_<n>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_dialogue.gd
##         -- [--graphismes=haut] [--lignes=6] [scène…]
## (sans écran : xvfb-run -s "-screen 0 2340x1080x24" godot …)

const WITNESSES: Array[Dictionary] = [
	{"scene": "prologue_01", "lieu": "appartements_aube", "position": [0.0, 5.0],
		"drapeaux": {"eclairage": "fete", "prologue.en_cours": true}},
	{"scene": "prologue_07", "lieu": "appartements_aube", "position": [0.0, 0.0],
		"drapeaux": {"eclairage": "nuit", "prologue.en_cours": true, "recit.prologue_04": true,
			"recit.prologue_06": true}},
	{"scene": "ch2_02_maitrise", "lieu": "cour_armes", "position": [0.0, 7.0],
		"drapeaux": {"ch2.etape": "maitrise", "chapitre1.fini": true}},
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var tier := "haut"
	var max_lines := 6
	var only: Array[String] = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
		elif arg.begins_with("--lignes="):
			max_lines = int(arg.get_slice("=", 1))
		else:
			only.append(arg)
	var graphics: Node = root.get_node("Graphics")
	graphics.apply(tier)
	for witness in WITNESSES:
		if not only.is_empty() and not only.has(witness.scene):
			continue
		await _witness(witness, graphics, max_lines)
	quit()


func _witness(witness: Dictionary, graphics: Node, max_lines: int) -> void:
	var state: RefCounted = load("res://core/state/game_state.gd").new()
	state.place = witness.lieu
	state.position = Vector3(witness.position[0], 0.0, witness.position[1])
	state.flags = (witness.drapeaux as Dictionary).duplicate()
	load("res://core/party/hero_names.gd").set("flags", state.flags)
	var place: Node = load("res://game/world/place.gd").create(state)
	root.add_child(place)
	graphics.apply_to_scene(place)
	for i in 30:
		await process_frame
	if not place.story.is_playing():
		place.story.play(witness.scene)
	var shown := 0
	while place.story.is_playing() and shown < max_lines:
		await create_timer(1.3, true, true).timeout
		if place.story.panel.visible:
			place.story.panel.tap()  # le texte entier
			await create_timer(0.2, true, true).timeout
			shown += 1
			var plan := str(place.story.staging.shot.get("plan", "epaule_exploration"))
			var path := "res://build/captures/dialogue_%s_%d_%s.png" % [witness.scene, shown, plan]
			root.get_viewport().get_texture().get_image().save_png(path)
			print("Capture : ", path)
		if place.story.choices.visible:
			place.story.choices.tap(0)
			place.story.choices.tap(0)
		elif place.story.panel.visible:
			place.story.panel.tap()
	place.queue_free()
	await process_frame
