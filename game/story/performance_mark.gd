extends RefCounted
## Trace d'une morsure sur une manchette : trois accrocs sombres, sans sang. Elle se lit avant
## le Soin et s'efface quand la lueur monte. Aucun asset : trois rubans posés sur le membre.

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var spec: Dictionary = phases[0]
	var entry: Dictionary = take.objects.get(key, {})
	var root: Node3D = entry.get("node")
	if not is_instance_valid(root):
		entry = _build(take, spec)
		root = entry.node
		take.objects[key] = entry
	var body := StagingCast.find(take.place, take.place.story.cast, str(spec.cible.acteur))
	var skeleton := body.get("skeleton") as Skeleton3D
	var performed := skeleton.get_node_or_null("JeuCorps") as PerformancePose if skeleton != null else null
	var from_name := str(spec.cible.os)
	var to_name := str(spec.cible.get("vers", ""))
	if performed == null or not performed.last_points.has(from_name) or not performed.last_points.has(to_name):
		root.visible = false
		return
	var from: Vector3 = performed.last_points[from_name]
	var to: Vector3 = performed.last_points[to_name]
	var eye := take.get_viewport().get_camera_3d() if take.is_inside_tree() else null
	if eye == null or from.distance_to(to) < .01: return
	var along := (to - from).normalized()
	var middle := from.lerp(to, float(spec.cible.get("part", .5)))
	# Les accrocs restent sur la face du membre tournée vers l'objectif, à fleur de manchette.
	var toward := eye.global_position - middle
	toward = (toward - along * toward.dot(along)).normalized()
	root.global_transform = Transform3D(Basis(along, toward.cross(along).normalized(), toward), middle + toward * float(spec.get("relief", .045)))
	var shown := smoothstep(float(spec.get("apparait", 0.0)), float(spec.get("apparait", 0.0)) + .15, at)
	if spec.has("disparait"):
		shown *= 1.0 - smoothstep(float(spec.disparait), float(spec.disparait) + float(spec.get("fondu", 1.2)), at)
	if not take.playing and spec.has("disparait"): shown = 0.0
	root.visible = shown > .01
	(entry.material as StandardMaterial3D).albedo_color.a = shown


static func _build(take: ScenePerformance, spec: Dictionary) -> Dictionary:
	# La prise précédente laisse sa trace en place : celle-ci la reprend, une seule reste à l'image.
	for old: Node in take.place.find_children("TraceMorsure", "Node3D", true, false):
		old.name = "TraceAncienne"
		old.queue_free()
	var root := Node3D.new()
	root.name = "TraceMorsure"
	take.add_child(root)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(str(spec.get("couleur", "24120a")))
	var length := float(spec.get("longueur", .05))
	for i in 3:
		var points := PackedVector3Array()
		var x := (i - 1) * float(spec.get("ecart", .022))
		for step in 5:
			var k := float(step) / 4.0
			points.append(Vector3(x + sin(k * PI) * .004 * (i - 1), lerpf(-length, length, k) * (.5 if i != 1 else .62), 0))
		var mesh := MeshInstance3D.new()
		mesh.name = "Accroc"
		mesh.mesh = FxMeshes.ribbon(points, float(spec.get("epaisseur", .009)), Vector3(0, 0, 4), true, true)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.material_override = material
		root.add_child(mesh)
	return {"node": root, "material": material}
