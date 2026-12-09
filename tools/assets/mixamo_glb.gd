extends SceneTree
## Fusionne des FBX exportés de Mixamo (même personnage riggé, « With Skin ») en un seul GLB
## pour le jeu : le maillage et le squelette du premier FBX, une animation nommée par FBX.
##
## Usage (depuis la racine du dépôt) :
##   godot --headless --path . -s tools/assets/mixamo_glb.gd -- SORTIE.glb repos=a.fbx marche=b.fbx …
## Le premier couple donne le maillage. Les animations sont en boucle ; le matériau est rendu
## mat (métal 0, rugosité 0,8), comme pour Kamé (vision.md : « Interdits : effet plastique »).


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("usage : -- SORTIE.glb nom=fichier.fbx [nom=fichier.fbx …]")
		quit(2)
		return
	var err := merge(args[0], Array(args.slice(1)))
	quit(0 if err == OK else 1)


func merge(out: String, pairs: Array) -> Error:
	var base: Node3D = null
	var library := AnimationLibrary.new()
	for pair: String in pairs:
		var parts := pair.split("=", false, 1)
		if parts.size() != 2:
			printerr("argument invalide : ", pair)
			return ERR_INVALID_PARAMETER
		var scene := _load_fbx(parts[1])
		if scene == null:
			return ERR_CANT_OPEN
		var player := _player(scene)
		if player == null or player.get_animation_list().is_empty():
			printerr(parts[1], " : aucune animation")
			return ERR_INVALID_DATA
		var anim: Animation = player.get_animation(player.get_animation_list()[0]).duplicate()
		anim.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(parts[0], anim)
		if base == null:
			base = scene
		else:
			scene.free()
	var player := _player(base)
	for lib_name in player.get_animation_library_list():
		player.remove_animation_library(lib_name)
	player.add_animation_library("", library)
	_matte(base)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_scene(base, state)
	if err == OK:
		err = doc.write_to_filesystem(state, out)
	print(out, " : ", "ok" if err == OK else error_string(err), ", animations ",
		library.get_animation_list())
	base.free()
	return err


func _load_fbx(path: String) -> Node3D:
	var doc := FBXDocument.new()
	var state := FBXState.new()
	if doc.append_from_file(path, state) != OK:
		printerr(path, " : lecture impossible")
		return null
	return doc.generate_scene(state) as Node3D


func _player(scene: Node) -> AnimationPlayer:
	var found := scene.find_children("*", "AnimationPlayer", true, false)
	return found[0] as AnimationPlayer if not found.is_empty() else null


func _matte(scene: Node) -> void:
	for mesh: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.mesh.surface_get_material(i) as BaseMaterial3D
			if mat != null:
				mat.metallic = 0.0
				mat.roughness = 0.8
