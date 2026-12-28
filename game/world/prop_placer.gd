class_name PropPlacer
extends RefCounted
## Pose les objets peints d'un lieu (section `props` de `data/lieux/<id>.json`) : modèle,
## position (pied de l'objet), orientation, hauteur voulue (mise à l'échelle uniforme depuis
## la boîte du modèle), collision simple (boîte, cylindre, aucune, ou `piliers` : un cylindre
## de `rayon` à chaque [x, z] de `piliers`, pour une charpente qu'on traverse entre ses poteaux)
## et teinte éventuelle (`tint`, avec `reflet` : éclat des feuilles sous la lune, 0 mat).
## Un `model` en `data/decor/<objet>.json` est modelé dans le moteur ([ModeledProp]).
##
## Au niveau bas, un lieu de `data/graphics/allegement.json` prend la version `<objet>_bas.glb` de ses objets.
##
## Les modèles sont rangés dans `assets/decor/` (préparés par tools/assets/objets_salle.sh).


## Ajoute les objets sous [param parent] (nœud « Objets ») ; rend ce nœud.
static func build(props: Array, parent: Node3D, place_id: String = "") -> Node3D:
	var root := Node3D.new()
	root.name = "Objets"
	parent.add_child(root)
	var wind := WindSway.new()
	wind.name = "Vent"
	var light := lightened(place_id)
	for prop: Dictionary in props:
		var node := place(prop, light)
		if node != null:
			root.add_child(node)
			wind.add(node, str(prop.get("model", "")))
	# À côté du nœud « Objets » (un enfant par objet) et non dedans.
	if wind.count() > 0:
		parent.add_child(wind)
	else:
		wind.free()
	return root


## Vrai si les objets du lieu [param place_id] prennent leur version légère au niveau en cours.
static func lightened(place_id: String) -> bool:
	return BodyLighter.wanted() and place_id in BodyLighter.data().get("decor", {}).get("lieux", [])


## Un objet posé ; null si son modèle manque.
## [param light] : dans sa version du niveau bas, si elle existe.
static func place(prop: Dictionary, light: bool = false) -> Node3D:
	var modeled := ModeledProp.describes(str(prop.get("model", "")))
	var model := ModeledProp.create(prop) if modeled else _load_model(prop, light)
	if model == null:
		return null
	var box := bounds(model)
	# Objet modelé : son pied est à l'origine, ses racines descendent sous le sol.
	if modeled:
		var reach := maxf(minf(box.size.x, box.size.z), 0.0)
		box = AABB(Vector3(-reach / 2.0, 0.0, -reach / 2.0), Vector3(reach, box.end.y, reach))
	var height := float(prop.get("height", box.size.y))
	var factor := height / box.size.y if box.size.y > 0.0 else 1.0
	# Le pied de l'objet, centré, à l'origine du corps.
	model.scale = Vector3.ONE * factor
	model.position = -Vector3(box.get_center().x, box.position.y, box.get_center().z) * factor
	var body := StaticBody3D.new()
	body.name = str(prop.get("id", "objet"))
	var at: Array = prop.get("position", [0.0, 0.0, 0.0])
	body.position = Vector3(at[0], at[1], at[2])
	body.rotation.y = deg_to_rad(float(prop.get("yaw_deg", 0.0)))
	body.add_child(model)
	if str(prop.get("collider", "box")) == "piliers":
		_add_posts(body, prop, box.size.y * factor)
	else:
		_add_collider(body, str(prop.get("collider", "box")), box.size * factor,
			float(prop.get("collider_scale", 1.0)))
	var shadow := bool(prop.get("cast_shadow", true))
	# `clarte` : un bois trop sombre remonte au-dessus de sa propre valeur (comme les matières bâties).
	var tint := Color(str(prop.get("tint", "ffffff"))) * float(prop.get("clarte", 1.0))
	tint.a = 1.0
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if tint != Color.WHITE and not modeled:
			_tint(mesh, tint, float(prop.get("reflet", -1.0)))
	# « dense » : décor seul, masqué au niveau bas, sa collision avec lui.
	if bool(prop.get("dense", false)):
		body.add_to_group(TrailDressing.DENSE_GROUP)
	body.set_meta("size", box.size * factor)
	return body


static func _load_model(prop: Dictionary, light: bool = false) -> Node3D:
	var path := str(prop.get("model", ""))
	if light:
		path = ModelVariants.pick(path, ModelVariants.LOW)
	var scene: PackedScene = load(path) if ResourceLoader.exists(path) else null
	if scene == null:
		push_error("Objet sans modèle : %s" % prop.get("id", "?"))
		return null
	return scene.instantiate()


## Teinte multipliée à la couleur peinte (`tint`) : accorde un modèle à la lumière du lieu
## (l'écorce grise d'un fromager sous la lune). Matériaux copiés : le modèle partagé reste intact.
static func _tint(mesh: MeshInstance3D, tint: Color, shine: float = -1.0) -> void:
	for surface in mesh.mesh.get_surface_count():
		var material := mesh.get_active_material(surface) as BaseMaterial3D
		if material == null:
			continue
		var copy := material.duplicate() as BaseMaterial3D
		copy.albedo_color = copy.albedo_color * tint
		if shine >= 0.0:
			copy.metallic_specular = shine
			copy.metallic = 0.0
			copy.metallic_texture = null
			copy.roughness_texture = null
			copy.roughness = 1.0
		mesh.set_surface_override_material(surface, copy)


## Boîte englobante de tous les maillages de [param model], dans son repère.
static func bounds(model: Node3D) -> AABB:
	var result := AABB()
	var first := true
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var local := _transform_to(model, mesh) * mesh.get_aabb()
		result = local if first else result.merge(local)
		first = false
	return result


static func _transform_to(root: Node3D, node: Node3D) -> Transform3D:
	var xform := Transform3D.IDENTITY
	var current: Node = node
	while current != null and current != root:
		if current is Node3D:
			xform = (current as Node3D).transform * xform
		current = current.get_parent()
	return xform


static func _add_posts(body: StaticBody3D, prop: Dictionary, height: float) -> void:
	for at: Array in prop.get("piliers", []):
		var shape := CylinderShape3D.new()
		shape.radius = float(prop.get("rayon", 0.25))
		shape.height = height
		var collider := CollisionShape3D.new()
		collider.shape = shape
		collider.position = Vector3(at[0], height / 2.0, at[1])
		body.add_child(collider)


static func _add_collider(body: StaticBody3D, kind: String, size: Vector3, ratio: float) -> void:
	var shape: Shape3D
	match kind:
		"none":
			return
		"cylinder":
			var cylinder := CylinderShape3D.new()
			cylinder.radius = minf(size.x, size.z) / 2.0 * ratio
			cylinder.height = size.y
			shape = cylinder
		_:
			var box := BoxShape3D.new()
			box.size = Vector3(size.x * ratio, size.y, size.z * ratio)
			shape = box
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = size.y / 2.0
	body.add_child(collider)
