extends SceneTree
## Les plans de voyage (voie C, lot C3) : l'image de départ de chaque plan d'arrivée et l'image
## d'arrivée de chaque plan de seuil, telles que le joueur les voit. Interface masquée.
## Résultat : build/captures/plan_<lieu>_<plan>.png.
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_plans.gd [-- lieu…]

const PLACES: Array[String] = ["sentier_brumes", "ecole_monts", "cercle_rois", "foret_brumes", "cour_armes"]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var only := OS.get_cmdline_user_args()
	for lieu in PLACES:
		if not only.is_empty() and not only.has(lieu):
			continue
		var data: Dictionary = _read(lieu)
		var plans: Dictionary = data.get("plans", {})
		var shots: Dictionary = {}
		if plans.has("arrivee"):
			shots["arrivee"] = ShotPlan.arrival(data, {})
		for dest in (plans.get("seuils", {}) as Dictionary):
			shots["seuil_" + dest] = ShotPlan.threshold(data, dest)
		var state := GameState.new()
		state.place = lieu
		state.moment = "jour"
		state.flags = {"prologue.fini": true, "ch1.etape": "fin"}
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		for i in 20:
			await process_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		var camera := Camera3D.new()
		camera.fov = place.camera_rig.camera.fov
		camera.far = place.camera_rig.camera.far
		place.add_child(camera)
		camera.make_current()
		for key in shots:
			var shot: Dictionary = shots[key]
			camera.global_position = place.to_global(shot.depuis)
			camera.look_at(place.to_global(shot.vise))
			for i in 10:
				await process_frame
			var path := "res://build/captures/plan_%s_%s.png" % [lieu, key]
			root.get_viewport().get_texture().get_image().save_png(path)
			print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()


func _read(lieu: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/lieux/%s.json" % lieu))
