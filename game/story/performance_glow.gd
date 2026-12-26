extends RefCounted
## Une lueur d'appoint pendant une prise : la lanterne, le feu ou le ciel qui éclaire un visage.
## `{"type": "lueur", "temps": 0, "point": [x, hauteur, z], "couleur": "ffe2b0", "energie": 1.4, "portee": 5}`.
## Sans ombre portée, donc peu coûteuse ; elle monte en une demi-seconde, appartient à la prise
## et disparaît avec elle.

const RISE := 0.5

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var spec: Dictionary = phases[0]
	if at < float(spec.temps): return
	var glow := take.objects.get(key, {}).get("node") as OmniLight3D
	if not is_instance_valid(glow):
		glow = OmniLight3D.new()
		glow.name = "Lueur_" + key
		glow.light_color = Color(str(spec.get("couleur", "ffe2b0")))
		glow.omni_range = float(spec.get("portee", 5.0))
		glow.shadow_enabled = false
		take.add_child(glow)
		var p: Array = spec.point
		glow.position = Vector3(p[0], take.place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2])
		take.objects[key] = {"node": glow, "phase": 0}
	glow.light_energy = float(spec.get("energie", 1.4)) * clampf((at - float(spec.temps)) / RISE, 0.0, 1.0)
