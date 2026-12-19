class_name AuthoredCombatClips
extends RefCounted
## Les pistes Blender sont reciblées sans recette procédurale ni nouvelle IK des bras.

const PATH := "res://data/personnages/animations_originales.json"
const LIBRARY := "combat_originaux"
static var _data: Dictionary = {}
static var _sources: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func entry(usage: String, player: AnimationPlayer) -> Dictionary:
	if player == null or not BattleMotions.is_motion(usage) \
			or not bool(player.get_meta("originaux_autorises", true)):
		return {}
	var figure := str(player.get_meta("figure_originale", ""))
	var own: Dictionary = data().figures.get(figure, {})
	if own.is_empty() or usage.get_slice(":", 2) != str(own.arme) \
			or not usage.get_slice(":", 3) in ["melee", "estoc"]:
		return {}
	var spec: Dictionary = own.techniques.get(usage.get_slice(":", 1), {}).duplicate(true)
	if spec.is_empty():
		return {}
	spec.merge({"source": own.source, "prise": own.prise,
		"garde": usage.get_slice(":", 5) == "retour"})
	return spec


static func supports(usage: String, player: AnimationPlayer) -> bool:
	var spec := entry(usage, player)
	return not spec.is_empty() and _source(str(spec.source)).get("animations", {}).has(spec.clip)


static func name_of(usage: String, player: AnimationPlayer) -> String:
	var spec := entry(usage, player)
	if spec.is_empty():
		return ""
	return LIBRARY + "/" + str(spec.clip) + ("_garde" if spec.garde else "")


static func prepare(usage: String, player: AnimationPlayer, skeleton: Skeleton3D) -> String:
	if skeleton == null or not supports(usage, player):
		return ""
	var name := name_of(usage, player)
	if player.has_animation(name):
		return name
	var spec := entry(usage, player)
	var living: Dictionary = spec.get("garde_vivante", {}) if spec.garde else {}
	var src := _source(str(living.get("source", spec.source)))
	var source_clip := str(living.get("clip", spec.clip))
	if not src.get("animations", {}).has(source_clip):
		return ""
	var root := player.get_node(player.root_node)
	var prefix := str(root.get_path_to(skeleton))
	var ratio := CombatClips.hips_height(skeleton) / maxf(float(src.hanches), 0.01)
	var anim := CombatClips.retarget(src.animations[source_clip], skeleton, prefix, ratio,
		ClipRetarget.offsets(src.repos, skeleton))
	if not living.is_empty():
		anim.loop_mode = Animation.LOOP_LINEAR
		anim.set_meta("garde_vivante", true)
	elif spec.garde:
		anim.length = float(data().garde_s)
		anim.loop_mode = Animation.LOOP_NONE
		for track in anim.get_track_count():
			var value: Variant = anim.track_get_key_value(track, 0)
			while anim.track_get_key_count(track) > 0:
				anim.track_remove_key(track, 0)
			anim.track_insert_key(track, 0.0, value)
	if not player.has_animation_library(LIBRARY):
		player.add_animation_library(LIBRARY, AnimationLibrary.new())
	player.get_animation_library(LIBRARY).add_animation(name.get_slice("/", 1), anim)
	return name


static func _source(path: String) -> Dictionary:
	if _sources.has(path):
		return _sources[path]
	if not ResourceLoader.exists(path):
		return {}
	var scene := (load(path) as PackedScene).instantiate()
	var src := CombatClips.read(scene)
	scene.free()
	_sources[path] = src
	return src
