extends GutTest
## Décor courant bâti dans le moteur ([KitBuildings]) : chaque type a ses volumes et sa
## collision, à la taille demandée ; un type inconnu est refusé ; un rocher est le même à
## chaque construction (bruit tiré de son nom).

const SURFACES := {}


func _build(spec: Dictionary) -> StaticBody3D:
	var parent := Node3D.new()
	add_child_autofree(parent)
	var root := KitBuildings.build([spec], SURFACES, parent)
	return root.get_child(0) as StaticBody3D if root.get_child_count() > 0 else null


func _collider(body: Node3D) -> CollisionShape3D:
	for child in body.get_children():
		if child is CollisionShape3D:
			return child
	return null


func test_house_has_walls_roof_and_collision() -> void:
	var body := _build({"id": "m", "type": "maison", "position": [2, 0, 3], "yaw_deg": 90,
		"taille": [4.0, 3.0, 2.8]})
	assert_not_null(body)
	assert_eq(body.position, Vector3(2, 0, 3))
	assert_almost_eq(body.rotation.y, PI / 2, 0.001)
	var shape := _collider(body).shape as BoxShape3D
	assert_eq(shape.size, Vector3(4.0, 2.8, 3.0), "collision des murs")
	assert_gt(body.find_children("*", "MeshInstance3D", true, false).size(), 4, "murs, porte, toit")


func test_shelter_collides_only_on_its_posts() -> void:
	var body := _build({"id": "a", "type": "abri", "position": [0, 0, 0], "taille": [3.0, 3.0, 2.6]})
	var shapes := body.get_children().filter(func(c: Node) -> bool: return c is CollisionShape3D)
	assert_eq(shapes.size(), 4, "quatre poteaux, on passe dessous")


func test_wall_and_rock_have_their_size() -> void:
	var wall := _build({"id": "w", "type": "muret", "position": [0, 0, 0], "taille": [5.0, 0.6, 1.0]})
	assert_eq((_collider(wall).shape as BoxShape3D).size, Vector3(5.0, 1.0, 0.6))
	var rock := _build({"id": "r", "type": "rocher", "position": [0, 0, 0], "taille": [2.0, 1.6, 1.4]})
	var cylinder := _collider(rock).shape as CylinderShape3D
	assert_almost_eq(cylinder.height, 1.4, 0.001)
	assert_lt(cylinder.radius, 1.0, "on frôle le rocher sans buter sur une boîte invisible")


func test_rock_shape_is_stable() -> void:
	var a := _build({"id": "rocher_7", "type": "rocher", "position": [0, 0, 0], "taille": [2, 2, 1.5]})
	var b := _build({"id": "rocher_7", "type": "rocher", "position": [0, 0, 0], "taille": [2, 2, 1.5]})
	var ma := (a.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	var mb := (b.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	assert_eq(ma.get_aabb(), mb.get_aabb(), "même rocher à chaque visite")


func test_unknown_type_is_refused() -> void:
	var body := _build({"id": "x", "type": "tour", "position": [0, 0, 0], "taille": [1, 1, 1]})
	assert_null(body)
	assert_push_error("type inconnu")
