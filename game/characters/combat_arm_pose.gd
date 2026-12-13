class_name CombatArmPose
extends RefCounted
## Prises à deux bras : cinématique inverse analytique, cuite dans les clips (aucun coût/image).


static func bake(clip: Animation, skeleton: Skeleton3D, spec: Dictionary) -> void:
	var grips: Dictionary = spec.get("prises", {})
	if grips.is_empty():
		return
	var tracks := _tracks(clip)
	var source := clip.duplicate(true) as Animation
	var scale := CombatClips.hips_height(skeleton) / 0.95
	var impact := float(spec.impact) * float(spec.duree)
	var prep := impact * float(spec.rythme.charge_fin)
	var hz := float(BattleMotions.data().get("clips_hz", 30))
	for frame in int(ceil(clip.length * hz)) + 1:
		var t := minf(clip.length, float(frame) / hz)
		var weight := smoothstep(0, prep, t) if t <= impact else \
			1.0 - smoothstep(impact + float(spec.rythme.suivi), clip.length, t)
		for side: String in grips:
			for part in ["Arm", "ForeArm", "Hand"]:
				var key: String = "mixamorig_" + side + String(part) + ":r"
				if tracks.has(key):
					var track := int(tracks[key])
					clip.rotation_track_insert_key(track, t,
						source.rotation_track_interpolate(track, t))
		for side: String in grips:
			var grip: Dictionary = grips[side]
			var raw: Array = grip.cible
			var target := Vector3(float(raw[0]), float(raw[1]), float(raw[2])) * scale
			_solve(clip, skeleton, tracks, side, target, grip, t, weight)


static func poses(clip: Animation, sk: Skeleton3D, tracks: Dictionary, t: float) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for bone in sk.get_bone_count():
		var name := String(sk.get_bone_name(bone))
		var rest := sk.get_bone_rest(bone)
		var rot := rest.basis.get_rotation_quaternion()
		var pos := rest.origin
		if tracks.has(name + ":r"):
			rot = clip.rotation_track_interpolate(int(tracks[name + ":r"]), t)
		if tracks.has(name + ":p"):
			pos = clip.position_track_interpolate(int(tracks[name + ":p"]), t)
		var xf := Transform3D(Basis(rot), pos)
		var parent := sk.get_bone_parent(bone)
		out.append(out[parent] * xf if parent >= 0 else xf)
	return out


static func _solve(clip: Animation, sk: Skeleton3D, tracks: Dictionary, side: String,
		target: Vector3, grip: Dictionary, t: float, weight: float) -> void:
	var upper := sk.find_bone("mixamorig_" + side + "Arm")
	var lower := sk.find_bone("mixamorig_" + side + "ForeArm")
	var hand := sk.find_bone("mixamorig_" + side + "Hand")
	if mini(upper, mini(lower, hand)) < 0:
		return
	var ids: Array[int] = [upper, lower, hand]
	var original: Array[Quaternion] = []
	for id in ids:
		var key := String(sk.get_bone_name(id)) + ":r"
		if not tracks.has(key):
			return
		original.append(clip.rotation_track_interpolate(int(tracks[key]), t))
	var fk := poses(clip, sk, tracks, t)
	var a := fk[upper].origin
	var b := fk[lower].origin
	var c := fk[hand].origin
	var l1 := a.distance_to(b)
	var l2 := b.distance_to(c)
	var direction := (target - a).normalized()
	var distance := clampf(a.distance_to(target), absf(l1 - l2) + 0.001, l1 + l2 - 0.001)
	var cosine := clampf((l1 * l1 + distance * distance - l2 * l2) / (2 * l1 * distance), -1, 1)
	var pole := Vector3(1 if side == "Left" else -1, -0.5, 0)
	var bend := (pole - direction * pole.dot(direction)).normalized()
	var elbow := a + direction * l1 * cosine + bend * l1 * sqrt(1 - cosine * cosine)
	_set_rotation(clip, sk, tracks, upper, fk, b - a, elbow - a, t)
	fk = poses(clip, sk, tracks, t)
	_set_rotation(clip, sk, tracks, lower, fk, fk[hand].origin - fk[lower].origin,
		target - fk[lower].origin, t)
	if grip.has("orientation"):
		fk = poses(clip, sk, tracks, t)
		var desired := Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK)
		if String(grip.orientation) == "arbalete":
			desired = Basis(Vector3.BACK, Vector3.LEFT, Vector3.DOWN)
		var local := fk[sk.get_bone_parent(hand)].basis.inverse() * desired
		clip.rotation_track_insert_key(int(tracks[String(sk.get_bone_name(hand)) + ":r"]),
			t, local.get_rotation_quaternion().normalized())
	for i in ids.size():
		var track := int(tracks[String(sk.get_bone_name(ids[i])) + ":r"])
		var solved := clip.rotation_track_interpolate(track, t)
		clip.rotation_track_insert_key(track, t, original[i].slerp(solved, weight).normalized())


static func _set_rotation(clip: Animation, sk: Skeleton3D, tracks: Dictionary, id: int,
		fk: Array[Transform3D], from: Vector3, to: Vector3, t: float) -> void:
	var correction := Quaternion(from.normalized(), to.normalized())
	var global_rot := Basis(correction) * fk[id].basis
	var parent := sk.get_bone_parent(id)
	var local := fk[parent].basis.inverse() * global_rot if parent >= 0 else global_rot
	clip.rotation_track_insert_key(int(tracks[String(sk.get_bone_name(id)) + ":r"]), t,
		local.get_rotation_quaternion().normalized())


static func _tracks(clip: Animation) -> Dictionary:
	var out := {}
	for i in clip.get_track_count():
		var kind := clip.track_get_type(i)
		var suffix := ":r" if kind == Animation.TYPE_ROTATION_3D else ":p"
		if kind in [Animation.TYPE_ROTATION_3D, Animation.TYPE_POSITION_3D]:
			out[String(clip.track_get_path(i).get_concatenated_subnames()) + suffix] = i
	return out


static func sample(clip: Animation, skeleton: Skeleton3D, t: float) -> Array[Transform3D]:
	return poses(clip, skeleton, _tracks(clip), t)
