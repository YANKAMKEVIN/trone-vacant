extends RefCounted
## Un objet existant du décor, posé au sol ou tenu dans une main pendant une prise.
## Sa dernière phase reste le tableau retrouvé après un passage rapide ou une reprise.

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	# Un objet qui n'apparaît qu'en cours de prise (une gravure achevée) attend son premier temps.
	if at < float(phases[0].get("temps", 0)) and not take.objects.has(key): return
	var entry: Dictionary = take.objects.get(key, {})
	var held: Variant = entry.get("node")
	var item: Node3D = held if is_instance_valid(held) else null
	if item == null:
		# Un seul exemplaire : la prise suivante reprend l'objet de la précédente, sans le reconstruire.
		for other: Node in take.place.get_children():
			if other is ScenePerformance and other != take and other.objects.has(key):
				var old: Variant = other.objects[key].get("node")
				other.objects.erase(key)
				if not is_instance_valid(old) or not (old as Node).has_meta("echelle"): continue
				if item == null: item = old
				else: (old as Node).queue_free()
		if item == null: item = _build(phases[0])
		if item == null: return
		entry = {"node": item, "phase": -1}
		take.objects[key] = entry
		var item_id := item.get_instance_id()
		var owner_id := take.get_instance_id()
		item.set_meta("prise_proprietaire", owner_id)
		take.tree_exiting.connect(func() -> void: _free_owned(item_id, owner_id), CONNECT_ONE_SHOT)
	var index := 0
	for i in phases.size():
		if float(phases[i].temps) <= at: index = i
	if int(entry.phase) == index:
		preload("res://game/story/performance_prop_fall.gd").update(entry, at)
		return
	entry.erase("chute")
	entry.phase = index
	var phase: Dictionary = phases[index]
	if not bool(phase.get("prise_deux_mains", false)):
		if item.has_meta("attache_deux_mains"):
			(load("res://game/story/performance_two_hand_prop.gd") as GDScript).release(item)
	if not bool(phase.get("prise_une_main",false)):
		preload("res://game/story/performance_one_hand_prop.gd").release(item)
	var had_world := item.is_inside_tree()
	var before := item.global_transform if had_world else Transform3D.IDENTITY
	for marker:Marker3D in item.find_children("*","Marker3D",true,false):
		if bool(phase.get("fige_contact",false)) and marker.name==str(phase.get("repere_tissu","Prise")):
			marker.set_meta("contact_fixe_monde",marker.global_position)
		elif marker.has_meta("contact_fixe_monde"):marker.remove_meta("contact_fixe_monde")
	var turn: Array = phase.get("rotation_deg", [0, 0, 0])
	item.rotation = Vector3(deg_to_rad(turn[0]), deg_to_rad(turn[1]), deg_to_rad(turn[2]))
	if phase.has("acteur"):
		var body := StagingCast.find(take.place, take.place.story.cast, str(phase.acteur))
		var skeleton := body.get("skeleton") as Skeleton3D
		var bone := DialoguePose.bone_of(skeleton, str(phase.get("os", "RightHand"))) if skeleton != null else -1
		if bone < 0: return
		var holder := skeleton.get_node_or_null("Porte_" + key) as BoneAttachment3D
		# Une reprise peut quitter puis retrouver cette main dans la même image.
		if holder != null and holder.is_queued_for_deletion():
			holder.name += "_Liberation"
			holder = null
		# Même main, nouveau geste : l'objet reste sur son attache (la quitter la libérerait).
		if item.get_parent() != null and item.get_parent() != holder: item.get_parent().remove_child(item)
		if holder == null:
			holder = BoneAttachment3D.new()
			holder.name = "Porte_" + key
			skeleton.add_child(holder)
			var holder_id := holder.get_instance_id()
			item.tree_exiting.connect(func() -> void: _free(holder_id), CONNECT_ONE_SHOT)
		holder.bone_idx = bone
		if item.get_parent() != holder: holder.add_child(item)
		# Une arme sans rotation imposée garde la prise du combat : elle suit la main, quel que soit le geste.
		if phases[0].has("arme") and not phase.has("rotation_deg"):
			var grip: Dictionary = ArmamentMesh.data().armes[str(phases[0].arme)]
			item.rotation_degrees = Vector3(grip.rotation_deg[0], grip.rotation_deg[1], grip.rotation_deg[2])
			item.position = Vector3(grip.position[0], grip.position[1], grip.position[2])
			item.scale = Vector3.ONE * float(item.get_meta("echelle")) / skeleton.global_basis.get_scale().abs()
			return
		# `repos` : posé sur l'os au repos (une couronne suit la tête, quel que soit le regard du moment).
		if bool(phase.get("repos", false)):
			var rest := skeleton.global_transform * skeleton.get_bone_global_rest(bone)
			var around := (body.frame as Node3D).global_basis.orthonormalized()
			var shift: Array = phase.get("decalage", [0, 0, 0])
			item.transform = rest.affine_inverse() * Transform3D(around * Basis.from_euler(item.rotation) * Basis.from_scale(Vector3.ONE * float(item.get_meta("echelle"))), rest.origin + around * Vector3(shift[0], shift[1], shift[2]))
			return
		# Décalage en mètres dans le repère du corps, quel que soit l'échelle du squelette.
		var offset: Array = phase.get("decalage", [0, 0, 0])
		# Petit objet posé sur une paume calibrée : son repère suit réellement l'os.
		if bool(phase.get("repere_os", false)):
			var bone_scale := skeleton.global_basis.get_scale().abs()
			item.position = Vector3(offset[0], offset[1], offset[2]) / bone_scale
			item.scale = Vector3.ONE * float(item.get_meta("echelle")) / bone_scale
			return
		item.global_position = holder.global_position + (body.frame as Node3D).global_basis.orthonormalized() * Vector3(offset[0], offset[1], offset[2])
		item.global_basis = (body.frame as Node3D).global_basis.orthonormalized() * Basis.from_euler(item.rotation) * Basis.from_scale(Vector3.ONE * float(item.get_meta("echelle")))
		if bool(phase.get("prise_deux_mains", false)):
			(load("res://game/story/performance_two_hand_prop.gd") as GDScript).bind(item, skeleton, body.frame, float(phase.get("rayon_hampe", .018)),bool(phase.get("poignets_stables",false)),phase.get("poignets_reference",{}))
		if bool(phase.get("prise_une_main",false)):
			preload("res://game/story/performance_one_hand_prop.gd").bind(item,skeleton,body.frame,str(phase.get("os","RightHand")).trim_suffix("Hand"),float(phase.get("rayon_hampe",.018)),phase.get("prise_main_m",[]))
		if bool(phase.get("prise_tissu",false)):
			preload("res://game/story/performance_fabric_attachment.gd").bind(item,skeleton,str(phase.get("os","RightHand")),take.place,str(phase.get("repere_tissu","Prise")))
			# Le modificateur du nouveau squelette peut attendre l’image suivante.
			# Jusque-là, conserver le vrai tissu, pas la pose brute de son os.
			if had_world:
				item.global_transform = before
				for mesh:MeshInstance3D in item.find_children("*","MeshInstance3D",true,false): mesh.force_update_transform()
		return
	item.top_level = false
	item.remove_meta("tissu_lateral_monde")
	item.remove_meta("tissu_main")
	if item.has_meta("tissu_surfaces_base"):preload("res://game/story/performance_fabric_surface.gd").reset(item)
	if item.get_parent() != null: item.get_parent().remove_child(item)
	take.add_child(item)
	# La sortie d’une attache top_level peut modifier la rotation locale ; respecter la phase posée.
	if float(phase.get("chute_duree",0.))>0.:item.rotation=Vector3(deg_to_rad(turn[0]),deg_to_rad(turn[1]),deg_to_rad(turn[2]))
	var p: Array = phase.point
	item.position = Vector3(p[0], take.place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2])
	item.scale = Vector3.ONE * float(item.get_meta("echelle"))
	preload("res://game/story/performance_prop_fall.gd").start(entry, phase, before, had_world and not take.instant, at)


