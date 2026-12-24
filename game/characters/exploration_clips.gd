class_name ExplorationClips
extends RefCounted
## Clips Mixamo de l'exploration (gestes, arrêt, demi-tour, nage) recopiés sur un modèle
## mixamorig : bibliothèque « exploration » de son AnimationPlayer (« exploration/saut »).
## Source et réglages : `data/player/clips_exploration.json`. Le reciblage ([ClipRetarget],
## commun avec [CombatClips]) remet chaque os dans la direction de l'os source : un modèle aux
## bras le long du corps garde des bras justes avec des clips faits en T.
## Seules la rotation des os et la position des hanches sont gardées. Une bibliothèque est
## faite une fois par fichier de modèle (cache), puis partagée.

const PATH: String = "res://data/player/clips_exploration.json"
const LIBRARY: String = "exploration"
const HIPS: String = "mixamorig_Hips"
## Os qui touchent le sol, pour poser le héros au début et à la fin d'une montée.
const FEET: Array[String] = ["mixamorig_LeftFoot", "mixamorig_RightFoot",
	"mixamorig_LeftToeBase", "mixamorig_RightToeBase"]
## Pas d'échantillonnage de l'avance des hanches (mode « racine »), en secondes.
const ROOT_STEP: float = 1.0 / 30.0

static var _data: Dictionary = {}
## Source lue ([method CombatClips.read] : animations, hanches, repos), vide sans source.
static var _source: Dictionary = {}
## Bibliothèques déjà reciblées, par fichier de modèle.
static var _built: Dictionary = {}


## Correspondance d'un squelette source vers un modèle ([ClipRetarget] pour les rotations,
## hauteur des hanches pour leur position).
class Mapping:
	var skeleton: Skeleton3D
	var table: Dictionary = {}
	var source_hips: float = 1.0
	var ratio: float = 1.0

	func has_bone(bone: String) -> bool:
		return skeleton.find_bone(bone) >= 0

	func rotation(bone: String, local: Quaternion) -> Quaternion:
		var b := skeleton.find_bone(bone)
		var p := skeleton.get_bone_parent(b)
		return ClipRetarget.convert(local, bone, skeleton.get_bone_name(p) if p >= 0 else "", table)

	func hips_position(source_position: Vector3) -> Vector3:
		return source_position * ratio


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Réglages du clip [param clip] ({} s'il n'est pas décrit).
static func settings(clip: String) -> Dictionary:
	var found: Variant = (data().get("clips", {}) as Dictionary).get(clip, {})
	return found if found is Dictionary else {}


## Source des clips (scène faite par `tools/assets/mixamo_clips.gd`), lue une fois ; {} sans.
static func source() -> Dictionary:
	if _source.is_empty():
		var path := String(data().get("source", ""))
		if not path.is_empty() and ResourceLoader.exists(path):
			var root: Node = (load(path) as PackedScene).instantiate()
			_source = CombatClips.read(root)
			root.free()
	return _source


## Ajoute la bibliothèque « exploration » à [param player], reciblée sur [param skeleton] ;
## [param key] : fichier du modèle (cache). Rend le nombre de clips (0 sans source).
static func attach(player: AnimationPlayer, skeleton: Skeleton3D, key: String) -> int:
	var src := source()
	if src.is_empty() or player == null or skeleton == null or skeleton.find_bone(HIPS) < 0:
		return 0
	var root := player.get_node(player.root_node)
	var prefix := String(root.get_path_to(skeleton))
	var cache_key := "%s|%s" % [key, prefix]
	if not _built.has(cache_key):
		_built[cache_key] = build(src, skeleton, prefix)
	if player.has_animation_library(LIBRARY):
		player.remove_animation_library(LIBRARY)
	var lib: AnimationLibrary = _built[cache_key]
	player.add_animation_library(LIBRARY, lib)
	return lib.get_animation_list().size()


## Nom complet du clip [param clip] dans le lecteur (« exploration/saut »).
static func full_name(clip: String) -> String:
	return "%s/%s" % [LIBRARY, clip]


