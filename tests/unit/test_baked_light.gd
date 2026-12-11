extends GutTest
## Lumière cuite (LightmapGI) : la salle du trône a sa carte, les chemins cuits retrouvent les
## volumes construits en jeu, les objets peints gardent la lumière ambiante.


func _place(lighting: String = "") -> Node3D:
	var layout := RoomLayout.load_place("salle_du_trone", lighting)
	var place := Node3D.new()
	place.name = "Lieu"
	add_child_autofree(place)
	RoomBuilder.build(layout, place)
	RoomLighting.build(layout, place, false)
	return place


func test_throne_room_has_a_baked_light_for_each_lighting() -> void:
	for lighting in ["", "deuil"]:
		var path := BakedLight.file_of(RoomLayout.load_place("salle_du_trone", lighting))
		assert_false(path.is_empty(), "éclairage « %s »" % lighting)
		assert_true(ResourceLoader.exists(path), "%s cuit (tools/cuire_lumiere.sh)" % path)


func test_place_without_bake_gets_nothing() -> void:
	var layout := RoomLayout.from_data({"id": "essai", "size": {"width": 4, "depth": 4, "height": 3}})
	var place := Node3D.new()
	add_child_autofree(place)
	assert_null(BakedLight.attach(layout, place))


func test_every_baked_user_is_found_in_the_built_room() -> void:
	for lighting in ["", "deuil"]:
		var place := _place(lighting)
		var gi := BakedLight.attach(RoomLayout.load_place("salle_du_trone", lighting), place)
		assert_not_null(gi)
		var data := gi.light_data
		assert_gt(data.get_user_count(), 10)
		for i in data.get_user_count():
			var node := gi.get_node_or_null(data.get_user_path(i)) as MeshInstance3D
			assert_not_null(node, "chemin cuit retrouvé : %s" % data.get_user_path(i))
			if node != null:
				assert_true(node.mesh is PrimitiveMesh and (node.mesh as PrimitiveMesh).add_uv2,
					"%s a ses UV2" % data.get_user_path(i))


func test_props_and_effects_keep_the_ambient_light() -> void:
	var place := _place()
	BakedLight.prepare(place)
	var props := place.get_node("Salle/Objets")
	for node in props.find_children("*", "MeshInstance3D", true, false):
		assert_eq((node as GeometryInstance3D).gi_mode, GeometryInstance3D.GI_MODE_DISABLED)
	for node in place.get_node("Lumieres").find_children("*", "GeometryInstance3D", true, false):
		assert_eq((node as GeometryInstance3D).gi_mode, GeometryInstance3D.GI_MODE_DISABLED)


func test_names_are_the_same_on_every_build() -> void:
	var first := _place()
	BakedLight.prepare(first)
	var second := _place()
	BakedLight.prepare(second)
	var a: Array[String] = []
	var b: Array[String] = []
	for node in first.find_children("*", "MeshInstance3D", true, false):
		a.append(str(first.get_path_to(node)))
	for node in second.find_children("*", "MeshInstance3D", true, false):
		b.append(str(second.get_path_to(node)))
	assert_eq(a, b)
