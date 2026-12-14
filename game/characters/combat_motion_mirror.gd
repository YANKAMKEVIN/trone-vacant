class_name CombatMotionMirror
extends RefCounted
## Alternance réelle des mains pour les dagues et les poings ; aucun changement de cible.


static func apply(clip: Animation) -> void:
	var source := clip.duplicate(true) as Animation
	var tracks := {}
	for track in source.get_track_count():
		tracks[String(source.track_get_path(track))] = track
	for track in clip.get_track_count():
		var path := String(clip.track_get_path(track))
		var other := path
		if path.contains("Left"):
			other = path.replace("Left", "Right")
		elif path.contains("Right"):
			other = path.replace("Right", "Left")
		var from := int(tracks.get(other, track))
		var kind := clip.track_get_type(track)
		for key in clip.track_get_key_count(track):
			var t := clip.track_get_key_time(track, key)
			if kind == Animation.TYPE_ROTATION_3D:
				var q := source.rotation_track_interpolate(from, t)
				clip.track_set_key_value(track, key, Quaternion(q.x, -q.y, -q.z, q.w))
			elif kind == Animation.TYPE_POSITION_3D and path.ends_with("Hips"):
				var p := source.position_track_interpolate(track, t)
				clip.track_set_key_value(track, key, Vector3(-p.x, p.y, p.z))
