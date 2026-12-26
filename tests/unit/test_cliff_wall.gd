extends GutTest
## Parois modelées de la Passe basse ([CliffWall]) et stèles gravées ([RuneStele], `gravure`).

const GROOVE := 1


func _walls() -> Array:
	return RoomLayout.load_place("passe_basse").data.dehors.falaises


func test_walls_leave_the_walkable_ground_free() -> void:
	var field := RoomLayout.load_place("passe_basse").field()
	for spec: Dictionary in _walls():
		for at: Vector3 in CliffWall.mesh(spec).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var flat := Vector2(at.x, at.z)
			if absf(flat.x) < 38.0 and absf(flat.y) < 48.0 and field.sample(field.f, flat) < 0.5:
				fail_test("%s avance sur le chemin en %s" % [spec.id, flat])
				return
	pass_test("aucune paroi sur le chemin")


func test_walls_face_the_gorge_and_stay_cheap() -> void:
	var total := 0
	for spec: Dictionary in _walls():
		var arrays := CliffWall.mesh(spec).surface_get_arrays(0)
		total += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		var facing := Vector3.ZERO
		for normal: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
			facing += normal
		var west: bool = float(spec.points[0][0]) < 0.0
		assert_eq(facing.x > 0.0, west, "%s regarde la gorge" % spec.id)
		assert_lt(float(spec.pied), -10.0, "%s descend sous les nuages" % spec.id)
	assert_lt(total, 36000, "triangles des quatre parois")


func test_the_same_seed_gives_the_same_wall() -> void:
	var spec: Dictionary = _walls()[0]
	assert_eq(CliffWall.mesh(spec).get_aabb(), CliffWall.mesh(spec).get_aabb())


## Un signe gravé prend la lumière : ses deux versants se font face au lieu d'un aplat tourné vers l'œil.
func test_carved_signs_have_two_slopes() -> void:
	for id: String in ["stele_sommet", "stele_roi", "stele_passe"]:
		var spec := DataFile.load_dict("res://data/decor/%s.json" % id)
		var carved := RuneStele.build(spec)
		var tilts := {}
		for normal: Vector3 in carved.surface_get_arrays(GROOVE)[Mesh.ARRAY_NORMAL]:
			tilts[signf(snappedf(normal.y, 0.01))] = true
		assert_true(tilts.has(1.0) and tilts.has(-1.0), "%s : versants" % id)
		spec.erase("gravure")
		for normal: Vector3 in RuneStele.build(spec).surface_get_arrays(GROOVE)[Mesh.ARRAY_NORMAL]:
			assert_almost_eq(absf(normal.z), 1.0, 0.001, "aplat sans l'option")
			break


func test_surface_options_stay_off_by_default() -> void:
	var plain := {"albedo": "res://assets/decor/chapitre1/textures/monts_dalles.jpg", "tint": "808080"}
	var material := SurfaceMaterial.build(plain, "ffffff")
	assert_false(material.detail_enabled)
	assert_eq(material.albedo_color, Color("808080"))
	var stained := SurfaceMaterial.build(plain.merged({"clarte": 2.0, "plages": {"albedo": plain.albedo, "tile_m": 10.0}}), "ffffff")
	assert_true(stained.detail_enabled)
	assert_almost_eq(stained.albedo_color.r, Color("808080").r * 2.0, 0.001)


## Bug : le ravin passait sous la case ouest de la porte, posée douze mètres trop bas.
func test_the_gate_houses_stand_on_the_same_ground() -> void:
	var layout := RoomLayout.load_place("passe_basse")
	var gate := layout.ground_y(0.0, -31.0)
	for house: Dictionary in layout.data.batisses:
		if str(house.type) == "maison":
			assert_almost_eq(layout.ground_y(house.position[0], house.position[2]), gate, 1.0, str(house.id))
