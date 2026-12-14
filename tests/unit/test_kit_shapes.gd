extends GutTest
## Formes modelées du décor courant ([KitShapes], [KitModeled]) : budget de triangles, lumière
## cuite dans les sommets, forme stable à chaque visite, boîtes gardées cachées sous une lumière
## cuite et retirées sans.

const SURFACES := {}


func _triangles(mesh: Mesh) -> int:
	return mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() / 3 if mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] != null \
		else mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() / 3


func _build(spec: Dictionary, keep: bool) -> StaticBody3D:
	var parent := Node3D.new()
	add_child_autofree(parent)
	return KitBuildings.build([spec], SURFACES, parent, keep).get_child(0) as StaticBody3D


func test_shapes_stay_within_the_triangle_budget() -> void:
	assert_lt(_triangles(KitShapes.block(Vector3(3.4, 1.8, 3.2), 0.16, 0.05, 0.03, 1, -1.0, 8)), 1200)
	assert_lt(_triangles(KitShapes.thatch_roof(Vector3(3.4, 1.5, 3.2), 0.45, 0.12, 0.04, 1)), 500)
	assert_lt(_triangles(KitShapes.rock(Vector3(2, 1.5, 2), 3)), 600)
	assert_lt(_triangles(KitShapes.stone_wall(Vector3(22.0, 0.5, 0.9), 5)), 6000,
		"un muret de 22 m, une seule surface")


func test_shapes_carry_baked_light_in_vertex_colors() -> void:
	var walls := KitShapes.block(Vector3(3, 2, 3), 0.15, 0.04, 0.02, 4, -1.0)
	var colors: PackedColorArray = walls.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var low := 1.0
	var high := 0.0
	for c in colors:
		low = minf(low, c.r)
		high = maxf(high, c.r)
	assert_almost_eq(low, KitShapes.FOOT_DARK, 0.05, "le pied du mur est sombre")
	assert_gt(high, 0.95, "le haut du mur garde toute sa lumière")


func test_same_name_gives_the_same_shape() -> void:
	var a := KitShapes.stone_wall(Vector3(8, 0.5, 0.9), hash("muret_a"))
	var b := KitShapes.stone_wall(Vector3(8, 0.5, 0.9), hash("muret_a"))
	var c := KitShapes.stone_wall(Vector3(8, 0.5, 0.9), hash("muret_b"))
	assert_eq(a.surface_get_arrays(0)[Mesh.ARRAY_VERTEX], b.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	assert_ne(a.surface_get_arrays(0)[Mesh.ARRAY_VERTEX], c.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])


func test_roof_covers_the_walls_and_droops_at_the_eaves() -> void:
	var roof := KitShapes.thatch_roof(Vector3(4, 1.8, 3), 0.45, 0.12, 0.0, 1)
	var box := roof.get_aabb()
	assert_gte(box.size.x, 4.9, "déborde des murs")
	assert_almost_eq(box.end.y, 1.8, 0.1, "le faîtage")
	assert_lt(box.position.y, -0.1, "les avant-toits retombent")


func test_house_keeps_hidden_boxes_under_a_baked_light() -> void:
	var spec := {"id": "m", "type": "maison", "position": [0, 0, 0], "taille": [3.4, 3.2, 2.4]}
	var kept := _build(spec, true)
	var removed := _build(spec, false)
	var hidden := kept.find_children("*", "MeshInstance3D", true, false).filter(
		func(n: Node) -> bool: return not (n as Node3D).is_visible_in_tree())
	assert_gt(hidden.size(), 0, "les boîtes gardent leur chemin pour la carte cuite")
	var seen := removed.find_children("*", "MeshInstance3D", true, false).filter(
		func(n: Node) -> bool: return not (n as Node3D).is_visible_in_tree())
	assert_eq(seen.size(), 0, "sans lumière cuite, rien de caché")
	var shape_a := kept.get_children().filter(func(c: Node) -> bool: return c is CollisionShape3D)
	var shape_b := removed.get_children().filter(func(c: Node) -> bool: return c is CollisionShape3D)
	assert_eq(shape_a.size(), shape_b.size(), "collisions inchangées")


func test_shelter_keeps_its_posts_and_roof_visible() -> void:
	var body := _build({"id": "a", "type": "abri", "position": [0, 0, 0], "taille": [3.0, 3.0, 2.6]}, true)
	var visible_meshes := body.find_children("*", "MeshInstance3D", true, false).filter(
		func(n: Node) -> bool: return (n as Node3D).is_visible_in_tree())
	# quatre poteaux, la dalle modelée, le toit modelé, le tissu.
	assert_eq(visible_meshes.size(), 7)
