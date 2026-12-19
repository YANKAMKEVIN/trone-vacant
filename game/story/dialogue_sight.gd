class_name DialogueSight
extends RefCounted
## Une branche visible peut dépasser son collider, ou ne pas en avoir. Les plans de dialogue
## vérifient aussi les triangles statiques du décor, après un rejet rapide par leurs boîtes.
## Liste et BVH gardés par scène, construits seulement pour les maillages rencontrés.

var _meshes: Array[MeshInstance3D] = []
var _triangles: Dictionary = {}
var _listed: bool = false


func hit(place: Node3D, from: Vector3, to: Vector3, physical: Dictionary, ignored: Array[Node3D] = []) -> Dictionary:
	if not _listed:
		for node in place.find_children("*", "MeshInstance3D", true, false):
			var mesh := node as MeshInstance3D
			# Les corps animés ont leur propre repère de visage ; leurs triangles de repos
			# ne décrivent pas la pose affichée. La couche 2 appartient aux personnages.
			if mesh.skin == null and mesh.layers & CharacterModel.CHARACTER_LAYER == 0:
				_meshes.append(mesh)
		_listed = true
	var best := physical
	var distance := from.distance_to(physical.position) if not physical.is_empty() else from.distance_to(to)
	for mesh in _meshes:
		if not is_instance_valid(mesh) or not mesh.is_visible_in_tree() or mesh.mesh == null:
			continue
		if ignored.any(func(body: Node3D) -> bool: return body == mesh or body.is_ancestor_of(mesh)):
			continue
		var inverse := mesh.global_transform.affine_inverse()
		var begin := inverse * from
		var end := inverse * to
		if mesh.get_aabb().intersects_segment(begin, end) == null:
			continue
		if not _triangles.has(mesh.mesh):
			_triangles[mesh.mesh] = mesh.mesh.generate_triangle_mesh()
		var triangles: TriangleMesh = _triangles[mesh.mesh]
		if triangles == null:
			continue
		var found := triangles.intersect_segment(begin, end)
		if found.is_empty():
			continue
		var at: Vector3 = mesh.global_transform * (found.position as Vector3)
		var reach := from.distance_to(at)
		if reach < distance:
			distance = reach
			best = {"position": at, "collider": mesh}
	return best
