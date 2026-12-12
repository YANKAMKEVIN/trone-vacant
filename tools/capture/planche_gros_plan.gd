extends SceneTree
## Planche des gros plans (lot B3 « héros de près », docs/tech/visage.md) : le visage des six
## héros du lot (ou la liste passée en argument) cadré comme un gros plan de dialogue (tête et
## cou), de face et de trois quarts, en studio (fond gris, lumière principale chaude, contre-jour).
## Résultat : build/planche_gros_plan/<nom>.png (nom : « planche », ou --nom=<nom>).
## Usage : xvfb-run godot --path . --resolution 1080x1080 -s tools/capture/planche_gros_plan.gd [-- kame_adulte]
## --sans-visage : la pièce « Visage » est cachée (pour vérifier le raccord avec le corps).

const OUT: String = "res://build/planche_gros_plan"
const CELL: Vector2i = Vector2i(720, 720)
const DEFAULT_IDS: Array = ["kame_adulte", "alma_adulte", "essomba", "ndoumbe", "sekou", "tidiane"]
const ANGLES: Array[float] = [0.0, 35.0]
## Hauteur de la vue (m) : tête et cou, comme un gros plan de cinéma [D].
const FRAME_M: float = 0.42


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var args := Array(OS.get_cmdline_user_args())
	var angles: Array[float] = ANGLES.duplicate()
	var no_face := args.has("--sans-visage")
	args.erase("--sans-visage")
	var file := "planche"
	for arg: String in args.duplicate():
		if arg.begins_with("--angles="):  # --angles=0,90,180 : autres angles (profil, dos)
			angles.clear()
			for a: String in arg.trim_prefix("--angles=").split(","):
				angles.append(float(a))
			args.erase(arg)
		if arg.begins_with("--nom="):
			file = arg.trim_prefix("--nom=")
			args.erase(arg)
	var ids: Array = args
	if ids.is_empty():
		ids = DEFAULT_IDS
	var studio := _studio()
	root.add_child(studio)
	var sheet := Image.create(CELL.x * angles.size(), CELL.y * ids.size(), false, Image.FORMAT_RGB8)
	for row in ids.size():
		var body := CharacterModel.create(str(ids[row]))
		if body == null:
			continue
		studio.add_child(body)
		if no_face:
			for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
				mesh.visible = mesh.name != "Visage"
		for i in 10:  # la pose de repos est jouée avant de viser la tête (Ndoumbé s'y voûte)
			await process_frame
		var camera := Camera3D.new()
		camera.fov = 28.0
		var distance := FRAME_M / 2.0 / tan(deg_to_rad(camera.fov / 2.0))
		studio.add_child(camera)
		for col in angles.size():
			body.rotation.y = deg_to_rad(angles[col])
			var target := _head_point(body) - Vector3(0, 0.05, 0)
			camera.global_position = target + Vector3(0, 0.03, -distance)
			camera.look_at(target)
			camera.make_current()
			for i in 8:
				await process_frame
			sheet.blit_rect(_grab(), Rect2i(Vector2i.ZERO, CELL), Vector2i(col * CELL.x, row * CELL.y))
		print("gros plan ", ids[row])
		camera.queue_free()
		body.queue_free()
		await process_frame
	sheet.save_png(OUT + "/" + file + ".png")
	print("Planche : build/planche_gros_plan/", file, ".png")
	quit(0)


## Point de visée : la tête dans sa pose du moment (x et z compris), à défaut l'axe du corps.
func _head_point(body: CharacterModel) -> Vector3:
	if body.skeleton != null:
		for bone in body.skeleton.get_bone_count():
			var bone_name := body.skeleton.get_bone_name(bone)
			if bone_name.ends_with("Head") and not bone_name.contains("Top"):
				var head := body.skeleton.global_transform * body.skeleton.get_bone_global_pose(bone)
				return head.origin + Vector3(0, 0.08, 0)
	return Vector3(0, body.height() * 0.93, 0)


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
	key.rotation_degrees = Vector3(-30, 155, 0)
	studio.add_child(key)
	var back := DirectionalLight3D.new()
	back.light_color = Color("ffc890")
	back.light_energy = 0.8
	back.rotation_degrees = Vector3(-20, -20, 0)
	studio.add_child(back)
	return studio


func _grab() -> Image:
	var image := root.get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	var size := image.get_size()
	var side := mini(size.x, size.y)
	var cell := image.get_region(Rect2i((size.x - side) / 2, (size.y - side) / 2, side, side))
	cell.resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
	return cell
