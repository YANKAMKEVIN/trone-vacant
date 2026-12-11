extends SceneTree
## Rassemble des FBX de Mixamo « Without Skin » (même personnage) en une scène de clips pour le
## jeu : le squelette du premier FBX et une animation par FBX, jouée une fois. Les hanches restent
## sur place à l'horizontale (Mixamo n'offre pas « In Place » sur tous les gestes) ; leur hauteur
## est gardée (s'accroupir, tomber). La scène sert de source à [CombatClips], qui recible chaque
## clip sur le squelette des modèles.
##
## Usage (depuis la racine du dépôt) :
##   godot --headless --path . -s tools/assets/mixamo_clips.gd -- res://SORTIE.scn nom=a.fbx …
## Ajouter « +bouge » après le nom (« saut+bouge=b.fbx ») garde le déplacement horizontal ;
## « @début-fin » après le fichier (« frappe=a.fbx@0.3-1.7 », en secondes) ne garde que ce passage.

const HIPS: String = "mixamorig_Hips"


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("usage : -- res://SORTIE.scn nom=fichier.fbx [nom+bouge=fichier.fbx …]")
		quit(2)
		return
	quit(0 if build(args[0], Array(args.slice(1))) == OK else 1)


func build(out: String, pairs: Array) -> Error:
	var root := Node3D.new()
	root.name = "ClipsMixamo"
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	var library := AnimationLibrary.new()
	for pair: String in pairs:
		var parts := pair.split("=", false, 1)
		if parts.size() != 2:
			printerr("argument invalide : ", pair)
			return ERR_INVALID_PARAMETER
		var cut := parts[1].split("@")
		var scene := _load_fbx(cut[0])
		if scene == null:
			return ERR_CANT_OPEN
		var source := _player(scene)
		if source == null or source.get_animation_list().is_empty():
			printerr(parts[1], " : aucune animation")
			return ERR_INVALID_DATA
		var anim: Animation = source.get_animation(source.get_animation_list()[0]).duplicate()
		anim.loop_mode = Animation.LOOP_NONE
		if cut.size() == 2:
			var span := cut[1].split("-")
			anim = trim(anim, float(span[0]), float(span[1]))
		var name := parts[0].trim_suffix("+bouge")
		if not parts[0].ends_with("+bouge"):
			hold_in_place(anim)
		library.add_animation(name, anim)
		if root.get_child_count() == 0:
			var skeleton := scene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
			skeleton.owner = null
			skeleton.get_parent().remove_child(skeleton)
			skeleton.name = "Skeleton3D"
			root.add_child(skeleton)
			skeleton.owner = root
		scene.free()
	root.add_child(player)
	player.owner = root
	player.add_animation_library("", library)
	_rename_tracks(library)
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err == OK:
		err = ResourceSaver.save(packed, out, ResourceSaver.FLAG_COMPRESS)
	print(out, " : ", "ok" if err == OK else error_string(err), ", animations ",
		library.get_animation_list())
	root.free()
	return err


## Garde les hanches à leur place horizontale de départ (x et z de la première clé).
static func hold_in_place(anim: Animation) -> void:
	for t in anim.get_track_count():
		if anim.track_get_type(t) != Animation.TYPE_POSITION_3D:
			continue
		if String(anim.track_get_path(t).get_concatenated_subnames()) != HIPS:
			continue
		var start: Vector3 = anim.track_get_key_value(t, 0)
		for i in anim.track_get_key_count(t):
			var p: Vector3 = anim.track_get_key_value(t, i)
			anim.track_set_key_value(t, i, Vector3(start.x, p.y, start.z))


## Passage [param from]–[param to] (s) de [param anim], ramené à 0 ; bornes échantillonnées.
static func trim(anim: Animation, from: float, to: float) -> Animation:
	to = minf(to, anim.length)
	var out := Animation.new()
	out.length = to - from
	out.loop_mode = Animation.LOOP_NONE
	for t in anim.get_track_count():
		var kind := anim.track_get_type(t)
		var k := out.add_track(kind)
		out.track_set_path(k, anim.track_get_path(t))
		out.track_set_interpolation_type(k, anim.track_get_interpolation_type(t))
		out.track_insert_key(k, 0.0, _sample(anim, t, kind, from))
		for i in anim.track_get_key_count(t):
			var time := anim.track_get_key_time(t, i)
			if time > from + 0.001 and time < to - 0.001:
				out.track_insert_key(k, time - from, anim.track_get_key_value(t, i))
		out.track_insert_key(k, to - from, _sample(anim, t, kind, to))
	return out


static func _sample(anim: Animation, t: int, kind: int, time: float) -> Variant:
	if kind == Animation.TYPE_ROTATION_3D:
		return anim.rotation_track_interpolate(t, time)
	if kind == Animation.TYPE_POSITION_3D:
		return anim.position_track_interpolate(t, time)
	if kind == Animation.TYPE_SCALE_3D:
		return anim.scale_track_interpolate(t, time)
	return anim.track_get_key_value(t, 0)


## Pistes rattachées au squelette de la scène (« Skeleton3D:os »).
static func _rename_tracks(library: AnimationLibrary) -> void:
	for name in library.get_animation_list():
		var anim := library.get_animation(name)
		for t in anim.get_track_count():
			var bone := anim.track_get_path(t).get_concatenated_subnames()
			anim.track_set_path(t, NodePath("Skeleton3D:" + bone))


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
