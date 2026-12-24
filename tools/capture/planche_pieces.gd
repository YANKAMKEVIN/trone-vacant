extends SceneTree
## Planche de pièces modelées, sans lancer le jeu : `godot -s tools/capture/planche_pieces.gd -- <dossier de assets/decor> <image.png> pièce…`
## (sous Xvfb). Même matière que dans le jeu ; un homme de 1,8 m sert d'échelle.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var world := Node3D.new()
	root.add_child(world)
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_COLOR
	sky.environment.background_color = Color("b9a894")
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color = Color("8a8fa0")
	sky.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 40, 0)
	sun.light_color = Color("ffe0b0")
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	world.add_child(sun)
	var paint := ShaderMaterial.new()
	paint.shader = load("res://game/world/wind_kit.gdshader")
	paint.set_shader_parameter("grain", load("res://assets/decor/prologue/textures/terre.jpg")
		if ResourceLoader.exists("res://assets/decor/prologue/textures/terre.jpg") else null)
	var camera := Camera3D.new()
	camera.fov = 30.0
	world.add_child(camera)
	camera.make_current()
	var man := MeshInstance3D.new()
	man.mesh = CapsuleMesh.new()
	(man.mesh as CapsuleMesh).radius = 0.25
	(man.mesh as CapsuleMesh).height = 1.8
	world.add_child(man)
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.mesh = PlaneMesh.new()
	(floor_mesh.mesh as PlaneMesh).size = Vector2(400, 400)
	var dirt := StandardMaterial3D.new()
	dirt.albedo_color = Color("8a6a55")
	floor_mesh.material_override = dirt
	world.add_child(floor_mesh)
	var names := args.slice(2)
	var columns := ceili(sqrt(names.size() * 1.4))
	var tile := Vector2i(1920 / columns, 1920 / columns * 3 / 4)
	var sheet := Image.create(tile.x * columns, tile.y * ceili(float(names.size()) / columns), false, Image.FORMAT_RGB8)
	for i in names.size():
		var piece := (load("res://assets/decor/%s/%s.glb" % [args[0], names[i]]) as PackedScene).instantiate() as Node3D
		world.add_child(piece)
		var box := AABB()
		for mesh: MeshInstance3D in piece.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = paint
			box = box.merge(mesh.global_transform * mesh.get_aabb())
		var span := maxf(box.size.length(), 2.5)
		var heart := box.get_center()
		camera.position = heart + Vector3(0.55, 0.35, 1.0).normalized() * span * 1.95
		camera.look_at(heart)
		man.position = Vector3(box.end.x + 0.6, 0.9, box.end.z)
		for k in 4:
			await process_frame
		var shot := root.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		var wide := shot.get_height() * 4 / 3
		shot = shot.get_region(Rect2i((shot.get_width() - wide) / 2, 0, wide, shot.get_height()))
		shot.resize(tile.x, tile.y)
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, tile), Vector2i(i % columns, i / columns) * tile)
		piece.queue_free()
	sheet.save_png(args[1])
	quit()
