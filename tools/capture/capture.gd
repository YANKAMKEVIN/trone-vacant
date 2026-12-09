extends SceneTree
## Capture de la salle du trône pour relecture (README, PR) : lance le jeu au départ direct,
## attend quelques images, enregistre build/captures/<niveau>.png.
## Usage : godot --path . -s tools/capture/capture.gd -- --graphismes=<niveau> [--avance=<s>] [--course]
## --avance : Kamé avance (joystick vers le haut) pendant ce nombre de secondes avant la photo,
## pour juger une pose de marche ou de course (--course).

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "haut"
	var walk_s := 0.0
	var run := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
		elif arg.begins_with("--avance="):
			walk_s = float(arg.get_slice("=", 1))
		elif arg == "--course":
			run = true
	var boot: Node = load("res://game/boot/boot.tscn").instantiate()
	root.add_child(boot)
	var graphics: Node = root.get_node("Graphics")
	graphics.apply(tier)
	graphics.apply_to_scene(boot.place)
	for i in 30:
		await process_frame
	var name := tier
	if walk_s > 0.0:
		boot.place.player.forced_input = Vector2(0, 1.0 if run else 0.8)
		boot.place.player.forced_run = run
		await create_timer(walk_s, true, true).timeout
		name += "_course" if run else "_marche"
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name, " camera ", boot.place.camera_rig.camera.global_position, " joueur ", boot.place.player.global_position)
	quit()
