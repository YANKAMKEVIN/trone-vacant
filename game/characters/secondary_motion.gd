class_name SecondaryMotion
extends RefCounted
## Mouvement secondaire (voie A, lot A5) : le pagne de Kamé, la robe d'Alma… suivent la course et
## les coups au lieu de rester collés aux jambes. Réglages : `data/personnages/secondaire.json`.
##
## Le modèle Meshy n'a pas d'os de tissu : on en ajoute au squelette (une chaîne par secteur
## autour des hanches), on leur confie une part des sommets de la jupe (le haut reste cousu au
## corps, le bas suit surtout le tissu mais garde une part des jambes pour ne pas laisser passer
## les genoux), puis un [SpringBoneSimulator3D] les fait traîner, avec des capsules autour des
## jambes pour ne pas traverser le corps.
##
## Perf : la nouvelle répartition des poids est calculée une fois par modèle (maillage partagé,
## mêmes niveaux de détail) ; à chaque image, seulement quelques os de ressort. Coupé au niveau
## de graphismes qui n'a pas `tissus`.

const PATH: String = "res://data/personnages/secondaire.json"
const SIM_NAME: String = "Tissus"
## Os du corps dont les sommets peuvent devenir tissu (jamais les mains ni les pieds).
const BODY_BONES: Array[String] = ["Hips", "Spine", "UpLeg", "Leg"]
const HIPS: String = "mixamorig_Hips"

static var _data: Dictionary = {}
## Par modèle : {mesh, bones: [{name, parent, pos}], bind_count}.
static var _prepared: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func spec_of(id: String) -> Dictionary:
	var found: Variant = (data().get("personnages", {}) as Dictionary).get(id, {})
	return found if found is Dictionary else {}


## Vrai si le niveau de graphismes en cours garde les tissus (clé `tissus`, vrai sans autoload).
static func tier_allows() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var graphics: Node = tree.root.get_node_or_null("Graphics") if tree != null else null
	if graphics == null or String(graphics.get("tier")).is_empty():
		return true
	return bool((graphics.call("settings") as Dictionary).get("tissus", true))


## Habille de tissus mobiles le modèle [param model] de [param id] ; rend le simulateur, ou null
## (personnage sans tissu, modèle sans peau, niveau de graphismes sans tissus).
static func attach(skeleton: Skeleton3D, model: Node, id: String, enabled: bool = true) -> SpringBoneSimulator3D:
	var spec := spec_of(id)
	if skeleton == null or spec.is_empty() or not enabled or skeleton.find_bone(HIPS) < 0:
		return null
	var mesh_node := _skinned_mesh(model)
	if mesh_node == null:
		return null
	var key := String(mesh_node.mesh.resource_path) + ":" + id
	if not _prepared.has(key):
		_prepared[key] = _prepare(spec, mesh_node, skeleton)
	var ready: Dictionary = _prepared[key]
	if (ready["bones"] as Array).is_empty():
		return null
	var skin := mesh_node.skin.duplicate() as Skin
	for bone: Dictionary in ready["bones"]:
		var index := skeleton.add_bone(String(bone.name))
		var parent := skeleton.find_bone(String(bone.parent))
		skeleton.set_bone_parent(index, parent)
		var global := Transform3D(Basis(), bone.pos as Vector3)
		skeleton.set_bone_rest(index, skeleton.get_bone_global_rest(parent).affine_inverse() * global)
		skeleton.reset_bone_pose(index)
		skin.add_named_bind(String(bone.name), global.affine_inverse())
	mesh_node.skin = skin
	mesh_node.mesh = ready["mesh"]
	mesh_node.extra_cull_margin = maxf(mesh_node.extra_cull_margin, 0.3)
	return _simulator(skeleton, ready["chains"])


