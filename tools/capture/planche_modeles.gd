extends SceneTree
## Planche des objets modelés dans le moteur ([ModeledProp]) sans lancer le jeu, un homme de 1,8 m à
## côté pour l'échelle : `godot -s tools/capture/planche_modeles.gd -- <image.png> <fichier.json>[:forme]…`
## (sous Xvfb). Une case par silhouette.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var world := Node3D.new()
	root.add_child(world)
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_COLOR
	sky.environment.background_color = Color("a9b8c8")
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color = Color("7d8698")
	sky.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 40, 0)
	sun.light_color = Color("ffe8c7")
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	world.add_child(sun)
	var ground := MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	(ground.mesh as PlaneMesh).size = Vector2(300, 300)
	var dirt := StandardMaterial3D.new()
	dirt.albedo_color = Color("8f8468")
	ground.material_override = dirt
	world.add_child(ground)
	var x := 0.0
	var tall := 0.0
	var placer: GDScript = load("res://game/world/prop_placer.gd")
	var modeled: GDScript = load("res://game/world/modeled_prop.gd")
	for item in args.slice(1):
		var parts := item.replace("res://", "").split(":")
		var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(parts[0]))
		for variant in int(spec.variantes):
			var line := {"id": "x", "model": parts[0], "position": [x, 0, 0], "height": spec.hauteur, "collider": "none"}
			if parts.size() > 1:
				line["forme"] = parts[1]
			while modeled.variant_of(spec, line.id) != variant:
				line.id = str(line.id) + "i"
			world.add_child(placer.place(line))
			x += float(spec.hauteur) * 0.85
			tall = maxf(tall, float(spec.hauteur))
	var man := MeshInstance3D.new()
	man.mesh = CapsuleMesh.new()
	(man.mesh as CapsuleMesh).radius = 0.22
	(man.mesh as CapsuleMesh).height = 1.8
	man.position = Vector3(-tall * 0.45, 0.9, 0)
	world.add_child(man)
	var camera := Camera3D.new()
	camera.fov = 30.0
	world.add_child(camera)
	var middle := Vector3(x / 2.0 - tall * 0.6, tall * 0.48, 0)
	camera.position = middle + Vector3(0, tall * 0.12, maxf(tall * 1.9, x * 1.15))
	camera.look_at(middle)
	camera.make_current()
	for i in 6:
		await process_frame
	root.get_texture().get_image().save_png(args[0])
	quit()
