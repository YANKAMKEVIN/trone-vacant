class_name CombatMotionLibrary
extends RefCounted
## Fabrique à la demande les clips propres aux techniques. Cache borné par modèle.


static func supports(value: String, player: AnimationPlayer, entry: Dictionary = {}) -> bool:
	if player == null:
		return false
	if AuthoredCombatClips.supports(value, player):
		return true
	if not BattleMotions.is_motion(value):
		return player.has_animation(CombatClips.LIBRARY + "/" + CombatClips.clip_of(value))
	var spec := BattleMotions.recipe(value)
	return not spec.is_empty() and player.has_animation(_base(spec, entry))


static func marker(value: String, entry: Dictionary = {},
		player: AnimationPlayer = null) -> float:
	if AuthoredCombatClips.supports(value, player):
		return float(AuthoredCombatClips.entry(value, player).contact_s)
	return BattleMotions.impact(value, String(entry.get("squelette", "mixamo"))) \
		if BattleMotions.is_motion(value) else CombatClips.impact_of(value)


static func prepare(value: String, player: AnimationPlayer, skeleton: Skeleton3D,
		entry: Dictionary = {}) -> String:
	var authored := AuthoredCombatClips.prepare(value, player, skeleton)
	if not authored.is_empty():
		return authored
	if skeleton == null or not supports(value, player, entry):
		return ""
	if not BattleMotions.is_motion(value):
		return CombatClips.LIBRARY + "/" + CombatClips.clip_of(value)
	var name := BattleMotions.clip_name(value)
	var full := CombatClips.LIBRARY + "/" + name
	var recent: Array = player.get_meta("gestes_recents", [])
	recent.erase(name)
	recent.append(name)
	if not player.has_animation(full):
		if not player.has_animation_library(CombatClips.LIBRARY):
			player.add_animation_library(CombatClips.LIBRARY, AnimationLibrary.new())
		var spec := BattleMotions.recipe(value)
		var rig := String(entry.get("squelette", "mixamo"))
		var variant := CombatMotionBaker.bake(player.get_animation(_base(spec, entry)),
			spec, skeleton, rig)
		player.get_animation_library(CombatClips.LIBRARY).add_animation(name, variant)
	var limit := int(BattleMotions.data().get("cache_max", 24))
	while recent.size() > maxi(2, limit):
		var index := 0
		var active := String(player.get_meta("mouvement_actif", ""))
		while String(recent[index]) == active or String(recent[index]) == name:
			index += 1
		var oldest := String(recent[index])
		recent.remove_at(index)
		player.get_animation_library(CombatClips.LIBRARY).remove_animation(oldest)
	player.set_meta("gestes_recents", recent)
	return full


static func _base(spec: Dictionary, entry: Dictionary) -> String:
	if String(entry.get("squelette", "mixamo")) != "mixamo":
		return String(entry.get("clips", {}).get("attack", ""))
	return CombatClips.LIBRARY + "/" + String(spec.base)
