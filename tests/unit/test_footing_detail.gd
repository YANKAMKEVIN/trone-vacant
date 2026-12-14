extends GutTest
## Pied des bâtisses ([FootingDetail]) : ombre de contact et cailloux, en plein air seulement,
## en deux appels de dessin pour tout le lieu, rangés dans le décor dense (masqué au niveau bas).


func _layout(open: bool) -> RoomLayout:
	var layout := RoomLayout.new()
	layout.data = {"plein_air": open}
	return layout


func _houses() -> Node3D:
	var specs := [
		{"id": "m1", "type": "maison", "position": [0.0, 0.0, 0.0], "taille": [4.0, 4.0, 3.0]},
		{"id": "r1", "type": "rocher", "position": [8.0, 0.0, 0.0], "taille": [1.5, 1.5, 1.2]},
	]
	return KitBuildings.build(specs, {}, _holder())


func _holder() -> Node3D:
	var holder := Node3D.new()
	add_child_autofree(holder)
	return holder


func test_open_air_gets_contact_shadow_and_pebbles() -> void:
	var root := _holder()
	var node := FootingDetail.build(_layout(true), _houses(), root, {})
	assert_not_null(node.get_node_or_null("OmbreContact"))
	assert_not_null(node.get_node_or_null("Cailloux"))
	var shadows: MultiMeshInstance3D = node.get_node("OmbreContact")
	assert_eq(shadows.multimesh.instance_count, 2, "une ombre par bâtisse")
	assert_true(node.is_in_group(TrailDressing.DENSE_GROUP))


func test_a_rock_gets_a_shadow_but_no_pebbles_of_its_own() -> void:
	var root := _holder()
	var specs := [{"id": "r1", "type": "rocher", "position": [0.0, 0.0, 0.0], "taille": [1.5, 1.5, 1.2]}]
	var node := FootingDetail.build(_layout(true), KitBuildings.build(specs, {}, _holder()), root, {})
	assert_not_null(node.get_node_or_null("OmbreContact"))
	assert_null(node.get_node_or_null("Cailloux"))


func test_closed_rooms_get_nothing() -> void:
	var node := FootingDetail.build(_layout(false), _houses(), _holder(), {})
	assert_eq(node.get_child_count(), 0)


func test_same_place_same_pebbles() -> void:
	var a := FootingDetail.build(_layout(true), _houses(), _holder(), {})
	var b := FootingDetail.build(_layout(true), _houses(), _holder(), {})
	var pa: MultiMeshInstance3D = a.get_node("Cailloux")
	var pb: MultiMeshInstance3D = b.get_node("Cailloux")
	assert_eq(pa.multimesh.instance_count, pb.multimesh.instance_count)
	assert_eq(pa.multimesh.get_instance_transform(0), pb.multimesh.get_instance_transform(0))
