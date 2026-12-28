extends SceneTree
## Gros plan de face de chaque habitant posé dans un lieu (`data/monde/habitants/<lieu>.json`), dans la lumière
## du moment, pour relire tenues et peaux. Les voisins sont cachés pendant la prise.
## Résultat : build/captures/invite_<niveau>_<id>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_invites.gd [-- niveau=bas lieu=… eclairage=…]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var asked := {"niveau": "haut", "lieu": "grande_cour", "eclairage": "fete"}
	for word: String in OS.get_cmdline_user_args():
		var pair := word.split("=")
		if pair.size() == 2:
			asked[pair[0]] = pair[1]
	var state := GameState.new()
	state.place = asked.lieu
	state.position = Vector3(0.0, 0.0, 6.0)
	state.flags = {"eclairage": asked.eclairage, "prologue.fini": true}
	var graphics := root.get_node("Graphics")
	graphics.apply(asked.niveau)
	var place: Node = load("res://game/world/place.gd").create(state)
	root.add_child(place)
	graphics.apply_to_scene(place)
	for i in 40:
		await physics_frame
	for layer in place.find_children("*", "CanvasLayer", true, false):
		layer.visible = false
	var life: Node = place.get_node("Vie")
	life.set_process(false)
	place.player.visible = false
	var camera := Camera3D.new()
	camera.fov = 34.0
	place.add_child(camera)
	camera.make_current()
	for person: Dictionary in life.people:
		for other: Dictionary in life.people:
			(other.body as Node3D).visible = other == person
		var skeleton: Skeleton3D = person.model.skeleton
		var top := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_Head")).origin
		var ground := (person.body as Node3D).global_position
		var middle := Vector3(ground.x, (top.y + 0.2 + ground.y) * 0.5, ground.z)
		var front := Basis(Vector3.UP, (person.body as Node3D).global_rotation.y) * Vector3.FORWARD
		camera.global_position = middle + front * (top.y - ground.y + 0.5) * 1.75 + Vector3.UP * 0.25
		camera.look_at(middle)
		for i in 6:
			await process_frame
		var path := "res://build/captures/invite_%s_%s.png" % [asked.niveau, person.id]
		root.get_texture().get_image().save_png(path)
		print("Capture : ", path)
	quit()
