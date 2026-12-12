extends SceneTree
## Capture de la salle du trône pour relecture (README, PR) : lance le jeu au départ direct,
## attend quelques images, enregistre build/captures/<niveau>.png.
## Usage : godot --path . -s tools/capture/capture.gd -- --graphismes=<niveau> [--avance=<s>] [--course]
## --avance : Kamé avance (joystick vers le haut) pendant ce nombre de secondes avant la photo,
## pour juger une pose de marche ou de course (--course). --vue=x,y,z,cx,cy,cz : vue libre.
## --reglages=cle:valeur,… : réglages essayés par-dessus le niveau (avant / après), par exemple
## --reglages=reflets:false ; ils s'ajoutent au nom du fichier.

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "haut"
	var walk_s := 0.0
	var run := false
	## --vue=x,y,z,cx,cy,cz : caméra libre placée en (x, y, z), qui regarde (cx, cy, cz).
	var view := PackedFloat64Array()
	var tried := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
		elif arg.begins_with("--avance="):
			walk_s = float(arg.get_slice("=", 1))
		elif arg == "--course":
			run = true
		elif arg.begins_with("--vue="):
			view = arg.get_slice("=", 1).split_floats(",")
		elif arg.begins_with("--reglages="):
			tried = arg.get_slice("=", 1)
	var boot: Node = load("res://game/boot/boot.tscn").instantiate()
	root.add_child(boot)
	if boot.place == null:
		boot.start_place()  # lancement normal : l'écran titre ; la capture va droit à la salle
	var graphics: Node = root.get_node("Graphics")
	graphics.overrides = graphics.tiers.parse_overrides(tier, tried)
	graphics.apply(tier)
	graphics.apply_to_scene(boot.place)
	var warmup: Node = boot.get_node_or_null("PreparationShaders")
	if warmup != null:
		await warmup.finished
	for i in 30:
		await process_frame
	var name := tier + ("_" + tried.replace(":", "_").replace(",", "_") if not tried.is_empty() else "")
	if walk_s > 0.0:
		boot.place.player.forced_input = Vector2(0, 1.0 if run else 0.8)
		boot.place.player.forced_run = run
		await create_timer(walk_s, true, true).timeout
		name += "_course" if run else "_marche"
	if view.size() == 6:
		var free := Camera3D.new()
		free.fov = 50.0
		boot.place.add_child(free)
		free.global_position = Vector3(view[0], view[1], view[2])
		free.look_at(Vector3(view[3], view[4], view[5]))
		free.make_current()
		name += "_vue"
		for i in 5:
			await process_frame
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name, " camera ", boot.place.camera_rig.camera.global_position, " joueur ", boot.place.player.global_position)
	quit()
