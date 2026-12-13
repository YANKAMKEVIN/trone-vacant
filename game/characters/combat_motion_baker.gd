class_name CombatMotionBaker
extends RefCounted
## Variantes réelles des pistes du squelette : préparation, contact et retour, dans les données.
## Le clip de base reste intact. Pas de changement d'échelle d'os ni de génération par image.


static func bake(base: Animation, spec: Dictionary, skeleton: Skeleton3D,
		rig: String = "mixamo") -> Animation:
	var out := base.duplicate(true) as Animation
	var duration := float(spec.duree)
	out.length = base.length * duration
	out.loop_mode = Animation.LOOP_NONE
	var source_impact := float(spec.impact)
	var wind: Dictionary = spec.elan
	var hit: Dictionary = spec.contact
	if rig != "mixamo":
		var native: Dictionary = BattleMotions.data().natifs.get(rig, {})
		source_impact = float(native.get("impact", source_impact))
		var specific: Dictionary = native.get("profils", {}).get(spec.profil, native)
		wind = specific.get("elan", {})
		hit = specific.get("contact", {})
	var prep := source_impact * 0.55
	for track in base.get_track_count():
		var kind := base.track_get_type(track)
		if kind != Animation.TYPE_ROTATION_3D and kind != Animation.TYPE_POSITION_3D:
			continue
		var bone := String(base.track_get_path(track).get_concatenated_subnames())
		var short := bone.trim_prefix("mixamorig_").trim_prefix("mixamorig:")
		var times: Array[float] = [0.0, prep, source_impact,
			minf(base.length, source_impact + (base.length - source_impact) * 0.45), base.length]
		for key in base.track_get_key_count(track):
			times.append(base.track_get_key_time(track, key))
		times.sort()
		while out.track_get_key_count(track) > 0:
			out.track_remove_key(track, 0)
		var previous := -1.0
		for t in times:
			if is_equal_approx(t, previous):
				continue
			previous = t
			var weight := _weight(t, prep, source_impact, base.length)
			if kind == Animation.TYPE_ROTATION_3D:
				var pose := base.rotation_track_interpolate(track, t)
				var a := _angles(wind.get(short, wind.get(bone, [0, 0, 0])))
				var b := _angles(hit.get(short, hit.get(bone, [0, 0, 0])))
				var delta := a * weight.x + b * weight.y
				pose = pose * Quaternion.from_euler(delta * float(spec.amplitude))
				out.rotation_track_insert_key(track, t * duration, pose.normalized())
			else:
				var pose := base.position_track_interpolate(track, t)
				if rig == "mixamo" and short == "Hips":
					var hips := skeleton.find_bone(bone)
					var scale := skeleton.get_bone_rest(hips).origin.length() if hips >= 0 else 1.0
					var delta: Array = spec.bassin
					pose += Vector3(float(delta[0]), float(delta[1]), float(delta[2])) \
						* scale * (weight.x + weight.y)
				out.position_track_insert_key(track, t * duration, pose)
	return out


static func _angles(raw: Array) -> Vector3:
	return Vector3(deg_to_rad(float(raw[0])), deg_to_rad(float(raw[1])), deg_to_rad(float(raw[2])))


## Deux accents continus : le recul puis le contact, suivis du retour à la pose source.
static func _weight(t: float, prep: float, impact: float, end: float) -> Vector2:
	if t <= prep:
		return Vector2(smoothstep(0.0, prep, t), 0.0)
	if t <= impact:
		var k := smoothstep(prep, impact, t)
		return Vector2(1.0 - k, k)
	return Vector2(0.0, 1.0 - smoothstep(impact, end, t))
