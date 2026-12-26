extends RefCounted
## Une gerbe d'eau à l'instant où un corps touche le lac : les particules du combat
## (« eclaboussure »), plusieurs fois, sans nouvelle ressource.
## `{"type": "gerbe", "temps": 3.5, "point": [x, hauteur, z], "force": 3}`.

const TINT := Color(0.82, 0.93, 0.96)

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var spec: Dictionary = phases[0]
	if at < float(spec.temps) or take.objects.has(key): return
	var root := Node3D.new()
	root.name = "Gerbe_" + key
	take.add_child(root)
	var p: Array = spec.point
	root.position = Vector3(p[0], take.place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2])
	take.objects[key] = {"node": root, "phase": 0}
	for i in int(spec.get("force", 3)):
		var burst := FxParticles.make("eclaboussure", TINT, 1.0, 1.0)
		burst.position = Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 0.25 * float(i > 0)
		burst.scale = Vector3.ONE * float(spec.get("taille", 2.4))
		root.add_child(burst)
		burst.emitting = true
