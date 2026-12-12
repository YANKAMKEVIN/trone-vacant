extends SceneTree
## Vue d'ensemble d'intérieurs pour comparer la lumière cuite et le relief (docs/tech/lumiere.md) :
## caméra au fond côté entrée, un peu haute, qui regarde vers le fond de la salle. Interface masquée.
## Résultat : build/captures/lumiere_<lieu>[_<éclairage>][_<moment>].png.
## Usage : godot --path . -s tools/capture/capture_lumiere.gd -- <lieu>[:<éclairage>[:<moment>]]…
## [--graphismes=haut] (le moment sert aux lieux en plein air : matin, jour, soir, nuit).


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var tier := "haut"
	var targets: Array[String] = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
		else:
			targets.append(arg)
	var graphics: Node = root.get_node("Graphics")
	graphics.apply(tier)
	for target in targets:
		var place_id := target.get_slice(":", 0)
		var lighting := target.get_slice(":", 1) if target.contains(":") else ""
		var moment := target.get_slice(":", 2) if target.count(":") >= 2 else ""
		var state := GameState.new()
		state.moment = moment
		state.place = place_id
		var layout := RoomLayout.load_place(place_id, lighting)
		# Kamé hors champ, derrière la caméra : seule la salle compte.
		state.position = Vector3(0, 0, layout.size.z / 2.0 - 0.3)
		state.flags = {"eclairage": lighting, "prologue.fini": true}
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		graphics.apply_to_scene(place)
		for i in 30:
			await process_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		var camera := Camera3D.new()
		camera.fov = 65.0
		place.add_child(camera)
		var s := layout.size
		camera.global_position = Vector3(s.x * 0.28, minf(s.y * 0.6, 3.2), s.z / 2.0 - 0.6)
		camera.look_at(Vector3(-s.x * 0.1, minf(s.y * 0.3, 1.4), -s.z / 2.0))
		camera.make_current()
		for i in 12:
			await process_frame
		var path := "res://build/captures/lumiere_%s%s%s.png" % [place_id,
			"" if lighting.is_empty() else "_" + lighting, "" if moment.is_empty() else "_" + moment]
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
