extends SceneTree
## Planche des coiffures (docs/tech/peaux.md, « Les cheveux ») : la tête des héros et rôles
## coiffés (ou la liste passée en argument), de face, de trois quarts et de dos, en studio neutre
## (fond gris, lumière principale chaude). Sert à relire la matière des cheveux.
## Résultat : build/planche_cheveux/planche.png (planche_avant.png avec --sans-charte).
## Usage : xvfb-run godot --path . --resolution 480x480 -s tools/capture/planche_cheveux.gd [-- kame alma]
## --sans-charte : matériau d'origine des GLB, pour l'image « avant » (planche_avant.png).
## --coiffure-seule : seule la pièce « Coiffure » est rendue (tools/assets/coiffure_a_part.py),
## pour relire son découpage (planche_coiffure.png).

const OUT: String = "res://build/planche_cheveux"
const CELL: Vector2i = Vector2i(300, 300)
const DEFAULT_IDS: Array = ["kame", "alma", "tidiane", "ndoumbe", "seydou", "mariam", "akissi", "nale"]
const ANGLES: Array[float] = [0.0, 40.0, 180.0]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var args := Array(OS.get_cmdline_user_args())
	var raw := args.has("--sans-charte")
	args.erase("--sans-charte")
	var hair_only := args.has("--coiffure-seule")
	args.erase("--coiffure-seule")
	var ids: Array = args
	if ids.is_empty():
		ids = DEFAULT_IDS
	var studio := _studio()
	root.add_child(studio)
	var sheet := Image.create(CELL.x * ANGLES.size(), CELL.y * ids.size(), false, Image.FORMAT_RGB8)
	for row in ids.size():
		var body := CharacterModel.create(str(ids[row]))
		if body == null:
			continue
		studio.add_child(body)
		if raw:
			for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
				for s in mesh.get_surface_override_material_count():
					mesh.set_surface_override_material(s, null)
		if hair_only:
			for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
				mesh.visible = mesh.name == "Coiffure"
		await process_frame
		var head := _head_height(body)
		var camera := Camera3D.new()
		camera.fov = 28.0
		studio.add_child(camera)
		for col in ANGLES.size():
			body.rotation.y = deg_to_rad(ANGLES[col])
			var target := Vector3(0, head, 0)
			camera.global_position = target + Vector3(0, 0.08, -1.25)
			camera.look_at(target)
			camera.make_current()
			for i in 8:
				await process_frame
			sheet.blit_rect(_grab(), Rect2i(Vector2i.ZERO, CELL), Vector2i(col * CELL.x, row * CELL.y))
		print("coiffure ", ids[row])
		camera.queue_free()
		body.queue_free()
		await process_frame
	var file := "planche_coiffure.png" if hair_only else ("planche_avant.png" if raw else "planche.png")
	sheet.save_png(OUT + "/" + file)
	print("Planche : build/planche_cheveux/", file)
	quit(0)


## Hauteur du haut de la tête (os Head du squelette Mixamo), ou 93 % de la taille.
func _head_height(body: CharacterModel) -> float:
	if body.skeleton != null:
		for bone in body.skeleton.get_bone_count():
			var bone_name := body.skeleton.get_bone_name(bone)
			if bone_name.ends_with("Head") and not bone_name.contains("Top"):
				return (body.skeleton.global_transform * body.skeleton.get_bone_global_pose(bone)).origin.y + 0.08
	return body.height() * 0.93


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


func _grab() -> Image:
	var image := root.get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	var size := image.get_size()
	var side := mini(size.x, size.y)
	var cell := image.get_region(Rect2i((size.x - side) / 2, (size.y - side) / 2, side, side))
	cell.resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
	return cell
