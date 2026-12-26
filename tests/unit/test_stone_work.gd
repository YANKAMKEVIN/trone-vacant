extends GutTest
## Pierres posées à la main ([StoneWork]) : bord du vide et dalles de la Passe basse, muret du Cercle des rois.


func _specs(place: String, kind: String) -> Array:
	return RoomLayout.load_place(place).data.dehors[kind]


func _build(place: String, outside: Dictionary) -> Node3D:
	var layout := RoomLayout.load_place(place)
	var root: Node3D = add_child_autofree(Node3D.new())
	StoneWork.build(layout, outside, layout.data.surfaces, root)
	return root


func test_nothing_is_built_without_the_options() -> void:
	assert_eq(_build("cercle_rois", {"touffes": []}).get_child_count(), 0)


func test_the_low_wall_opens_only_where_asked() -> void:
	var spec: Dictionary = _specs("cercle_rois", "enclos")[0]
	var gap: Array = spec.vides[0]
	var spots := StoneWork.outline(spec, 0.5)
	assert_gt(spots.size(), 60)
	var nearest := 180.0
	for spot: Array in spots:
		var heading := rad_to_deg(atan2(spot[0].x, -spot[0].y))
		nearest = minf(nearest, absf(wrapf(heading - float(gap[0]), -180.0, 180.0)))
	assert_between(nearest, float(gap[1]), float(gap[1]) + 6.0, "le passage reste ouvert, et lui seul")


func test_the_low_wall_stops_the_hero_in_the_corners_only() -> void:
	var spec: Dictionary = _specs("cercle_rois", "enclos")[0]
	var body := _build("cercle_rois", {"enclos": [spec]}).get_node(str(spec.id) + "_coins")
	var straight := Vector2(spec.taille[0], spec.taille[1]) / 2.0 - Vector2.ONE * float(spec.coin)
	assert_gt(body.get_child_count(), 3)
	for shape: CollisionShape3D in body.get_children():
		assert_true(absf(shape.position.x) > straight.x and absf(shape.position.z) > straight.y, "coin seulement")


func test_arena_slabs_are_almost_flush_and_never_stop_anyone() -> void:
	var spec: Dictionary = _specs("passe_basse", "dallages")[0]
	var root := _build("passe_basse", {"dallages": [spec]})
	var slabs: MeshInstance3D = root.get_node(str(spec.id))
	var ground := RoomLayout.load_place("passe_basse").ground_y(spec.centre[0], spec.centre[1])
	assert_between(slabs.position.y + slabs.mesh.get_aabb().end.y - ground, 0.01, 0.08, "au ras du sol")
	assert_eq(root.find_children("*", "CollisionShape3D", true, false).size(), 0)


## Les pierres du bord sont un décor : aucune ne se pose sur une voie.
func test_scattered_stones_stay_off_the_paths() -> void:
	var field := RoomLayout.load_place("passe_basse").field()
	for spec: Dictionary in _specs("passe_basse", "pierres"):
		for p: Array in spec.points:
			var at := Vector2(p[0], p[1])
			if absf(at.x) < 38.0 and absf(at.y) < 48.0:
				assert_gt(field.sample(field.f, at), float(p[2]) * 0.3, "%s %s" % [spec.id, p])


func test_a_place_can_have_its_own_lip() -> void:
	var region := FarLayout.region_data("monts_voiles")
	var own := FarLayout.tuned(region, {"bords": {"anneaux": [{"ecart": 0.0}]}})
	assert_eq((own.bords.anneaux as Array).size(), 1)
	assert_gt((region.bords.anneaux as Array).size(), 1, "région partagée inchangée")
	assert_true(own.bords.has("sol"), "le reste est gardé")


func test_loose_slabs_need_no_ring() -> void:
	var spec: Dictionary = _specs("ecole_monts", "dallages")[0]
	var slabs := _build("ecole_monts", {"dallages": [spec]}).get_node(str(spec.id)) as MeshInstance3D
	var box := slabs.mesh.get_aabb()
	assert_gt(box.size.x, 18.0, "tout le pied de la terrasse")
	assert_between(slabs.position.y + box.end.y, 0.02, 0.09, "presque au ras du pavé")