## Bibliothèque reciblée de la source [param src] pour [param skeleton] (pistes « prefix:os »).
static func build(src: Dictionary, skeleton: Skeleton3D, prefix: String) -> AnimationLibrary:
	var map := Mapping.new()
	map.skeleton = skeleton
	map.table = ClipRetarget.offsets(src.get("repos", {}), skeleton)
	map.source_hips = maxf(0.0001, float(src.get("hanches", 1.0)))
	map.ratio = CombatClips.hips_height(skeleton) / map.source_hips
	var anims: Dictionary = src.get("animations", {})
	var lib := AnimationLibrary.new()
	var clips: Dictionary = data().get("clips", {})
	for clip: String in clips:
		var from := String((clips[clip] as Dictionary).get("de", clip))
		if anims.has(from):
			lib.add_animation(clip, retarget_clip(anims[from], map, prefix, clips[clip],
				_hips_rest(skeleton)))
	return lib


## Copie reciblée de [param anim] : part [debut, fin] du clip ramenée à 0, os absents retirés,
## hanches traitées selon `hanches` (sur_place, fixe), boucle selon `boucle`.
static func retarget_clip(anim: Animation, retarget: Mapping, prefix: String,
		cfg: Dictionary, hips_rest: Vector3) -> Animation:
	var start := float(cfg.get("debut", 0.0))
	var end := minf(float(cfg.get("fin", anim.length)), anim.length)
	var out := Animation.new()
	out.length = maxf(0.05, end - start)
	out.loop_mode = Animation.LOOP_LINEAR if bool(cfg.get("boucle", false)) else Animation.LOOP_NONE
	for t in anim.get_track_count():
		var kind := anim.track_get_type(t)
		var bone := String(anim.track_get_path(t).get_concatenated_subnames())
		if not retarget.has_bone(bone):
			continue
		if kind == Animation.TYPE_ROTATION_3D:
			var k := out.add_track(kind)
			out.track_set_path(k, NodePath("%s:%s" % [prefix, bone]))
			for i in anim.track_get_key_count(t):
				var at := anim.track_get_key_time(t, i)
				if at >= start - 0.001 and at <= end + 0.001:
					out.rotation_track_insert_key(k, maxf(0.0, at - start),
						retarget.rotation(bone, anim.track_get_key_value(t, i)))
		elif kind == Animation.TYPE_POSITION_3D and bone == HIPS:
			var mode := str(cfg.get("hanches", ""))
			var rise := bool(cfg.get("montee", false))
			_hips_track(out, anim, t, retarget, "%s:%s" % [prefix, bone], start, end, mode, rise,
				hips_rest)
			if mode == "racine":
				out.set_meta("avance", _curve(anim, t, retarget, start, end, 2, false))
				out.set_meta("avance_part", _curve(anim, t, retarget, start, end, 2, true))
			if rise:
				out.set_meta("montee_part", _curve(anim, t, retarget, start, end, 1, true))
	if bool(cfg.get("montee", false)):
		_ground_hips(out, retarget.skeleton, prefix, hips_rest)
	return out


## Montée retirée du clip (le jeu élève le corps) : les hanches sont posées pour que le pied le
## plus bas touche le sol au début et à la fin, et passent d'une hauteur à l'autre au rythme de la
## montée. Sans cela, un clip pris en cours d'escalade gardait ses hanches hautes et le héros
## flottait au-dessus du rebord, puis tombait à la fin du geste.
static func _ground_hips(out: Animation, skeleton: Skeleton3D, prefix: String,
		hips_rest: Vector3) -> void:
	var k := out.find_track(NodePath("%s:%s" % [prefix, HIPS]), Animation.TYPE_POSITION_3D)
	if k < 0:
		return
	var from := hips_rest.y - _lowest_foot(out, skeleton, prefix, 0.0)
	var to := hips_rest.y - _lowest_foot(out, skeleton, prefix, out.length)
	for i in out.track_get_key_count(k):
		var time := out.track_get_key_time(k, i)
		var part := clampf(curve_at(out, "montee_part", time, time / out.length), 0.0, 1.0)
		var p: Vector3 = out.track_get_key_value(k, i)
		p.y = lerpf(from, to, part)
		out.track_set_key_value(k, i, p)


