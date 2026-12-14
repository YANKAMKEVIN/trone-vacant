extends SceneTree
## Vue libre d'un lieu en plein air pour comparer le décor courant ([KitBuildings], [KitShapes]).
## Usage : godot --path . -s tools/capture/capture_batisses.gd -- <lieu> <nom> x,y,z,cx,cy,cz [moment]
## Résultat : build/captures/batisses_<nom>.png. Interface masquée.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var args := OS.get_cmdline_user_args()
	var place_id := args[0]
	var label := args[1]
	var view := args[2].split_floats(",")
	var graphics: Node = root.get_node("Graphics")
	graphics.apply("haut")
	var state := GameState.new()
	state.place = place_id
	state.moment = args[3] if args.size() > 3 else "jour"
	state.position = Vector3(0, 0, 0)
	state.flags = {"prologue.fini": true}
	var place: Node = load("res://game/world/place.gd").create(state)
	root.add_child(place)
	graphics.apply_to_scene(place)
	for i in 30:
		await process_frame
	for layer in place.find_children("*", "CanvasLayer", true, false):
		layer.visible = false
	var camera := Camera3D.new()
	camera.fov = 55.0
	place.add_child(camera)
	camera.global_position = Vector3(view[0], view[1], view[2])
	camera.look_at(Vector3(view[3], view[4], view[5]))
	camera.make_current()
	for i in 12:
		await process_frame
	var path := "res://build/captures/batisses_%s.png" % label
	root.get_viewport().get_texture().get_image().save_png(path)
	print("Capture : ", path)
	quit()
