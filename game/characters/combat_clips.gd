class_name CombatClips
extends RefCounted
## Clips de combat communs à tous les humains (voie A, lot A2) : un seul jeu d'animations
## Mixamo (`data/personnages/clips_combat.json` → `source`), recopié sur chaque modèle. Les
## modèles n'ont pas tous le même chemin vers leur squelette (« RootNode/Skeleton3D »,
## « Node/Skeleton3D ») ni la même taille : les pistes sont refaites pour le squelette du modèle,
## les os qu'il n'a pas sont ignorés, et la position des hanches suit sa hauteur de hanches.
## Seules la rotation des os et la position des hanches sont gardées (pas d'échelle).

const PATH: String = "res://data/personnages/clips_combat.json"
## Nom de la bibliothèque ajoutée à l'AnimationPlayer du modèle (« combat/frappe_lance »).
const LIBRARY: String = "combat"
const HIPS: String = "mixamorig_Hips"

static var _data: Dictionary = {}
static var _source: Dictionary = {}
## Clips déjà reciblés, par squelette (empreinte de [method _stamp]) : cinq villageois du même corps
## partagent leurs animations au lieu de les recalculer (8 ms chacun). Au plus [constant KEPT] corps.
const KEPT: int = 24
static var _bodies: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Clip source de l'usage [param usage] (« frappe_lance »…), ou "".
static func clip_of(usage: String) -> String:
	if BattleMotions.is_motion(usage):
		return BattleMotions.clip_name(usage)
	return String((data().get("usages", {}) as Dictionary).get(usage, ""))


## Instant (s, vitesse ×1) où le coup du geste [param usage] porte dans son clip, ou 0.
static func impact_of(usage: String) -> float:
	if BattleMotions.is_motion(usage):
		return BattleMotions.impact(usage)
	return float((data().get("impacts", {}) as Dictionary).get(usage, 0.0))


## Animations de la source (nom → Animation) et hauteur de ses hanches au repos ; vide sans source.
static func source() -> Dictionary:
	if not _source.is_empty():
		return _source
	var path := String(data().get("source", ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return {}
	var root: Node = (load(path) as PackedScene).instantiate()
	_source = read(root)
	root.free()
	return _source


## Animations et hauteur des hanches d'une scène importée [param root] (sa source de clips).
static func read(root: Node) -> Dictionary:
	var players := root.find_children("*", "AnimationPlayer", true, false)
	var skeletons := root.find_children("*", "Skeleton3D", true, false)
	if players.is_empty() or skeletons.is_empty():
		return {}
	var player: AnimationPlayer = players[0]
	var anims := {}
	for name: StringName in player.get_animation_list():
		anims[String(name)] = player.get_animation(name)
	return {"animations": anims, "hanches": hips_height(skeletons[0]),
		"repos": ClipRetarget.rest_of(skeletons[0])}


## Ajoute à [param player] la bibliothèque « combat », reciblée sur [param skeleton] ; rend le
## nombre de clips ajoutés (0 sans source).
static func attach(player: AnimationPlayer, skeleton: Skeleton3D, from: Dictionary = {}) -> int:
	var src := from if not from.is_empty() else source()
	if src.is_empty() or player == null or skeleton == null:
		return 0
	var root := player.get_node(player.root_node)
	var prefix := String(root.get_path_to(skeleton))
	# La bibliothèque reste propre à chacun (un combat y ajoute ses variantes) ; les clips sont communs.
	var lib := AnimationLibrary.new()
	var clips := _retargeted(src, skeleton, prefix, _stamp(skeleton, prefix) if from.is_empty() else 0)
	for clip: String in clips:
		lib.add_animation(clip, clips[clip])
	if player.has_animation_library(LIBRARY):
		player.remove_animation_library(LIBRARY)
	player.add_animation_library(LIBRARY, lib)
	return lib.get_animation_list().size()


static func _retargeted(src: Dictionary, skeleton: Skeleton3D, prefix: String, stamp: int) -> Dictionary:
	if stamp != 0 and _bodies.has(stamp):
		return _bodies[stamp]
	var ratio := hips_height(skeleton) / maxf(0.01, float(src.get("hanches", 1.0)))
	var table := ClipRetarget.offsets(src.get("repos", {}), skeleton)
	var out := {}
	for clip: String in src.get("animations", {}):
		out[clip] = retarget(src["animations"][clip], skeleton, prefix, ratio, table)
	if stamp != 0:
		if _bodies.size() >= KEPT:
			_bodies.erase(_bodies.keys()[0])
		_bodies[stamp] = out
	return out


## Empreinte d'un squelette : son chemin, ses os et leur repos. Deux corps de même empreinte bougent pareil.
static func _stamp(skeleton: Skeleton3D, prefix: String) -> int:
	var parts: Array = [prefix]
	for b in skeleton.get_bone_count():
		parts.append_array([skeleton.get_bone_name(b), skeleton.get_bone_parent(b), skeleton.get_bone_rest(b)])
	return hash(parts)


## Copie de [param anim] pour [param skeleton] (chemin [param prefix] depuis la racine du lecteur) :
## os absents retirés, rotations corrigées par [param table] ([ClipRetarget]), position des
## hanches × [param ratio], une seule fois (pas de boucle).
static func retarget(anim: Animation, skeleton: Skeleton3D, prefix: String, ratio: float,
		table: Dictionary = {}) -> Animation:
	var out := Animation.new()
	out.length = anim.length
	out.loop_mode = Animation.LOOP_NONE
	for t in anim.get_track_count():
		var kind := anim.track_get_type(t)
		if kind != Animation.TYPE_ROTATION_3D and kind != Animation.TYPE_POSITION_3D:
			continue
		var bone := String(anim.track_get_path(t).get_concatenated_subnames())
		if skeleton.find_bone(bone) < 0 or (kind == Animation.TYPE_POSITION_3D and bone != HIPS):
			continue
		var b := skeleton.find_bone(bone)
		var parent := skeleton.get_bone_name(skeleton.get_bone_parent(b)) \
			if skeleton.get_bone_parent(b) >= 0 else ""
		var k := out.add_track(kind)
		out.track_set_path(k, NodePath("%s:%s" % [prefix, bone]))
		out.track_set_interpolation_type(k, anim.track_get_interpolation_type(t))
		for i in anim.track_get_key_count(t):
			var value: Variant = anim.track_get_key_value(t, i)
			if kind == Animation.TYPE_POSITION_3D:
				value = (value as Vector3) * ratio
			elif not table.is_empty():
				value = ClipRetarget.convert(value, bone, parent, table)
			out.track_insert_key(k, anim.track_get_key_time(t, i), value)
	return out


## Hauteur des hanches au repos, dans le repère du squelette.
static func hips_height(skeleton: Skeleton3D) -> float:
	var bone := skeleton.find_bone(HIPS)
	return skeleton.get_bone_global_rest(bone).origin.y if bone >= 0 else 1.0
