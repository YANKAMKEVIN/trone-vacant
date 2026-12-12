extends RefCounted
## Corps de [code]capture_2d.gd[/code] (chargé après les autoloads).


func run(tree: SceneTree) -> void:
	var start := "prologue"
	var out := "res://build/captures/deux_d.png"
	var hide_story := false
	var at := Vector2.INF
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--depart="):
			start = arg.get_slice("=", 1)
		elif arg.begins_with("--sortie="):
			out = arg.get_slice("=", 1)
		elif arg.begins_with("--heros="):
			var xy := arg.get_slice("=", 1).split(",")
			at = Vector2(float(xy[0]), float(xy[1]))
		elif arg == "--sans-recit":
			hide_story = true
	var state: GameState = Boot.debug_state(start)
	var place := Place2D.create(state)
	tree.root.add_child(place)
	if at != Vector2.INF:
		place.hero.position = at
	for i in 120:
		await tree.process_frame
	if hide_story:
		place.story.layer.visible = false
	await tree.process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	tree.root.get_viewport().get_texture().get_image().save_png(out)
	print("Capture : ", out)
	tree.quit(0)
