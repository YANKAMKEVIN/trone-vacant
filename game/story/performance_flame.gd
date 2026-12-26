extends RefCounted
## Un foyer qui prend pendant une prise : les flammes du combat, teintées, et leur lueur.
## `{"type": "flamme", "temps": 1.2, "point": [x, hauteur, z], "taille": 3, "couleur": "38e6dc"}`.
## La flamme monte en une seconde ; elle appartient à la prise et disparaît avec elle.

const RISE := 1.0

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var spec: Dictionary = phases[0]
	if at < float(spec.temps): return
	var entry: Dictionary = take.objects.get(key, {})
	var root: Node3D = entry.get("node")
	if not is_instance_valid(root):
		root = Node3D.new()
		root.name = "Flamme_" + key
		take.add_child(root)
		var p: Array = spec.point
		root.position = Vector3(p[0], take.place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2])
		var tint := Color(str(spec.get("couleur", "38e6dc")))
		for i in 3:
			var fire := FxParticles.make("flammes", tint.lightened(0.18 * i), 1.0, 1.0, true)
			fire.position = Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 0.12 * float(i > 0)
			fire.emitting = true
			root.add_child(fire)
			fire.amount = 64
			fire.scale_amount_min *= 2.2
			fire.scale_amount_max *= 2.2
		# Un cœur plein : la flamme se lit de loin, même sur un ciel clair.
		for i in 2:
			var core := MeshInstance3D.new()
			core.name = "Coeur%d" % i
			# Une goutte : large au foyer, effilée vers le haut.
			var shape := CylinderMesh.new()
			shape.bottom_radius = 0.36 - 0.15 * i
			shape.top_radius = 0.02
			shape.height = 1.7 - 0.6 * i
			shape.radial_segments = 12
			core.mesh = shape
			core.position.y = shape.height * 0.5
			var bowl := MeshInstance3D.new()
			var round := SphereMesh.new()
			round.radius = shape.bottom_radius
			round.height = shape.bottom_radius * 2.0
			bowl.mesh = round
			bowl.position.y = -shape.height * 0.5
			core.add_child(bowl)
			var paint := StandardMaterial3D.new()
			paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			paint.albedo_color = Color(tint.lightened(0.45 * i), 0.82)
			core.material_override = paint
			bowl.material_override = paint
			bowl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(core)
		var glow := OmniLight3D.new()
		glow.name = "Lueur"
		glow.light_color = tint
		glow.omni_range = float(spec.get("portee", 9.0))
		glow.shadow_enabled = false
		glow.position.y = 0.6
		root.add_child(glow)
		take.objects[key] = {"node": root, "phase": 0}
	var k := clampf((at - float(spec.temps)) / RISE, 0.0, 1.0)
	root.scale = Vector3.ONE * lerpf(0.2, float(spec.get("taille", 3.0)), smoothstep(0.0, 1.0, k))
	# La flamme danse : le cœur s'étire et se tasse sans jamais se figer.
	(root.get_node("Coeur0") as Node3D).scale = Vector3(1.0 + 0.08 * sin(at * 9.0), 1.0 + 0.16 * sin(at * 13.0), 1.0 + 0.08 * cos(at * 7.0))
	(root.get_node("Coeur1") as Node3D).scale = Vector3(1.0, 1.0 + 0.22 * sin(at * 17.0 + 1.0), 1.0)
	(root.get_node("Lueur") as OmniLight3D).light_energy = float(spec.get("energie", 2.6)) * k