## Par identifiant : l'objet a pu être libéré avant la prise qui l'a posé.
static func _free(id: int) -> void:
	var node := instance_from_id(id) as Node
	if is_instance_valid(node): node.queue_free()


## Une prise terminée ne détruit pas l'accessoire déjà transmis à la suivante.
static func _free_owned(id: int, owner_id: int) -> void:
	var node := instance_from_id(id) as Node
	if is_instance_valid(node) and int(node.get_meta("prise_proprietaire", 0)) == owner_id:
		node.queue_free()


static func _build(spec: Dictionary) -> Node3D:
	# Une arme du registre d'Ekondo (`armes_combat.json`), à sa taille réelle, hampe selon Y.
	if spec.has("arme"):
		var blade := ArmamentMesh.mesh_for(str(spec.arme))
		if blade == null: return null
		var weapon := MeshInstance3D.new()
		weapon.mesh = blade
		weapon.layers = 3
		var held := Node3D.new()
		held.name = "Arme"
		held.add_child(weapon)
		held.set_meta("echelle", float(spec.get("echelle", 1.0)))
		return held
	var path := str(spec.get("modele", ""))
	if bool(spec.get("detail_graphique", false)): path = CharacterModel.resolve(path)
	if not ResourceLoader.exists(path): return null
	var model := (load(path) as PackedScene).instantiate() as Node3D
	var box := PropPlacer.bounds(model)
	var factor := float(spec.get("hauteur", box.size.y)) / maxf(box.size.y, .001)
	if not bool(spec.get("conserver_origine", false)):
		model.position = -Vector3(box.get_center().x, box.position.y, box.get_center().z)
	var root := Node3D.new()
	root.name = "Accessoire"
	root.add_child(model)
	root.set_meta("echelle", factor)
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return root
