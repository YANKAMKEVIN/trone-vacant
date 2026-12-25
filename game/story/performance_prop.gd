extends RefCounted
## Un objet existant du décor, posé au sol ou tenu dans une main pendant une prise.
## Sa dernière phase reste le tableau retrouvé après un passage rapide ou une reprise.

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var entry: Dictionary = take.objects.get(key, {})
	var item: Node3D = entry.get("node")
	if not is_instance_valid(item):
		item = _build(phases[0])
		if item == null: return
		# Un seul exemplaire : la prise suivante reprend l'objet de la précédente.
		for other: Node in take.place.get_children():
			if other is ScenePerformance and other != take and other.objects.has(key):
				var old: Node3D = other.objects[key].get("node")
				if is_instance_valid(old) and old.has_meta("echelle"): old.queue_free()
				other.objects.erase(key)
		entry = {"node": item, "phase": -1}
		take.objects[key] = entry
		var item_id := item.get_instance_id()
		take.tree_exiting.connect(func() -> void: _free(item_id), CONNECT_ONE_SHOT)
	var index := 0
	for i in phases.size():
		if float(phases[i].temps) <= at: index = i
	if int(entry.phase) == index: return
	entry.phase = index
	var phase: Dictionary = phases[index]
	if item.get_parent() != null: item.get_parent().remove_child(item)
	var turn: Array = phase.get("rotation_deg", [0, 0, 0])
	item.rotation = Vector3(deg_to_rad(turn[0]), deg_to_rad(turn[1]), deg_to_rad(turn[2]))
	if phase.has("acteur"):
		var body := StagingCast.find(take.place, take.place.story.cast, str(phase.acteur))
		var skeleton := body.get("skeleton") as Skeleton3D
		var bone := DialoguePose.bone_of(skeleton, str(phase.get("os", "RightHand"))) if skeleton != null else -1
		if bone < 0: return
		var holder := skeleton.get_node_or_null("Porte_" + key) as BoneAttachment3D
		if holder == null:
			holder = BoneAttachment3D.new()
			holder.name = "Porte_" + key
			skeleton.add_child(holder)
			var holder_id := holder.get_instance_id()
			item.tree_exiting.connect(func() -> void: _free(holder_id), CONNECT_ONE_SHOT)
		holder.bone_idx = bone
		holder.add_child(item)
		# Décalage en mètres dans le repère du corps, quel que soit l'échelle du squelette.
		var offset: Array = phase.get("decalage", [0, 0, 0])
		item.global_position = holder.global_position + (body.frame as Node3D).global_basis.orthonormalized() * Vector3(offset[0], offset[1], offset[2])
		item.global_basis = (body.frame as Node3D).global_basis.orthonormalized() * Basis.from_euler(item.rotation) * Basis.from_scale(Vector3.ONE * float(item.get_meta("echelle")))
		return
	take.add_child(item)
	var p: Array = phase.point
	item.position = Vector3(p[0], take.place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2])
	item.scale = Vector3.ONE * float(item.get_meta("echelle"))


## Par identifiant : l'objet a pu être libéré avant la prise qui l'a posé.
static func _free(id: int) -> void:
	var node := instance_from_id(id) as Node
	if is_instance_valid(node): node.queue_free()


static func _build(spec: Dictionary) -> Node3D:
	var path := str(spec.get("modele", ""))
	if not ResourceLoader.exists(path): return null
	var model := (load(path) as PackedScene).instantiate() as Node3D
	var box := PropPlacer.bounds(model)
	var factor := float(spec.get("hauteur", box.size.y)) / maxf(box.size.y, .001)
	model.position = -Vector3(box.get_center().x, box.position.y, box.get_center().z)
	var root := Node3D.new()
	root.name = "Accessoire"
	root.add_child(model)
	root.set_meta("echelle", factor)
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return root
