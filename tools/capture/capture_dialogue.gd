extends SceneTree
## Captures de la mise en scène des dialogues (docs/tech/mise_en_scene.md) pour relecture : chaque
## réplique de quelques scènes témoins, une fois sa caméra posée. Interface gardée (le panneau
## montre que le visage tient au-dessus), texte entier et caméra posée. Résultat : build/captures/dialogue_<scène>_<n>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_dialogue.gd
##         -- [--graphismes=haut] [--lignes=6] [scène…]
## (sans écran : xvfb-run -s "-screen 0 2340x1080x24" godot …)

const WITNESSES: Array[Dictionary] = [
	{"scene": "prologue_01", "lieu": "appartements_aube", "position": [0.0, 5.0],
		"drapeaux": {"eclairage": "fete", "prologue.en_cours": true}},
	# Kamé arrive de la scène 6 à (0, −3), près de Nalé (`prologue_06`, étape « lieu »).
	{"scene": "prologue_07", "lieu": "appartements_aube", "position": [0.0, -3.0],
		"drapeaux": {"eclairage": "nuit", "prologue.en_cours": true, "recit.prologue_04": true,
			"recit.prologue_06": true}},
	{"scene": "prologue_02", "lieu": "grande_cour", "position": [0.0, 9.0],
		"drapeaux": {"eclairage": "fete", "prologue.en_cours": true}},
	# S'arrête avant le combat : les deux répliques d'ouverture devant la porte du fleuve.
	{"scene": "prologue_08", "lieu": "jardins_fleuve", "position": [0.0, 10.0], "lignes": 2,
		"drapeaux": {"eclairage": "nuit", "prologue.en_cours": true}},
	# La suite de la scène : le combat est déjà marqué gagné, les répliques s'enchaînent.
	{"nom": "prologue_08_apres", "scene": "prologue_08", "lieu": "jardins_fleuve", "position": [0.0, 10.0],
		"lignes": 7, "drapeaux": {"eclairage": "nuit", "prologue.en_cours": true,
			"combat.soldats_porte": true}},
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
		if not only.is_empty() and not only.has(str(witness.get("nom", witness.scene))):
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
	var opened := false
	for i in 30:
		await process_frame
		if not opened and place.story.is_playing():
			opened = await _opening(place.story, str(witness.get("nom", witness.scene)))
	if not place.story.is_playing():
		place.story.play(witness.scene)
	var label := str(witness.get("nom", witness.scene))
	var shown := 0
	var limit := int(witness.get("lignes", max_lines))
	while place.story.is_playing() and shown < limit:
		if not await _settled(place.story):
			break
		shown += 1
		var plan := str(place.story.staging.shot.get("plan", "epaule_exploration"))
		var path := "res://build/captures/dialogue_%s_%d_%s.png" % [label, shown, plan]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path, " | titre du lieu a=%.2f" % place.story.title.modulate.a)
		if place.story.choices.visible:
			place.story.choices.tap(0)
			place.story.choices.tap(0)
		elif place.story.panel.visible:
			place.story.panel.tap()
	place.queue_free()
	await process_frame


## L'image d'avant la première réplique, quand le nom du lieu y est seul.
func _opening(story: Node, label: String) -> bool:
	if story.panel.visible or story.title.modulate.a < 0.9:
		return false
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(
		"res://build/captures/dialogue_%s_0_ouverture.png" % label)
	return true


## Attend la réplique suivante, son texte entier et la caméra posée : une image prise en plein
## glissé ne montre pas le plan annoncé. Faux si rien ne vient.
func _settled(story: Node) -> bool:
	for i in 600:
		await process_frame
		if not story.is_playing():
			return false
		var panel: Control = story.panel
		if not panel.visible:
			continue
		if not story.choices.visible and not panel.is_waiting():
			panel.tap()
			continue
		var staging: Node = story.staging
		if float(staging.get("_glide")) > 0.0 or bool(staging.get("_leaving")):
			continue
		for j in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		return true
	return false
