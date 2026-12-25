extends RefCounted
## Papier plié attaché à la main réelle. Son dépliage suit le temps de la prise,
## y compris après un passage rapide ou la restauration d'un tableau sauvegardé.

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var item: Node3D = take.objects.get(key, {}).get("node")
	if not is_instance_valid(item):
		var first: Dictionary = phases[0]
		var body := StagingCast.find(take.place, take.place.story.cast, str(first.acteur))
		var skeleton := body.get("skeleton") as Skeleton3D
		if skeleton == null: return
		item = in_hand(skeleton, body.frame, str(first.os), first.taille, take, first.get("courbure_doigts", []))
		if item == null: return
		var holder := item.get_parent()
		take.tree_exiting.connect(func() -> void:
			if is_instance_valid(holder): holder.free(), CONNECT_ONE_SHOT)
		take.objects[key] = {"node": item}
	var from: Dictionary = phases[0]
	var to: Dictionary = phases.back()
	for i in range(1, phases.size()):
		if at <= float(phases[i].temps):
			from = phases[i - 1]
			to = phases[i]
			break
	var blend := smoothstep(float(from.temps), maxf(float(to.temps), float(from.temps) + .001), at)
	var opening := lerpf(float(from.ouverture), float(to.ouverture), blend)
	(item.get_node("Pli") as Node3D).rotation.x = PI * (1.0 - clampf(opening, 0.0, 1.0))


static func in_hand(skeleton: Skeleton3D, frame: Node3D, hand: String, size_: Array, take: ScenePerformance, fingers: Array) -> Node3D:
	var bone := DialoguePose.bone_of(skeleton, hand)
	var finger := DialoguePose.bone_of(skeleton, hand + "Index1")
	var thumb := DialoguePose.bone_of(skeleton, hand + "Thumb1")
	if bone < 0 or finger < 0 or thumb < 0: return null
	var wrist := skeleton.global_transform * skeleton.get_bone_global_rest(bone)
	var forward := ((skeleton.global_transform * skeleton.get_bone_global_rest(finger)).origin - wrist.origin).normalized()
	var lateral := (skeleton.global_transform * skeleton.get_bone_global_rest(thumb)).origin - wrist.origin
	lateral = (lateral - forward * lateral.dot(forward)).normalized() * (-1.0 if hand.begins_with("Left") else 1.0)
	var normal := forward.cross(lateral).normalized()
	var holder := BoneAttachment3D.new()
	holder.name = "LettreNdoumbe"
	holder.bone_idx = bone
	skeleton.add_child(holder)
	var paper := geometry(float(size_[0]), float(size_[1]))
	holder.add_child(paper)
	# Le coin inférieur reste pris entre les doigts, en mètres quel que soit le rig Mixamo.
	var center := wrist.origin + forward * .065 + normal * .009 + lateral * float(size_[0]) * .32
	paper.transform = wrist.affine_inverse() * Transform3D(Basis(lateral, forward, -normal), center)
	var grip := preload("res://game/story/letter_grip.gd").new() as SkeletonModifier3D
	grip.frame = frame
	grip.paper = paper
	grip.hand = hand
	grip.width = float(size_[0])
	grip.take = weakref(take)
	grip.fingers = fingers
	skeleton.add_child(grip)
	paper.tree_exiting.connect(func() -> void:
		if is_instance_valid(grip): grip.queue_free(), CONNECT_ONE_SHOT)
	return paper


static func geometry(width: float, height: float) -> Node3D:
	var root := Node3D.new()
	root.name = "Lettre"
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color("d9c7a2")
	paper.roughness = .96
	paper.vertex_color_use_as_albedo = true
	paper.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color("574d3c")
	ink.roughness = 1.0
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	var fold := Node3D.new()
	fold.name = "Pli"
	root.add_child(fold)
	for upper: bool in [false, true]:
		var parent: Node3D = fold if upper else root
		var sign_: float = 1.0 if upper else -1.0
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(paper)
		# De légères ondulations donnent une tranche et évitent la carte plane parfaite.
		for i in 12:
			var x0 := -width * .5 + width * float(i) / 12.0
			var x1 := -width * .5 + width * float(i + 1) / 12.0
			var a := Vector3(x0, 0, .0007 * cos(float(i)))
			var b := Vector3(x1, 0, .0007 * cos(float(i + 1)))
			var c := Vector3(x1, sign_ * height * .5, .0015 * sin(float(i + 1)))
			var d := Vector3(x0, sign_ * height * .5, .0015 * sin(float(i)))
			for v: Vector3 in [a, b, c, a, c, d]:
				var edge := pow(absf(v.x) / (width * .5), 6.0)
				var crease := .09 if absf(v.y) < .001 else 0.0
				surface.set_color(Color(1.0, 1.0, 1.0).darkened(.14 * edge + crease))
				surface.add_vertex(v)
		surface.generate_normals()
		var mesh := MeshInstance3D.new()
		mesh.mesh = surface.commit()
		mesh.set_layer_mask_value(CharacterModel.CHARACTER_LAYER, true)
		parent.add_child(mesh)
		# Traces d'encre discrètes : aucun nouveau contenu narratif inventé ni faux texte lisible.
		for line in 5:
			var mark := MeshInstance3D.new()
			var stroke := BoxMesh.new()
			stroke.size = Vector3(width * (.6 - .05 * float(line % 3)), .0007, .0005)
			stroke.material = ink
			mark.mesh = stroke
			mark.position = Vector3(-width * .03, sign_ * height * (.08 + .065 * line), .002)
			mark.set_layer_mask_value(CharacterModel.CHARACTER_LAYER, true)
			parent.add_child(mark)
	return root
