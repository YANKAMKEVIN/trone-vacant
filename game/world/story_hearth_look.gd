extends RefCounted
## Le feu de récit réchauffe sa vraie bâtisse, sans toucher la matière partagée de la province.
## Une forge éteinte ne conserve ni gueule jaune lumineuse ni flamme au sommet.

static func update(place: Place, entry: Dictionary, burning: bool, instant: bool, states: Dictionary) -> void:
	var building := str(entry.get("batiment", ""))
	if building.is_empty(): return
	var id := str(entry.id)
	var old: Dictionary = states.get(id, {})
	if not old.is_empty() and bool(old.on) == burning: return
	var body := place.get_node_or_null("Salle/Batisses/" + building) as Node3D
	if body == null: return
	var previous: Tween = old.get("tween")
	if previous != null and previous.is_valid(): previous.kill()
	var tween: Tween
	if not instant: tween = place.create_tween().set_parallel(true)
	var heat := 1.0 if burning else 0.0
	var glow := clampf(float(entry.get("eclat", 1.0)), 0.0, 1.0)
	var height: Array = entry.get("hauteur_braise", [0, 0])
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		mesh.set_instance_shader_parameter("grain_braise", 1.0 if entry.get("grain_braise", false) else 0.0)
		mesh.set_instance_shader_parameter("hauteur_braise", Vector2(height[0], height[1]))
		if instant:
			_shade(heat, mesh, glow)
		else:
			var cold: Variant = mesh.get_instance_shader_parameter("braise_froide")
			tween.tween_method(_shade.bind(mesh, glow), 1.0 - float(cold) if cold != null else 1.0,
				heat, StoryFires.RISE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	for fragment: String in entry.get("masquer_froid", {}):
		for node: Node3D in body.find_children("*" + fragment + "*", "Node3D", true, false):
			node.visible = burning
	states[id] = {"on":burning, "tween":tween}


static func _shade(heat: float, mesh: MeshInstance3D, glow: float) -> void:
	if not is_instance_valid(mesh): return
	mesh.set_instance_shader_parameter("braise_froide", 1.0 - heat)
	mesh.set_instance_shader_parameter("eclat_local", heat * glow)
