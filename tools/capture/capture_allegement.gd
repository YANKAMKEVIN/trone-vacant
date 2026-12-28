extends SceneTree
## Avant / après des modèles allégés au niveau bas, côte à côte dans la même lumière : la version du S21 à gauche, celle du
## niveau bas à droite. Un personnage est pris en pied puis en buste ; un objet (chemin .glb), une fois.
## Résultat : build/captures/allegement_<nom>.png et build/captures/allegement.json (triangles).
## Usage : godot --path . --rendering-driver opengl3 -s tools/capture/capture_allegement.gd [-- id… | res://….glb…]  (sans nom : tous)

const APART: float = 0.62

## Chargés au lancement : ces scripts citent les autoloads, absents quand celui-ci se compile.
var _bodies: GDScript
var _props: GDScript
var _camera := Camera3D.new()
var _counts := {}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	_bodies = load("res://game/characters/character_model.gd")
	_props = load("res://game/world/prop_placer.gd")
	var graphics := root.get_node("Graphics")
	graphics.apply("bas")
	root.mesh_lod_threshold = 0.0  # chaque version avec toute sa géométrie, sans les niveaux de détail automatiques
	var names: Array = Array(OS.get_cmdline_user_args())
	if names.is_empty():
		names = DataFile.load_dict(_bodies.PATH).keys().filter(func(k: String) -> bool: return not k.begins_with("_"))
		for object: String in DataFile.load_dict("res://tools/assets/objets_bas.json").objets:
			names.append("res://" + object)
	_stage()
	for name_: String in names:
		var pair: Array[Node3D] = []
		for tier: String in ["moyen", "bas"]:
			graphics.tier = tier
			pair.append(_object(name_) if name_.ends_with(".glb") else _bodies.create(name_))
		graphics.tier = "bas"
		if pair.has(null) or _triangles(pair[0]) == _triangles(pair[1]):
			continue
		await _shoot(name_.get_file().get_basename(), pair, not name_.ends_with(".glb"))
	FileAccess.open("res://build/captures/allegement.json", FileAccess.WRITE).store_string(JSON.stringify(_counts, " "))
	quit()


func _object(path: String) -> Node3D:
	return _props.place({"id": "objet", "model": path, "height": 1.2, "collider": "none"}, str(root.get_node("Graphics").model_detail()) == ModelVariants.LOW)


func _stage() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("6f6a62")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("cfd4e0")
	world.environment.ambient_light_energy = 0.55
	root.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 150, 0)
	sun.light_energy = 1.5
	root.add_child(sun)
	_camera.fov = 30.0
	root.add_child(_camera)
	_camera.make_current()


func _shoot(label: String, pair: Array[Node3D], person: bool) -> void:
	var high := 1.2
	for i in 2:
		root.add_child(pair[i])
	if person:
		high = pair[0].call("height")
	var wide: float = APART * high if person else _props.bounds(pair[0]).size.x * 0.6
	for i in 2:
		pair[i].position = Vector3(wide * (0.5 if i == 0 else -0.5), 0, 0) * (1.0 if person else 2.0)
	for i in 12:
		await process_frame
	var shots: Array[Image] = []
	shots.append(await _look(Vector3(0, high * 0.5, 0), high * 2.15 if person else maxf(high, wide * 2.2) * 2.2))
	if person:
		var frame: Skeleton3D = pair[0].get("skeleton")
		var bone := frame.find_bone("mixamorig_Head") if frame != null else -1
		if bone >= 0:
			var head := (frame.global_transform * frame.get_bone_global_pose(bone)).origin
			for i in 2:
				pair[i].position.x *= 0.62
			shots.append(await _look(Vector3(0, head.y, head.z), high * 0.95))
	var size := shots[0].get_size()
	var sheet := Image.create_empty(size.x * shots.size(), size.y, false, Image.FORMAT_RGB8)
	for i in shots.size():
		shots[i].convert(Image.FORMAT_RGB8)
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, size), Vector2i(size.x * i, 0))
	sheet.save_png("res://build/captures/allegement_%s.png" % label)
	_counts[label] = [_triangles(pair[0]), _triangles(pair[1])]
	print("Capture : %s, %d -> %d" % [label, _counts[label][0], _counts[label][1]])
	for body in pair:
		body.free()


func _look(at: Vector3, away: float) -> Image:
	_camera.global_position = at + Vector3(0, away * 0.08, -away)
	_camera.look_at(at)
	for i in 4:
		await process_frame
	return root.get_texture().get_image()


func _triangles(body: Node) -> int:
	return int(SceneStats.collect(body).triangles)
