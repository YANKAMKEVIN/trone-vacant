extends SceneTree
## Captures du chapitre 13 pour relecture (PR), à la taille d'écran du S24 (2340 × 1080) : les
## jardins de la porte du fleuve à rebours et le couloir des servantes, en discrétion, la nuit. Usage :
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##       -s tools/capture/capture_chapitre13.gd -- [--graphismes=haut]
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
	for shot: Array in [["jardins_fleuve", "porte", "ch13_02_porte", Vector3(0, 0, -9.6), PI],
			["couloir_sans_lune", "couloir", "ch13_03_couloir", Vector3(0, 0, 12.2), 0.0],
			["chambre_scellee", "chambre", "ch13_04_ouvrir", Vector3(0, 0, 9), 0.0]]:
		var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/chapitre13.json"))
		state.flags.merge({"ch13.etape": shot[1], "recit." + str(shot[2]): true}, true)
		state.place = str(shot[0])
		state.moment = "nuit"
		state.position = shot[3]
		state.yaw = float(shot[4])
		await _enter(state, tier)
		await _wait(2.0)
		_save("ch13_" + str(shot[0]))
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
