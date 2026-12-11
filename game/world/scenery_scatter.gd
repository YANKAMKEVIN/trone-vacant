class_name SceneryScatter
extends RefCounted
## Semis de décor (section `semis` d'un lieu, lot B2 « densité ») : des dizaines de fougères,
## plantes ou arbustes d'un même modèle, dessinés en UN appel par modèle ([MultiMeshInstance3D])
## pour tenir le budget du processeur du S21. Décor seul : ni collision ni ombre portée ; masqué
## au niveau bas avec le reste du décor dense ([constant TrailDressing.DENSE_GROUP]).
##
## Une ligne : {id, modele, centre: [x, z], taille: [largeur, profondeur], nombre,
## hauteur: [min, max], graine, eviter: [[x, z, rayon], …], teinte}. Les points tombent au hasard
## (graine fixe : le même semis à chaque chargement) dans le rectangle, hors des cercles
## `eviter` et à l'écart des voies d'un lieu tracé.

## Marge laissée au bord d'une voie, en mètres [D].
const ROAD_MARGIN: float = 0.4
## Essais au plus par point demandé (un rectangle presque plein d'interdits rend moins de points).
const TRIES: int = 6


## Ajoute les semis du lieu sous [param root] ; rend le nœud « Semis » (vide si aucun).
static func build(layout: RoomLayout, root: Node3D) -> Node3D:
	var node := Node3D.new()
	node.name = "Semis"
	root.add_child(node)
	for spec: Dictionary in layout.data.get("semis", []):
		var instance := _scatter(layout, spec)
		if instance != null:
			instance.add_to_group(TrailDressing.DENSE_GROUP)
			node.add_child(instance)
	return node


## Points (x, z, angle, hauteur) d'un semis, sans le moteur : testable seul.
static func points(spec: Dictionary, layout: RoomLayout = null) -> Array[Vector4]:
	var out: Array[Vector4] = []
	var centre: Array = spec.get("centre", [0.0, 0.0])
	var size: Array = spec.get("taille", [4.0, 4.0])
	var tall: Array = spec.get("hauteur", [1.0, 1.0])
	var avoid: Array = spec.get("eviter", [])
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.get("graine", hash(str(spec.get("id", "semis")))))
	var wanted := int(spec.get("nombre", 0))
	for i in wanted * TRIES:
		if out.size() >= wanted:
			break
		var at := Vector2(float(centre[0]) + rng.randf_range(-0.5, 0.5) * float(size[0]),
			float(centre[1]) + rng.randf_range(-0.5, 0.5) * float(size[1]))
		var turn := rng.randf() * TAU
		var height := rng.randf_range(float(tall[0]), float(tall[1]))
		if _blocked(at, avoid) or (layout != null and _on_road(layout, at)):
			continue
		out.append(Vector4(at.x, at.y, turn, height))
	return out


static func _blocked(at: Vector2, avoid: Array) -> bool:
	for circle: Array in avoid:
		if at.distance_to(Vector2(float(circle[0]), float(circle[1]))) < float(circle[2]):
			return true
	return false


static func _on_road(layout: RoomLayout, at: Vector2) -> bool:
	if layout.trail == null:
		return false
	for v in layout.trail.voies:
		var samples: PackedVector3Array = v.samples
		for s in samples:
			if at.distance_to(Vector2(s.x, s.z)) < float(v.largeur) / 2.0 + ROAD_MARGIN:
				return true
	return false


static func _scatter(layout: RoomLayout, spec: Dictionary) -> MultiMeshInstance3D:
	var path := str(spec.get("modele", ""))
	if not ResourceLoader.exists(path):
		push_error("Semis %s : modèle introuvable %s" % [spec.get("id", "?"), path])
		return null
	var source := _first_mesh((load(path) as PackedScene).instantiate())
	if source.is_empty():
		return null
	var mesh: Mesh = source.mesh
	var base: Transform3D = source.transform
	var box := base * mesh.get_aabb()
	var unit := 1.0 / maxf(box.size.y, 0.001)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	var placed := points(spec, layout)
	multi.instance_count = placed.size()
	for i in placed.size():
		var p := placed[i]
		var scale := p.w * unit
		var lift := -box.position.y * scale
		var turn := Transform3D(Basis(Vector3.UP, p.z).scaled(Vector3.ONE * scale), Vector3.ZERO)
		# Enfoncée d'un huitième : le pied de la plante (sa motte) ne flotte pas sur les pentes [D].
		var where := Vector3(p.x, layout.ground_y(p.x, p.y) + lift - 0.12 * p.w, p.y)
		multi.set_instance_transform(i, Transform3D(Basis.IDENTITY, where) * turn * base)
	var instance := MultiMeshInstance3D.new()
	instance.name = str(spec.get("id", "semis"))
	instance.multimesh = multi
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if spec.has("teinte"):
		instance.material_override = _tinted(mesh, Color(str(spec.teinte)))
	return instance


## Premier maillage du modèle et sa transformation dans le modèle ; {} si aucun.
static func _first_mesh(scene: Node) -> Dictionary:
	var stack: Array = [[scene, Transform3D.IDENTITY]]
	var found := {}
	while not stack.is_empty():
		var item: Array = stack.pop_front()
		var node: Node = item[0]
		var at: Transform3D = item[1]
		if node is Node3D:
			at = at * (node as Node3D).transform if node != scene else at
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			found = {"mesh": (node as MeshInstance3D).mesh, "transform": at}
			break
		for child in node.get_children():
			stack.append([child, at])
	scene.free()
	return found


static func _tinted(mesh: Mesh, tint: Color) -> Material:
	var original := mesh.surface_get_material(0) as StandardMaterial3D
	if original == null:
		return null
	var copy := original.duplicate() as StandardMaterial3D
	copy.albedo_color = copy.albedo_color * tint
	return copy
