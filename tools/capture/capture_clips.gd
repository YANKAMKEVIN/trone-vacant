extends SceneTree
## Planche des clips d'exploration reciblés ([ExplorationClips]) : pour chaque clip, cinq
## instants côte à côte, vus de profil, sur le modèle demandé et sur la source (le marchand,
## en dernière rangée de référence) → build/captures/clips_<modele>_<clip>.png.
## Usage : godot --path . -s tools/capture/capture_clips.gd [-- --modele=alma --clip=saut --pas=9]

var STEPS: int = 5


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var model_path := "res://assets/personnages/kame/kame.glb"
	var only := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--modele="):
			var id := arg.get_slice("=", 1)
			model_path = "res://assets/personnages/%s/%s.glb" % [id, id]
		if arg.begins_with("--pas="):
			STEPS = int(arg.get_slice("=", 1))
		if arg.begins_with("--clip="):
			only = arg.get_slice("=", 1)
	root.size = Vector2i(1800, 560)
	_stage()
	var cam := Camera3D.new()
	cam.position = Vector3(-7.0, 0.8, 0.0)
	cam.rotation_degrees = Vector3(-2, -90, 0)
	cam.fov = 34.0
	root.add_child(cam)
	var models: Array[Node3D] = []
	var players: Array[AnimationPlayer] = []
	for i in STEPS:
		var m: Node3D = (load(model_path) as PackedScene).instantiate()
		m.position = Vector3(0, 0, (i - (STEPS - 1) / 2.0) * 1.6 * 5.0 / STEPS)  # de gauche à droite à l'écran
		m.rotation.y = 0.0  # de profil (regard vers +z)
		root.add_child(m)
		var p: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]
		var s: Skeleton3D = m.find_children("*", "Skeleton3D", true, false)[0]
		ExplorationClips.attach(p, s, model_path)
		models.append(m)
		players.append(p)
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var name := model_path.get_file().get_basename()
	for clip: String in ExplorationClips.data().get("clips", {}):
		if only != "" and String(clip) != only:
			continue
		var full := ExplorationClips.full_name(String(clip))
		var length := players[0].get_animation(full).length
		for i in STEPS:
			players[i].play(full)
			players[i].seek(length * i / float(STEPS - 1), true)
			players[i].pause()
		for _f in 4:
			await process_frame
		var img := root.get_texture().get_image()
		img.save_png("res://build/captures/clips_%s_%s.png" % [name, clip])
		print("clips_%s_%s.png" % [name, clip])
	quit()


func _stage() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.82, 0.8, 0.76)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -60, 0)
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	(ground.mesh as PlaneMesh).size = Vector2(30, 30)
	root.add_child(ground)
