extends SceneTree
## Fiche de référence d'un personnage pour sa planche 2D (docs/tech/deux_d.md) : son modèle 3D en
## pied, de face, de profil et de dos, sur un fond gris uni, en lumière douce. La fiche sert de
## référence à la génération de la planche peinte (même tenue, mêmes couleurs que le jeu 3D).
## Usage : xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 1536x768
##   -s tools/capture/fiche_2d.gd -- --perso=fatou[,bakary…] [--sortie=build/fiches_2d]

## Face, profil, dos (le modèle regarde vers −z, la caméra est en +z).
const VIEWS: Array[float] = [180.0, 90.0, 0.0]
const CELL: Vector2i = Vector2i(512, 768)


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var ids: Array[String] = []
	var out := "res://build/fiches_2d"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--perso="):
			for id in arg.trim_prefix("--perso=").split(","):
				ids.append(id)
		elif arg.begins_with("--sortie="):
			out = arg.trim_prefix("--sortie=")
	DirAccess.make_dir_recursive_absolute(out)
	var stage := _stage()
	root.add_child(stage)
	for id in ids:
		if not CharacterModel.has_model(id):
			print("Pas de modèle 3D : ", id)
			continue
		var sheet := Image.create(CELL.x * VIEWS.size(), CELL.y, false, Image.FORMAT_RGB8)
		var body := CharacterModel.create(id)
		stage.add_child(body)
		body.play("idle")
		var camera := stage.get_node("Camera") as Camera3D
		camera.size = body.height() * 1.12
		camera.position = Vector3(0, body.height() * 0.5, 6.0)
		for i in VIEWS.size():
			body.rotation.y = deg_to_rad(VIEWS[i])
			for f in 8:
				await process_frame
			var shot := root.get_viewport().get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			# Le personnage est au centre de l'image : on en garde la case du milieu.
			sheet.blit_rect(shot, Rect2i((shot.get_width() - CELL.x) / 2, (shot.get_height() - CELL.y) / 2,
				CELL.x, CELL.y),
				Vector2i(i * CELL.x, 0))
		var path := "%s/%s.png" % [out, id]
		sheet.save_png(path)
		print("Fiche : ", path)
		body.queue_free()
		await process_frame
	quit(0)


## Fond gris uni, lumière douce de face, caméra orthogonale à hauteur de poitrine.
func _stage() -> Node3D:
	var stage := Node3D.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("8a8a8a")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color.WHITE
	environment.ambient_light_energy = 0.6
	var world := WorldEnvironment.new()
	world.environment = environment
	stage.add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-30, 20, 0)
	light.light_energy = 1.2
	stage.add_child(light)
	var camera := Camera3D.new()
	camera.name = "Camera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.current = true
	stage.add_child(camera)
	return stage
