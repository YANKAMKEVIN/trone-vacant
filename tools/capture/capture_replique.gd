extends SceneTree
## Une réplique dite en marchant (voie C, lot C4), à la caméra de jeu, interface visible.
## Résultat : build/captures/replique_foret.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_replique.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var state := GameState.new()
	state.place = "foret_brumes"
	state.moment = "jour"
	state.flags = {"prologue.fini": true, "chapitre1.fini": true, "ch1.etape": "fin"}
	var place: Node = load("res://game/world/place.gd").create(state)
	root.add_child(place)
	for i in 20:
		await process_frame
	place.player.global_position = Vector3(7.5, place.layout.ground_y(7.5, -14.5), -14.5)
	for i in 40:
		await physics_frame
	var path := "res://build/captures/replique_foret.png"
	root.get_viewport().get_texture().get_image().save_png(path)
	print("Capture : ", path)
	quit()
