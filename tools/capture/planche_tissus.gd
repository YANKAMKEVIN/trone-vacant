extends SceneTree
## Planche des tissus et mèches (voie A, lot A5) : Kamé et Alma en pied, de face, de profil et de
## dos, au repos puis en pleine course (le mouvement secondaire doit suivre sans traverser le corps).
## Résultat : build/planche_tissus/planche.png. Usage :
##   xvfb-run godot --path . --rendering-driver opengl3 --resolution 300x420 -s tools/capture/planche_tissus.gd [-- kame alma]

const OUT: String = "res://build/planche_tissus"
const CELL: Vector2i = Vector2i(300, 420)
const ANGLES: Array[float] = [0.0, 90.0, 180.0]
## Pose : [animation (usage de modeles.json), temps de lecture en s avant la prise].
## Vitesse de course du corps pendant la prise, en m/s [D] (proche de celle de Kamé).
const RUN_SPEED: float = 3.2
const POSES: Array = [["idle", 0.6], ["run", 0.9]]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var ids: Array = Array(OS.get_cmdline_user_args())
	if ids.is_empty():
		ids = ["kame", "alma"]
	var studio := _studio()
	root.add_child(studio)
	var rows := ids.size() * POSES.size()
	var sheet := Image.create(CELL.x * ANGLES.size(), CELL.y * rows, false, Image.FORMAT_RGB8)
	var row := 0
	for id in ids:
		for pose: Array in POSES:
			for col in ANGLES.size():
				var body := CharacterModel.create(str(id))
				studio.add_child(body)
				body.rotation.y = deg_to_rad(ANGLES[col])
				body.play(String(pose[0]))
				var camera := Camera3D.new()
				camera.fov = 30.0
				studio.add_child(camera)
				var h := body.height()
				var target := Vector3(0, h * 0.52, 0)
				camera.global_position = target + Vector3(0, 0.05, -h * 2.7)
				camera.look_at(target)
				camera.make_current()
				# En course, le corps avance vraiment (les tissus traînent) ; la caméra le suit.
				var speed := RUN_SPEED if String(pose[0]) == "run" else 0.0
				var ahead := (body.global_basis * body.model.basis * Vector3.BACK).normalized()
				var offset := camera.global_position - body.global_position
				var t0 := Time.get_ticks_msec()
				var last := t0
				while Time.get_ticks_msec() - t0 < int(float(pose[1]) * 1000.0):
					await process_frame
					var now := Time.get_ticks_msec()
					body.global_position += ahead * speed * float(now - last) / 1000.0
					camera.global_position = body.global_position + offset
					last = now
				sheet.blit_rect(_grab(), Rect2i(Vector2i.ZERO, CELL), Vector2i(col * CELL.x, row * CELL.y))
				camera.queue_free()
				body.queue_free()
				await process_frame
			row += 1
		print("tissus ", id)
	sheet.save_png(OUT + "/planche.png")
	print("Planche : build/planche_tissus/planche.png")
	quit(0)


func _grab() -> Image:
	var img := root.get_viewport().get_texture().get_image()
	var out := img
	out.convert(Image.FORMAT_RGB8)
	if out.get_size() != CELL:
		out.resize(CELL.x, CELL.y)
	return out


func _studio() -> Node3D:
	var studio := Node3D.new()
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("5a5550")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("8a8070")
	environment.ambient_light_energy = 0.5
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	studio.add_child(world)
	var key := DirectionalLight3D.new()
	key.light_color = Color("fff1dc")
	key.light_energy = 1.2
	key.rotation_degrees = Vector3(-35, 150, 0)
	studio.add_child(key)
	return studio
