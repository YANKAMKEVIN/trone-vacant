extends GutTest
## Profils fermés et courbes : les nouvelles silhouettes doivent rester des volumes.


func _key(point: Vector3) -> String:
	return "%d:%d:%d" % [roundi(point.x * 10000), roundi(point.y * 10000), roundi(point.z * 10000)]


func test_bevelled_concave_portal_is_closed_and_clockwise() -> void:
	var profile := PackedVector2Array([Vector2(-3, 0), Vector2(-1.2, 0),
		Vector2(-0.95, 0.25), Vector2(0.95, 0.25), Vector2(1.2, 0), Vector2(3, 0),
		Vector2(3, 0.65), Vector2(-3, 0.65)])
	for reverse in [false, true]:
		if reverse:
			profile.reverse()
		var mesh := EkondoForms.extrude(profile, 1.35, 0.07)
		var faces := mesh.get_faces()
		var normals: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
		var edges := {}
		for i in range(0, faces.size(), 3):
			var cross := (faces[i + 1] - faces[i]).cross(faces[i + 2] - faces[i])
			assert_gt(cross.length(), 0.00001)
			assert_lt(cross.dot(normals[i]), 0.0, "face avant horaire")
			for j in 3:
				var a := _key(faces[i + j])
				var b := _key(faces[i + (j + 1) % 3])
				var key := (a + "/" + b) if a < b else (b + "/" + a)
				edges[key] = int(edges.get(key, 0)) + 1
		for count in edges.values():
			assert_eq(count, 2, "chaque arête appartient à deux faces, aucun trou")
		assert_almost_eq(mesh.get_aabb().size.z, 1.35, 0.0001)


func test_curved_timber_keeps_finite_faces_without_twisted_frame() -> void:
	var mesh := EkondoForms.tube(PackedVector3Array([Vector3.ZERO,
		Vector3(0.15, 0.47, 0), Vector3(0.55, 0.77, 0), Vector3(0.85, 0.82, 0)]), 0.11, 0.06, 10)
	for point in mesh.get_faces():
		assert_true(point.is_finite())
	assert_gt(mesh.get_aabb().size.x, 0.85)
	assert_gt(mesh.get_aabb().size.y, 0.82)


func test_leaves_have_small_folded_opaque_geometry() -> void:
	var mesh := EkondoVegetation.leaf_mesh()
	assert_eq(mesh.get_faces().size(), 12, "quatre triangles pour un rameau texturé plié")
	assert_gt(mesh.get_aabb().size.y, 0.05, "pli central modelé")
	var normals: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
	for normal in normals:
		assert_gt(normal.y, 0.0)


func test_organic_path_preserves_ends_and_smooth_radial_normals() -> void:
	var path := PackedVector3Array([Vector3.ZERO, Vector3(0.2, 1, 0), Vector3(0.8, 2, 0.1)])
	var curve := EkondoForms.smooth_path(path)
	assert_eq(curve[0], path[0])
	assert_eq(curve[-1], path[-1])
	assert_gt(curve.size(), path.size())
	var mesh := EkondoForms.tube(curve, 0.3, 0.1, 8, true)
	var normals: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
	assert_ne(normals[0], normals[1], "normales interpolées autour des branches")
	for p: Vector3 in mesh.get_faces():
		assert_true(p.is_finite())


## Le moteur retourne déjà la normale au dos d'une matière à deux faces : la retourner encore
## laissait noire toute feuille vue de dos, même en plein soleil.
func test_leaf_backs_are_not_flipped_twice() -> void:
	var code: String = load("res://game/world/ekondo_leaves.gdshader").code
	var body := code.substr(code.find("void fragment"))
	assert_false(body.contains("\tNORMAL = -NORMAL") or body.contains(") NORMAL = -NORMAL"))
