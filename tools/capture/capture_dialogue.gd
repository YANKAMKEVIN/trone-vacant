extends SceneTree
## Captures de la mise en scène des dialogues (docs/tech/mise_en_scene.md) pour relecture : chaque
## réplique de quelques scènes témoins, une fois sa caméra posée. Interface gardée (le panneau
## montre que le visage tient au-dessus), texte entier et caméra posée. Résultat : build/captures/dialogue_<scène>_<n>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_dialogue.gd
##         -- [--graphismes=haut] [--lignes=6] [--langue=fr] [scène…]
## (sans écran : xvfb-run -s "-screen 0 2340x1080x24" godot …)

const Witnesses := preload("res://tools/capture/dialogue_witnesses.gd")


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var tier := "haut"
	var max_lines := 6
	var only: Array[String] = []
	var language := "fr"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
		elif arg.begins_with("--langue="):
			language = arg.get_slice("=", 1)
		elif arg.begins_with("--lignes="):
			max_lines = int(arg.get_slice("=", 1))
		else:
			only.append(arg)
	# Les réglages suivent la langue de la machine : les planches se relisent en français.
	load("res://core/i18n/i18n.gd").call("set_language", language)
	var graphics: Node = root.get_node("Graphics")
	graphics.apply(tier)
	for witness: Dictionary in Witnesses.load_all():
		if not only.is_empty() and not only.has(Witnesses.label_of(witness)):
			continue
		await _witness(witness, graphics, max_lines)
	quit()


func _witness(witness: Dictionary, graphics: Node, max_lines: int) -> void:
	var state: RefCounted = Witnesses.state_for(witness)
	load("res://core/party/hero_names.gd").set("flags", state.flags)
	var place: Node = load("res://game/world/place.gd").create(state)
	root.add_child(place)
	graphics.apply_to_scene(place)
	var label := Witnesses.label_of(witness)
	await Witnesses.arrive(self, place.story, _opening.bind(place.story, label))
	if not place.story.is_playing():
		place.story.play(witness.scene)
	if not place.story.is_playing() or place.story.runner.scene.id != str(witness.scene):
		push_error("%s : la scène %s ne joue pas dans ce lieu" % [label, witness.scene])
		place.queue_free()
		await process_frame
		return
	var shown := 0
	var skipped := int(witness.get("depuis", 0))
	var limit := int(witness.get("lignes", max_lines))
	while place.story.is_playing() and shown < limit:
		var outcome: String = await Witnesses.settle(self, place.story)
		if outcome != "replique":
			if outcome != "fin":
				push_error("%s : arrêt après %d répliques (%s)" % [label, shown, outcome])
			break
		shown += 1
		if not Witnesses.is_arrival(witness) and not load("res://core/story/dialogue_cut.gd").clears_title(str(witness.scene)):
			place.story.title.hide_now()
		if shown > skipped:
			await _shoot(place.story, label, shown)
		if place.story.choices.visible:
			place.story.choices.tap(0)
			place.story.choices.tap(0)
		elif place.story.panel.visible:
			place.story.panel.tap()
	place.queue_free()
	await process_frame


func _shoot(story: Node, label: String, shown: int) -> void:
	for j in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var shot: Dictionary = story.staging.shot
	var plan := str(shot.get("plan", "epaule_exploration"))
	var path := "res://build/captures/dialogue_%s_%d_%s.png" % [label, shown, plan]
	root.get_viewport().get_texture().get_image().save_png(path)
	var step: Dictionary = story.runner.current()
	print("Capture : %s | dit=%s filme=%s | titre du lieu a=%.2f" % [path, step.get("dit", "(choix)"),
		shot.get("qui", ""), story.title.modulate.a])


## L'image d'avant la première réplique, quand le nom du lieu y est seul.
func _opening(story: Node, label: String) -> bool:
	if story.panel.visible or story.title.modulate.a < 0.9:
		return false
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(
		"res://build/captures/dialogue_%s_0_ouverture.png" % label)
	return true
