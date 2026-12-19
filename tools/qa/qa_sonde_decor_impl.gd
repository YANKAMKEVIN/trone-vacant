extends RefCounted
## Corps de qa_sonde_decor.gd.

var _tree: SceneTree
var _dir: String


func run(tree: SceneTree) -> void:
	_tree = tree
	var start := "chapitre10"
	var spot := "mbehla"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--depart="): start = arg.get_slice("=", 1)
		elif arg.begins_with("--lieu="): spot = arg.get_slice("=", 1)
	_dir = ProjectSettings.globalize_path("res://build/qa/decor_" + spot)
	DirAccess.make_dir_recursive_absolute(_dir)
	Saves.open("debug_2d")
	var state := Boot.debug_state(start)
	state.place = spot
	state.position = Vector3.ZERO
	Saves.reset(state)
	var place := Place2D.create(Saves.state)
	tree.root.add_child(place)
	await _wait(9.0)  # la carte du voyage à l'arrivée se ferme seule
	if place.story.motion != null:
		place.story.motion.skip()
		await _wait(2.0)
	for node in tree.root.find_children("*", "CanvasLayer", true, false):
		(node as CanvasLayer).visible = false
	await _wait(0.5)
	_save("tout")
	var seen: Array[String] = []
	for node in place.find_children("*", "CanvasItem", true, false):
		var item := node as CanvasItem
		var path := str(place.get_path_to(item))
		var parent := str(place.get_path_to(item.get_parent()))
		if not item.visible or not (parent == "." or parent == "Ambiance"):
			continue
		item.visible = false
		await _wait(0.3)
		var label := "sans_%02d" % seen.size()
		seen.append(path)
		print(label, " = ", path, " (", item.get_class(), ")")
		_save(label)
		item.visible = true
	tree.quit(0)


func _wait(seconds: float) -> void:
	await _tree.create_timer(seconds, true, false, true).timeout


func _save(label: String) -> void:
	_tree.root.get_texture().get_image().save_png("%s/%s.png" % [_dir, label])
