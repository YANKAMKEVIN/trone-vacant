extends GutTest
## Salle haute, murets jointifs et herbe fondue de l'École des Monts (chapitre 1, lot 4 des décors).


func _built() -> Node3D:
	var layout := RoomLayout.load_place("ecole_monts")
	var root: Node3D = add_child_autofree(Node3D.new())
	return GreatHall.build(DataFile.load_dict(str(layout.data.architecture)), layout.data.surfaces, root)


func test_hall_stands_on_its_terrace_without_collision() -> void:
	var hall := _built()
	var box := PropPlacer.bounds(hall.get_node("Salle"))
	assert_between(box.size.x, 17.0, 21.0)
	assert_between(box.end.y, 7.5, 10.0, "faîte et mâts")
	assert_eq(hall.find_children("*", "CollisionShape3D", true, false).size(), 0)
	assert_eq(hall.find_children("*", "Light3D", true, false).size(), 0)
	assert_lt(hall.find_children("*", "MeshInstance3D", true, false).size(), 24, "appels de dessin")


func test_stairs_reach_the_terrace() -> void:
	var steps := _built().get_node("Salle/Marches") as MeshInstance3D
	var spec := DataFile.load_dict("res://data/decor/salle_haute.json")
	assert_almost_eq(steps.mesh.get_aabb().end.y, float(spec.terrasse.haut) + 0.42, 0.15)


func test_coarse_walls_have_fewer_stones_and_the_default_is_unchanged() -> void:
	var size := Vector3(6, 1.15, 0.55)
	var tones := ["b8b0a4"]
	var fine := DryStone.wall(size, 3, tones).surface_get_array_len(0)
	assert_eq(fine, DryStone.wall(size, 3, tones, 1.0).surface_get_array_len(0))
	assert_lt(DryStone.wall(size, 3, tones, 1.4).surface_get_array_len(0), fine * 0.7)


func test_faded_patch_ends_in_nothing_and_a_plain_zone_stays_a_slab() -> void:
	var zone := {"id": "essai", "surface": "herbe", "centre": [0, 0], "taille": [6, 4]}
	var surfaces: Dictionary = RoomLayout.load_place("ecole_monts").data.surfaces
	var root: Node3D = autofree(Node3D.new())
	assert_eq(GroundPatches.build([zone], surfaces, root).get_child_count(), 1)
	zone["fondu"] = 1.0
	var zones := GroundPatches.build([zone], surfaces, root)
	assert_false((zones.get_node("essai") as Node3D).visible, "la dalle cuite attend, cachée")
	var arrays := (zones.get_node("essai_fondue") as MeshInstance3D).mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var tones: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var most := 0.0
	for i in points.size():
		most = maxf(most, tones[i].a)
		if absf(points[i].x) > 2.99 or absf(points[i].z) > 1.99:
			assert_eq(tones[i].a, 0.0)
	assert_eq(most, 1.0)


func test_every_school_wall_is_of_the_same_stone() -> void:
	for spec: Dictionary in RoomLayout.load_place("ecole_monts").data.batisses:
		if spec.type == "muret":
			assert_true(spec.has("galets"), str(spec.id))
