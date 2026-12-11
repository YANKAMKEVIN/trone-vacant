extends SceneTree
## Planche des pieds de Kamé en course et en marche, vus de face et de dos (comme la caméra d'exploration), avec et sans
## le correcteur des pieds ([FootAligner]) : build/captures/pieds_<allure>_<avant|apres>.png.
## Usage : godot --path . -s tools/capture/capture_pieds.gd [-- --heros=sika]

const PHASES: int = 4


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var path := "res://data/player/locomotion.json"
	for arg in OS.get_cmdline_user_args():
		if arg == "--heros=sika":
			path = "res://data/player/locomotion_sika.json"
	root.size = Vector2i(1600, 800)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.82, 0.8, 0.76)
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.6
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	root.add_child(sun)
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.mesh = PlaneMesh.new()
	(floor_mesh.mesh as PlaneMesh).size = Vector2(20, 20)
	root.add_child(floor_mesh)
	var bodies: Array[KameModel] = []
	for i in PHASES:
		var body := KameModel.new()
		body.loco = Locomotion.from_data(DataFile.load_dict(path))
		body.position = Vector3((i - (PHASES - 1) / 2.0) * 1.1, 0, 0)
		body.rotation.y = PI  # vers la caméra
		root.add_child(body)
		body.tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		bodies.append(body)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.fov = 40
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	for gait: String in Locomotion.GAITS:
		for fixed in [false, true]:
			for i in PHASES:
				var body := bodies[i]
				body.feet.active = fixed
				var speed := body.loco.natural_speed(gait)
				body.phase = 0.0
				# Chaque Kamé à un quart de cycle d'écart.
				var stride: Dictionary = body.loco.stride[gait]
				var dt := float(stride.duration) / 60.0
				for f in int(60.0 * (0.25 * i + 0.125)) + 20:
					body.animate(speed, 0.0, dt)
					body.tree.advance(dt)
			for view in ["face", "dos"]:
				if view == "face":
					camera.look_at_from_position(Vector3(0, 0.45, 3.6), Vector3(0, 0.3, 0))
				else:
					camera.look_at_from_position(Vector3(0, 1.3, -3.6), Vector3(0, 0.3, 0))  # la vue du joueur
				for f in 4:
					await process_frame
				var image := root.get_texture().get_image()
				var file := "res://build/captures/pieds_%s_%s_%s.png" % [
					gait, view, "apres" if fixed else "avant"]
				image.save_png(file)
				print(file)
	quit()
