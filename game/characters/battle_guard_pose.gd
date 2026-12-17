class_name BattleGuardPose
extends RefCounted
## Base de combat continue : garde réelle de l'arme, sous la frappe et les réactions.

const LIBRARY := "combat_gardes"


static func prepare(usage: String, player: AnimationPlayer, skeleton: Skeleton3D) -> String:
	if usage.is_empty():
		return ""
	var source := usage if player.has_animation(usage) else \
		CombatMotionLibrary.prepare(usage, player, skeleton)
	if source.is_empty():
		return ""
	if bool(player.get_animation(source).get_meta("garde_vivante", false)):
		return source
	var key := source.replace("/", "_")
	var full := LIBRARY + "/" + key
	if player.has_animation(full):
		return full
	var pose := player.get_animation(source).duplicate() as Animation
	pose.length = 1.0
	pose.loop_mode = Animation.LOOP_LINEAR
	for track in pose.get_track_count():
		if pose.track_get_key_count(track) == 0:
			continue
		var value: Variant = pose.track_get_key_value(track, 0)
		while pose.track_get_key_count(track) > 0:
			pose.track_remove_key(track, 0)
		pose.track_insert_key(track, 0.0, value)
	if not player.has_animation_library(LIBRARY):
		player.add_animation_library(LIBRARY, AnimationLibrary.new())
	player.get_animation_library(LIBRARY).add_animation(key, pose)
	return full


static func usage_for(value: String, player: AnimationPlayer) -> String:
	if value.get_slice(":", 2) != "lance":
		return ""
	var guard := value + ":retour"
	return guard if AuthoredCombatClips.supports(guard, player) else \
		str(BattleMotions.data().appuis.retour_usage)
