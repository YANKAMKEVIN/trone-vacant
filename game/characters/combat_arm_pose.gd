class_name CombatArmPose
extends RefCounted
## Prises à deux bras : cinématique inverse analytique, cuite dans les clips (aucun coût/image).


static func bake(clip: Animation, skeleton: Skeleton3D, spec: Dictionary) -> void:
	var grips: Dictionary = spec.get("prises", {})
	var shaft: Dictionary = spec.get("prise_lance", {})
	if not shaft.is_empty():
		grips = {"Right": shaft, "Left": shaft}
	if grips.is_empty():
		return
	var tracks := _tracks(clip)
	var source := clip.duplicate(true) as Animation
	var scale := CombatClips.hips_height(skeleton) / 0.95
	var impact := float(spec.impact) * float(spec.duree)
	var prep := impact * float(spec.rythme.charge_fin)
	var hz := float(BattleMotions.data().get("clips_hz", 30))
	# Reconstruire les pistes : deux clés presque confondues de la source et de l'IK
	# rendent l'interpolation cubique instable entre les images, même si les clés sont justes.
	for side: String in grips:
		for part in ["Arm", "ForeArm", "Hand"]:
			var key: String = "mixamorig_" + side + String(part) + ":r"
			if tracks.has(key):
				var track := int(tracks[key])
				clip.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
				while clip.track_get_key_count(track) > 0:
					clip.track_remove_key(track, 0)
	var times: Array[float] = [prep, impact, minf(clip.length, impact + float(spec.rythme.suivi))]
	for frame in int(ceil(clip.length * hz)) + 1:
		times.append(minf(clip.length, float(frame) / hz))
	times.sort()
	var previous := -1.0
	for t in times:
		if is_equal_approx(t, previous):
			continue
		previous = t
		var weight := smoothstep(0, prep, t) if t <= impact else \
			1.0 - smoothstep(impact + float(spec.rythme.suivi), clip.length, t)
		if bool(shaft.get("maintenir", false)):
			weight = 1.0
		for side: String in grips:
			for part in ["Arm", "ForeArm", "Hand"]:
				var key: String = "mixamorig_" + side + String(part) + ":r"
				if tracks.has(key):
					var track := int(tracks[key])
					clip.rotation_track_insert_key(track, t,
						source.rotation_track_interpolate(track, t))
		for side: String in grips:
			var grip: Dictionary = grips[side]
			var target := _target(grip, t, prep, impact, float(spec.rythme.suivi)) * scale
			if not shaft.is_empty():
				grip = shaft.duplicate()
				var axis := _target(shaft.direction, t, prep, impact,
					float(spec.rythme.suivi)).normalized()
				grip["axe"] = axis
				if side == "Left":
					var fk := poses(clip, skeleton, tracks, t)
					target = fk[skeleton.find_bone("mixamorig_RightHand")].origin \
						+ axis * float(shaft.ecart) * scale
			_solve(clip, skeleton, tracks, side, target, grip, t, weight)


static func _target(grip: Dictionary, t: float, prep: float, impact: float,
		follow: float) -> Vector3:
	var contact := _vector(grip.cible)
	if t <= impact:
		return _vector(grip.get("preparation", grip.cible)).lerp(contact,
			smoothstep(prep, impact, t))
	return contact.lerp(_vector(grip.get("relache", grip.cible)),
		smoothstep(impact, impact + follow, t))


static func _vector(raw: Array) -> Vector3:
	return Vector3(float(raw[0]), float(raw[1]), float(raw[2]))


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
	if grip.has("orientation") or grip.has("axe"):
		fk = poses(clip, sk, tracks, t)
		var desired := Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK)
		if String(grip.get("orientation", "")) == "arbalete":
			desired = Basis(Vector3.BACK, Vector3.LEFT, Vector3.DOWN)
		if grip.has("axe"):
			var axis: Vector3 = grip.axe
			var palm := Vector3.UP.cross(axis).normalized()
			desired = Basis(axis, -palm, axis.cross(-palm)).orthonormalized()
		desired = Basis(Vector3.RIGHT, deg_to_rad(float(grip.get("inclinaison_deg", 0)))) \
			* desired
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
