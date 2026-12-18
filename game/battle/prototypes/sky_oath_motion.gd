class_name SkyOathMotion
extends RefCounted
## Clip du prototype cuit à partir de la garde réelle ; deux mains résolues sur le même manche.
const CLIP := "prototype_serment/serment"

static func spec() -> Dictionary:
	return DataFile.load_dict("res://data/battle/prototypes/serment_du_ciel.json")

static func pose_at(t: float) -> Dictionary:
	var keys: Array = spec().poses
	for i in range(1, keys.size()):
		if t <= float(keys[i].t):
			var a: Dictionary = keys[i - 1]
			var b: Dictionary = keys[i]
			var k := smoothstep(float(a.t), float(b.t), t)
			return {"main": vector(a.main).lerp(vector(b.main), k),
				"axe": vector(a.axe).lerp(vector(b.axe), k).normalized(),
				"torse": lerpf(float(a.torse), float(b.torse), k),
				"genoux": lerpf(float(a.genoux), float(b.genoux), k)}
	return {"main": vector(keys[-1].main), "axe": vector(keys[-1].axe).normalized(), "torse": 0.0, "genoux": 0.0}

static func vector(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))

static func prepare(model: KameModel) -> Animation:
	if model.player.has_animation(CLIP): return model.player.get_animation(CLIP)
	var usage := BattleMotions.usage("percee", "lance", "estoc") + ":retour"
	var source_name := BattleGuardPose.prepare(usage, model.player, model.skeleton)
	var source := model.player.get_animation(source_name)
	var out := source.duplicate(true) as Animation
	out.loop_mode = Animation.LOOP_NONE
	out.length = float(spec().duree_s)
	for track in out.get_track_count():
		while out.track_get_key_count(track) > 0: out.track_remove_key(track, 0)
	var tracks := CombatArmPose._tracks(out)
	var sk := model.skeleton
	var scale_ := CombatClips.hips_height(sk) / 0.95
	for frame in int(ceil(out.length * float(spec().hz))) + 1:
		var t := minf(out.length, float(frame) / float(spec().hz))
		var pose := pose_at(t)
		for track in out.get_track_count():
			if source.track_get_key_count(track) == 0: continue
			var value: Variant = source.track_get_key_value(track, 0)
			var bone := str(out.track_get_path(track).get_concatenated_subnames())
			if out.track_get_type(track) == Animation.TYPE_ROTATION_3D:
				var angle := 0.0
				if bone.ends_with("Spine2"): angle = float(pose.torse)
				if bone.ends_with("UpLeg"): angle = -float(pose.genoux)
				elif bone.ends_with("Leg"): angle = float(pose.genoux) * 1.8
				value = (value as Quaternion) * Quaternion(Vector3.RIGHT, deg_to_rad(angle))
			out.track_insert_key(track, t, value)
		var target: Vector3 = pose.main * scale_
		CombatArmPose._solve(out, sk, tracks, "Right", target, {"axe": pose.axe}, t, 1.0)
		var fk := CombatArmPose.poses(out, sk, tracks, t)
		var right := sk.find_bone("mixamorig_RightHand")
		target = fk[right].origin + (pose.axe as Vector3) * 0.3 * scale_
		CombatArmPose._solve(out, sk, tracks, "Left", target, {"axe": pose.axe}, t, 1.0)
	if not model.player.has_animation_library("prototype_serment"):
		model.player.add_animation_library("prototype_serment", AnimationLibrary.new())
	model.player.get_animation_library("prototype_serment").add_animation("serment", out)
	return out

static func play(model: KameModel, rate: float) -> void:
	prepare(model)
	var root := model.tree.tree_root as AnimationNodeBlendTree
	(root.get_node("combat_clip") as AnimationNodeAnimation).animation = CLIP
	var shot := root.get_node("combat") as AnimationNodeOneShot
	shot.fadein_time = 0.08
	shot.fadeout_time = 0.12
	model.tree.set("parameters/combat_rate/scale", rate)
	model.tree.set("parameters/combat/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
