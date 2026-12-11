extends SceneTree
## Nage dans le premier bassin d'un lieu tracé (`trace.nages`) : Kamé part du chemin, entre dans
## l'eau et nage vers le centre → build/captures/bassin_<lieu>_<1|2>.png.
## Usage : godot --path . -s tools/capture/capture_bassin.gd -- --depart=nage_gue (un départ posé dans le lieu)


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var boot: Node = load("res://game/boot/boot.tscn").instantiate()
	root.add_child(boot)
	if boot.place == null:
		boot.start_place()
	var place = boot.place
	var warmup: Node = boot.get_node_or_null("PreparationShaders")
	if warmup != null:
		await warmup.finished
	await create_timer(3.0).timeout
	var pool: Dictionary = place.layout.trail.nages[0]
	var centre: Vector2 = pool.centre
	var start := centre
	var best := INF
	for a in 72:  # le point du chemin le plus proche du bassin
		var dir := Vector2.from_angle(a * TAU / 72.0)
		for s in 40:
			var at: Vector2 = centre + dir * (float(pool.rayon) - 2.0 + s * 0.25)
			if place.layout.trail.walkable(at, 0.3) and at.distance_to(centre) < best:
				best = at.distance_to(centre)
				start = at
	var hero = place.player
	hero.global_position = Vector3(start.x, place.layout.ground_y(start.x, start.y) + 0.1, start.y)
	hero.camera_yaw = 0.0
	var to := (centre - start).normalized()
	hero.forced_input = Vector2(to.x, -to.y)
	var camera := Camera3D.new()
	camera.fov = 50.0
	place.add_child(camera)
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var id := str(place.layout.data.get("id", "lieu"))
	for n in [1, 2]:
		await create_timer(2.2 if n == 1 else 1.4).timeout
		if n == 2:
			hero.forced_input = Vector2.ZERO
		var mid: Vector3 = hero.global_position
		var back := Vector3(-to.x, 0, -to.y) * 4.5
		camera.look_at_from_position(mid + back + Vector3(1.5, 2.2, 0), mid + Vector3(0, 0.2, 0))
		camera.make_current()
		for i in 3:
			await process_frame
		var file := "res://build/captures/bassin_%s_%d.png" % [id, n]
		root.get_viewport().get_texture().get_image().save_png(file)
		print("Capture : ", file, " nage=", hero.swim.swimming, " y=%.2f" % mid.y)
	quit()