## Écart au repos (unités du squelette) du pied le plus bas à l'instant [param time], hanches à
## leur hauteur de repos : négatif si un pied descend sous le sol, positif s'il flotte.
static func _lowest_foot(anim: Animation, skeleton: Skeleton3D, prefix: String,
		time: float) -> float:
	var lowest := INF
	for bone: String in FEET:
		var b := skeleton.find_bone(bone)
		if b < 0:
			continue
		var rest_y := skeleton.get_bone_global_rest(b).origin.y
		var posed := Transform3D.IDENTITY
		while b >= 0:
			var local := skeleton.get_bone_rest(b)
			var t := anim.find_track(NodePath("%s:%s" % [prefix, skeleton.get_bone_name(b)]),
				Animation.TYPE_ROTATION_3D)
			if t >= 0:
				local.basis = Basis(anim.rotation_track_interpolate(t, time))
			posed = local * posed
			b = skeleton.get_bone_parent(b)
		lowest = minf(lowest, posed.origin.y - rest_y)
	return lowest if lowest < INF else 0.0


## Déplacement des hanches sur l'axe [param axis] (1 : hauteur, 2 : avant), en mètres depuis le
## début, tous les [constant ROOT_STEP] s ; [param part] : rapporté au déplacement total (0 → 1),
## vide s'il est presque nul. Le jeu déplace le corps de ce déplacement retiré du clip.
static func _curve(anim: Animation, t: int, retarget: Mapping, start: float, end: float,
		axis: int, part: bool) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var first := anim.position_track_interpolate(t, start)
	var total := retarget.hips_position(anim.position_track_interpolate(t, end) - first)[axis]
	if part and absf(total) < 0.05:
		return out
	var at := start
	while at <= end + 0.0001:
		var moved: float = retarget.hips_position(anim.position_track_interpolate(t, at) - first)[axis]
		out.append(moved / total if part else moved)
		at += ROOT_STEP
	return out


## Valeur de la courbe [param meta] (« avance », « avance_part », « montee_part ») du clip
## [param anim] à l'instant [param time] ; [param fallback] si le clip n'en a pas.
static func curve_at(anim: Animation, meta: String, time: float, fallback: float = 0.0) -> float:
	var curve: PackedFloat32Array = anim.get_meta(meta, PackedFloat32Array())
	if curve.is_empty():
		return fallback
	var f := clampf(time / ROOT_STEP, 0.0, float(curve.size() - 1))
	var i := mini(int(f), curve.size() - 1)
	var j := mini(i + 1, curve.size() - 1)
	return lerpf(curve[i], curve[j], f - float(i))


## Avance (m) du clip [param anim] à l'instant [param time] (mode « racine »), 0 sinon.
static func root_advance(anim: Animation, time: float) -> float:
	return curve_at(anim, "avance", time)


## Piste des hanches : position source ramenée à la cible, autour de son repos. hanches :
## « sur_place » retire l'avance horizontale (droite du début à la fin), « fixe » aussi la
## montée, « racine » tout déplacement horizontal (le jeu avance le corps de l'avance du clip) ;
## [param rise] (montee) : toute la montée est retirée (le jeu élève le corps comme le clip).
static func _hips_track(out: Animation, anim: Animation, t: int, retarget: Mapping,
		path: String, start: float, end: float, mode: String, rise: bool, hips_rest: Vector3) -> void:
	var first := anim.position_track_interpolate(t, start)
	var last := anim.position_track_interpolate(t, end)
	var span := maxf(0.001, end - start)
	var k := out.add_track(Animation.TYPE_POSITION_3D)
	out.track_set_path(k, NodePath(path))
	var source_rest := Vector3(0.0, retarget.source_hips, 0.0)
	for i in anim.track_get_key_count(t):
		var at := anim.track_get_key_time(t, i)
		if at < start - 0.001 or at > end + 0.001:
			continue
		var p: Vector3 = anim.track_get_key_value(t, i)
		var drift := (last - first) * clampf((at - start) / span, 0.0, 1.0)
		if mode == "racine":
			p.x = 0.0
			p.z = 0.0
		elif mode == "sur_place" or mode == "fixe":
			p.x -= first.x + drift.x
			p.z -= first.z + drift.z
		if rise:
			p.y = first.y
		elif mode == "fixe":
			p.y -= drift.y
		var offset := retarget.hips_position(p - source_rest)
		out.position_track_insert_key(k, maxf(0.0, at - start), hips_rest + offset)


static func _hips_rest(skeleton: Skeleton3D) -> Vector3:
	var bone := skeleton.find_bone(HIPS)
	return skeleton.get_bone_rest(bone).origin if bone >= 0 else Vector3.ZERO