## Les sommets de la jupe reçoivent leurs os de tissu (une fois par modèle).
static func _prepare(spec: Dictionary, mesh_node: MeshInstance3D, skeleton: Skeleton3D) -> Dictionary:
	var source := mesh_node.mesh as ArrayMesh
	var arrays := source.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / maxi(verts.size(), 1)
	var skin := mesh_node.skin
	var body_binds := {}
	for i in skin.get_bind_count():
		var bind_name := String(skin.get_bind_name(i))
		if bind_name.is_empty() and skin.get_bind_bone(i) >= 0:
			bind_name = skeleton.get_bone_name(skin.get_bind_bone(i))
		for part in BODY_BONES:
			if bind_name.ends_with(part) or bind_name.ends_with(part + "1"):
				body_binds[i] = true
	var height := source.get_aabb().end.y
	var hips := skeleton.get_bone_global_rest(skeleton.find_bone(HIPS)).origin
	var skirt: Dictionary = spec.get("jupe", {})
	var layout := SkirtLayout.new(skirt, height, hips)
	layout.legs = leg_segments(skeleton)
	var chains := layout.chains(verts, bones, weights, per, body_binds, skin.get_bind_count())
	var out := {"mesh": source, "bones": layout.new_bones, "chains": chains}
	if layout.new_bones.is_empty():
		return out
	var mesh := source.duplicate() as ArrayMesh
	RenderingServer.mesh_surface_update_skin_region(mesh.get_rid(), 0, 0, layout.skin_bytes(per))
	out["mesh"] = mesh
	return out


## Cuisses et tibias au repos, dans l'espace du squelette : [[hanche, genou], [genou, cheville]…].
static func leg_segments(skeleton: Skeleton3D) -> Array:
	var out: Array = []
	for side in ["Left", "Right"]:
		var chain: Array[int] = []
		for part in ["UpLeg", "Leg", "Foot"]:
			chain.append(skeleton.find_bone("mixamorig_%s%s" % [side, part]))
		for k in 2:
			if chain[k] >= 0 and chain[k + 1] >= 0:
				out.append([skeleton.get_bone_global_rest(chain[k]).origin,
					skeleton.get_bone_global_rest(chain[k + 1]).origin])
	return out


static func _simulator(skeleton: Skeleton3D, chains: Array) -> SpringBoneSimulator3D:
	var spring: Dictionary = data().get("ressort", {})
	var sim := SpringBoneSimulator3D.new()
	sim.name = SIM_NAME
	# Les jointures ne prennent leur position de départ qu'une fois le squelette dans l'arbre
	# (sinon le ressort reste figé : bug trouvé au lot A5, test_cloth_lags_behind_a_moving_body).
	sim.tree_entered.connect(sim.reset, CONNECT_DEFERRED)
	skeleton.add_child(sim)
	sim.set_setting_count(chains.size())
	for i in chains.size():
		var chain: Array = chains[i]
		sim.set_root_bone_name(i, String(chain[0]))
		sim.set_end_bone_name(i, String(chain[chain.size() - 1]))
		sim.set_stiffness(i, float(spring.get("raideur", 2.0)))
		sim.set_drag(i, float(spring.get("freinage", 0.4)))
		sim.set_gravity(i, float(spring.get("gravite", 0.5)))
		sim.set_radius(i, float(spring.get("rayon", 0.03)))
		sim.set_enable_all_child_collisions(i, true)
	var radii: Dictionary = data().get("capsules", {})
	for side in ["Left", "Right"]:
		for part: Array in [["UpLeg", "Leg", "cuisse"], ["Leg", "Foot", "tibia"]]:
			var bone := skeleton.find_bone("mixamorig_%s%s" % [side, part[0]])
			var child := skeleton.find_bone("mixamorig_%s%s" % [side, part[1]])
			if bone < 0 or child < 0:
				continue
			var length := skeleton.get_bone_rest(child).origin.length()
			var capsule := SpringBoneCollisionCapsule3D.new()
			capsule.name = "Jambe_%s_%s" % [side, part[2]]
			capsule.set_bone_name(skeleton.get_bone_name(bone))
			var radius := float(radii.get(part[2], 0.06))
			capsule.set_radius(radius)
			capsule.set_height(length + radius * 2.0)
			capsule.set_position_offset(Vector3(0, length * 0.5, 0))
			sim.add_child(capsule)
	return sim


## Le corps, qui porte la jupe : jamais un visage ou une coiffure en pièce à part.
static func _skinned_mesh(model: Node) -> MeshInstance3D:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if String(mesh.name) in CharacterOutfit.APART:
			continue
		if mesh.skin != null and mesh.mesh is ArrayMesh and mesh.mesh.get_surface_count() > 0:
			return mesh
	return null


## Oublie les modèles préparés (tests : nouvelles données).
static func reset() -> void:
	_data = {}
	_prepared.clear()
