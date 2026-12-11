extends SceneTree
## Captures du chapitre 12 pour relecture (PR), à la taille d'écran du S24 (2340 × 1080) : le
## camp de l'Aube et ses bannières (toutes levées), l'écran de la carte à la table du camp, et la
## carte lue depuis le menu du royaume (Mariam transférée demain), les toits d'Ekondo en discrétion ; la carte du lot 4b et Kélenga. Usage :
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##       -s tools/capture/capture_chapitre12.gd -- [--graphismes=haut]
## Emplacement de sauvegarde « capture » : rien du joueur n'est touché.

var boot: Node
var saves: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "haut"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
	root.get_node("Settings").open("user://reglages_capture.json")
	saves = root.get_node("Saves")
	saves.open("capture")
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/chapitre12_camp.json"))
	for province in ["hautes_savanes", "lacs_de_brume", "collines_de_fer", "foret_racines", "grand_fleuve"]:
		state.flags["serment.%s" % province] = "jure"
	state.flags["ch12.aya"] = "faite"
	state.flags["ch12.awa"] = "faite"
	state.flags["ch12.mariam_jours"] = 2
	state.position = Vector3(0, 0, 12.5)
	await _enter(state, tier)
	await _wait(1.0)
	_save("ch12_camp")
	var eye := Camera3D.new()
	boot.place.add_child(eye)
	eye.look_at_from_position(Vector3(7, 7, 18), Vector3(0, 1, -2))
	eye.make_current()
	await _wait(0.4)
	_save("ch12_camp_vue")
	eye.queue_free()
	await _wait(0.2)
	state.position = Vector3(0, 0, -5.4)
	boot.place.player.global_position = Vector3(0, 0, -5.4)
	await _wait(0.6)
	boot.place.story.act()
	await _until(func() -> bool: return boot.place.journey.is_open())
	await _wait(0.4)
	_save("ch12_carte_table")
	boot.place.journey.screen.back_requested.emit()
	await _until(func() -> bool: return not boot.place.story.is_playing())
	boot.menu_layer.open()
	await _until(func() -> bool: return boot.menu_layer.menu.shown)
	boot.menu_layer.menu.open_entry("carte")
	await _until(func() -> bool: return boot.menu_layer.menu.screen != null and not boot.menu_layer.menu.busy)
	await _wait(0.4)
	_save("ch12_carte_menu")
	boot.menu_layer.menu.close()
	await _wait(0.6)
	var roofs := GameState.from_dict(DataFile.load_dict("res://data/debug_start/chapitre12_camp.json"))
	roofs.flags.merge({"ch12.aya": "faite", "ch12.awa": "faite", "ch12.mariam": "toits",
		"recit.ch12_mariam_01_toits": true}, true)
	roofs.place = "toits_ekondo"
	roofs.moment = "nuit"
	roofs.position = Vector3(0, 0, 9)
	await _enter(roofs, tier)
	await _wait(2.0)
	_save("ch12_toits")
	# Lot 4b : la carte d'une partie inégale (secondes chances, peurs, frères, compagnons) et Kélenga.
	var rally := GameState.from_dict(DataFile.load_dict("res://data/debug_start/chapitre12_rallier.json"))
	rally.position = Vector3(0, 0, -5.4)
	await _enter(rally, tier)
	await _wait(1.0)
	boot.place.story.act()
	await _until(func() -> bool: return boot.place.journey.is_open())
	await _wait(0.4)
	_save("ch12_carte_rallier")
	var village := GameState.from_dict(DataFile.load_dict("res://data/debug_start/chapitre12_rallier.json"))
	village.place = "kelenga"
	village.moment = "jour"
	village.position = Vector3(5.5, 0, 6.0)
	await _enter(village, tier)
	await _wait(2.0)
	_save("ch12_kelenga")
	quit(0)


func _enter(state: GameState, tier: String) -> void:
	if boot == null:
		boot = load("res://game/boot/boot.tscn").instantiate()
		boot.slot_override = "capture"
		root.add_child(boot)
		root.get_node("Graphics").apply(tier)
		await _until(func() -> bool: return boot.title != null and boot.title.is_shown())
	saves.reset(state)
	boot.start_place()
	await _until(func() -> bool: return boot.place != null and boot.menu_layer != null and boot.warmup == null)
	root.get_node("Graphics").apply(tier)


func _until(done: Callable) -> void:
	while not done.call():
		await process_frame
	for i in 3:
		await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _save(name: String) -> void:
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
