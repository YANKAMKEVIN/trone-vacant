extends SceneTree
## Planche de la nage dans son banc d'essai (volumes neutres) : Kamé descend la rampe, nage, Alma
## le suit, puis il sort sur le quai → build/captures/nage_<1..4>.png.
## Usage : godot --path . -s tools/capture/capture_nage.gd -- --depart=banc_nage

## Instants (en z du héros, il va vers le nord) et angle de vue.
const SHOTS: Array = [
	["entree", 3.5, Vector3(4.5, 1.6, 2.0)],
	["nage", 0.0, Vector3(4.0, 1.4, 1.5)],
	["suite", -3.0, Vector3(-4.0, 2.2, 3.0)],
	["quai", -6.6, Vector3(4.2, 1.2, 0.6)],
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
	var hero = place.player
	hero.camera_yaw = 0.0
	hero.forced_input = Vector2(0, 1)
	var n := 0
	for shot: Array in SHOTS:
		var limit := 0
		while hero.global_position.z > float(shot[1]) and limit < 900:
			await physics_frame
			limit += 1
		n += 1
		var mid: Vector3 = hero.global_position
		camera.look_at_from_position(mid + shot[2], mid + Vector3(0, 0.4, -0.8))
		camera.make_current()
		for i in 3:
			await process_frame
		var file := "res://build/captures/nage_%d_%s.png" % [n, shot[0]]
		root.get_viewport().get_texture().get_image().save_png(file)
		print("Capture : ", file, " nage=", hero.swim.swimming, " y=%.2f" % mid.y)
	quit()
