extends RefCounted
## Premier Soin de Sika : une lueur localisée et quelques filaments turquoise et or autour
## de la plaie. Rien n'apparaît avant le déblocage du récit ; aucun flash, aucun nouvel asset.

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var spec: Dictionary = phases[0]
	# Après les retrouvailles, Kamé mène et Alma soigne à ses côtés (`soigneuse` : son corps est là).
	var healer := take.place.player.hero == "sika" or take.actors.has(str(spec.get("soigneuse", "")))
	if not healer or not bool(take.place.state.flags.get("deblocage.voie.soin", false)): return
	var entry: Dictionary = take.objects.get(key, {})
	var root: Node3D = entry.get("node")
	if not is_instance_valid(root):
		entry = _build(take, spec)
		root = entry.node
		take.objects[key] = entry
	var target := _wound(take, spec)
	if target != Vector3.INF: root.global_position = target
	var eye := take.get_viewport().get_camera_3d() if take.is_inside_tree() else null
	if eye != null and eye.global_position.distance_to(root.global_position) > .05:
		root.look_at(eye.global_position)
	(root.get_node("Signes") as Node3D).rotation.z = at * float(spec.get("rotation", .22))
	var rise := float(spec.get("debut", 0.4))
	var fall := float(spec.get("fin", 5.0))
	var strength := smoothstep(rise, rise + 1.4, at) * (1.0 - smoothstep(fall, fall + 1.3, at))
	if (not take.playing or at >= float(take.spec.duree)) and not bool(entry.get("eteint", false)):
		# Passage rapide ou mouvements réduits : une lueur fixe et douce, qui s'éteint seule.
		entry.eteint = true
		strength = 0.0 if take.instant else float(spec.get("reste", .45))
		if strength > 0.0:
			var fade := root.create_tween()
			fade.tween_method(func(value: float) -> void: _show(entry, spec, value, 9.0), strength, 0.0, 2.6).set_delay(1.2)
	elif not take.playing:
		return
	_show(entry, spec, strength, at)
	preload("res://game/story/performance_heal_thread.gd").update(take,entry,spec,strength,at)


## Une nouvelle pose de la soigneuse termine aussi la lueur de son geste précédent.
static func release(take: ScenePerformance) -> void:
	for key: String in take.objects.keys():
		var phases: Array = take.spec.get("objets", {}).get(key, [])
		if phases.is_empty() or str(phases[0].get("type", "")) != "soin": continue
		var node: Node3D = take.objects[key].get("node")
		if is_instance_valid(node):
			node.visible = false
			node.queue_free()
		take.objects.erase(key)


static func _show(entry: Dictionary, spec: Dictionary, strength: float, at: float) -> void:
	var materials: Array = entry.materials
	for i in materials.size():
		var reveal := smoothstep(float(spec.get("debut", .4)) + i * .22, float(spec.get("debut", .4)) + i * .22 + 1.1, at)
		(materials[i] as ShaderMaterial).set_shader_parameter("revelation", reveal * strength * (.82 + .18 * sin(at * 2.4 + i)))
	(entry.light as OmniLight3D).light_energy = float(spec.get("lumiere", .9)) * strength


static func _wound(take: ScenePerformance, spec: Dictionary) -> Vector3:
	var body := StagingCast.find(take.place, take.place.story.cast, str(spec.cible.acteur))
	var skeleton := body.get("skeleton") as Skeleton3D
	if skeleton == null: return Vector3.INF
	var bone := DialoguePose.bone_of(skeleton, str(spec.cible.os))
	if bone < 0: return Vector3.INF
	var offset: Array = spec.cible.get("decalage", [0, 0, 0])
	# La pose jouée n'existe que pendant le calcul du squelette : lire le point qu'elle a exporté,
	# sinon la lueur reste là où l'os se trouvait debout.
	var performed := skeleton.get_node_or_null("JeuCorps") as PerformancePose
	var origin: Vector3 = performed.last_points.get(str(spec.cible.os), Vector3.INF) if performed != null else Vector3.INF
	if origin == Vector3.INF: origin = PerformanceReach.point(skeleton, bone)
	var along: Vector3 = Vector3.ZERO
	if spec.cible.has("vers") and performed != null and performed.last_points.has(str(spec.cible.vers)):
		along = (performed.last_points[str(spec.cible.vers)] - origin) * float(spec.cible.get("part", .5))
	return origin + along + Vector3(offset[0], offset[1], offset[2])


static func _build(take: ScenePerformance, spec: Dictionary) -> Dictionary:
	var root := preload("res://game/story/performance_heal_anchor.gd").new()
	root.name = "LueurSoin"
	take.add_child(root)
	var body := StagingCast.find(take.place,take.place.story.cast,str(spec.cible.acteur))
	var skeleton := body.get("skeleton") as Skeleton3D
	if skeleton != null: root.bind(skeleton,func() -> Vector3: return _wound(take,spec))
	var signs := Node3D.new()
	signs.name = "Signes"
	root.add_child(signs)
	var materials: Array = []
	var colors: Array = spec.get("couleurs", ["38e6dc", "e9bd67"])
	var count := int(spec.get("filaments", 6))
	for i in count + 1:
		var points := PackedVector3Array()
		# Le premier signe est une petite spirale ; les suivants s'en écartent comme des fils.
		var inner := .012 if i == 0 else float(spec.get("rayon_min", .05))
		var outer := .04 if i == 0 else float(spec.get("rayon_max", .17)) * (.8 + .2 * fmod(i * .37, 1.0))
		var start := TAU * float(i) / maxf(count, 1)
		var sweep := TAU * 1.2 if i == 0 else TAU * .28
		for step in 13:
			var k := float(step) / 12.0
			var angle := start + sweep * k
			points.append(Vector3(cos(angle), sin(angle), 0) * lerpf(inner, outer, k))
		var mesh := MeshInstance3D.new()
		mesh.name = "Filament"
		mesh.mesh = FxMeshes.ribbon(points, float(spec.get("epaisseur", .006)), Vector3(0, 0, 4), true, i > 0)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material := ShaderMaterial.new()
		material.shader = load("res://game/story/performance_glyph.gdshader")
		material.set_shader_parameter("teinte", Color(str(colors[i % colors.size()])))
		material.set_shader_parameter("energie", float(spec.get("energie", 1.5)))
		material.set_shader_parameter("revelation", 0.0)
		mesh.material_override = material
		signs.add_child(mesh)
		materials.append(material)
	var light := OmniLight3D.new()
	light.name = "Lueur"
	light.light_color = Color(str(spec.get("couleur_lumiere", "9fe8d0")))
	light.light_energy = 0.0
	light.light_specular = 0.0
	light.omni_range = float(spec.get("portee", 1.1))
	light.shadow_enabled = false
	var offset: Array = spec.get("decalage_lumiere",[0,0,.12])
	light.position = Vector3(offset[0],offset[1],offset[2])
	root.add_child(light)
	return {"node": root, "materials": materials, "light": light}
