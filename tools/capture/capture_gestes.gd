extends SceneTree
## Planche des gestes contextuels dans le banc d'essai (volumes neutres) : Kamé photographié à
## trois instants de chaque geste (et en vol plané), vu de côté →
## build/captures/geste_<passage>_<1|2|3>.png.
## Usage : godot --path . -s tools/capture/capture_gestes.gd -- --depart=banc_gestes

const SHOTS: Array = [
	["rebord", Vector2(-5, -1.4), Vector2(-5, -4), 0.45],
	["vide", Vector2(-5, -4.9), Vector2(-5, -8), 0.5, 1.2],
	["tronc", Vector2(0, -0.9), Vector2(0, -3), 0.5],
	["branche", Vector2(5, -1.0), Vector2(5, -4), 0.5],
	["plane", Vector2(-9, -8.2), Vector2(-9, 4), 0.4, 3.0],
]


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
	await create_timer(3.0).timeout  # le voile d'arrivée se lève
	var camera := Camera3D.new()
	camera.fov = 45.0
	place.add_child(camera)
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	for shot: Array in SHOTS:
		var at: Vector2 = shot[1]
		var toward: Vector2 = shot[2]
		var hero = place.player
		var height: float = shot[4] if shot.size() > 4 else 0.0
		hero.global_position = Vector3(at.x, height, at.y)
		hero.set_facing(atan2(-(toward - at).x, -(toward - at).y))
		for i in 6:
			await physics_frame
		if not place.story.act():
			print("Aucun geste offert pour ", shot[0])
			continue
		var kind = str(hero.gesture.kind)
		var span: float = (toward - at).length()
		var length: float = place.gestures.motion.duration(kind, span)
		var done := 0.0
		var n := 0
		for f: float in [0.25, float(shot[3]), 0.8]:
			n += 1
			await create_timer(length * (f - done)).timeout
			done = f
			var mid: Vector3 = hero.global_position
			camera.look_at_from_position(mid + Vector3(4.2, 1.0, 0.6), mid + Vector3(0, 0.5, 0))
			camera.make_current()
			hero.set_physics_process(false)  # fige le geste pour la photo
			for i in 3:
				await process_frame
			var file := "res://build/captures/geste_%s_%d.png" % [shot[0], n]
			root.get_viewport().get_texture().get_image().save_png(file)
			print("Capture : ", file)
			hero.set_physics_process(true)
		await create_timer(1.5).timeout
	quit()
