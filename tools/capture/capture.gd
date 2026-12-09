extends SceneTree
## Capture de la salle du trône pour relecture (README, PR) : lance le jeu au départ direct,
## attend quelques images, enregistre build/captures/<niveau>.png.
## Usage : godot --path . -s tools/capture/capture.gd -- --graphismes=<niveau>

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "haut"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
	var boot: Node = load("res://game/boot/boot.tscn").instantiate()
	root.add_child(boot)
	var graphics: Node = root.get_node("Graphics")
	graphics.apply(tier)
	graphics.apply_to_scene(boot.place)
	for i in 30:
		await process_frame
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % tier)
	print("Capture : build/captures/%s.png" % tier, " camera ", boot.place.camera_rig.camera.global_position, " joueur ", boot.place.player.global_position)
	quit()
