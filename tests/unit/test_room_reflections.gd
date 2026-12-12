extends GutTest
## Reflets locaux (ReflectionProbe) : une sonde par salle intérieure cuite, rendue une fois,
## couvrant la salle ; la section `reflets` la règle ou l'écarte ; le niveau bas la masque.


func _layout(extra: Dictionary = {}) -> RoomLayout:
	var data := {"id": "essai", "size": {"width": 10, "depth": 20, "height": 6},
		"lumiere_cuite": {"fichier": "res://nulle_part.lmbake"}}
	data.merge(extra, true)
	return RoomLayout.from_data(data)


func _holder() -> Node3D:
	var place := Node3D.new()
	add_child_autofree(place)
	return place


func test_baked_room_gets_a_probe_covering_it() -> void:
	var probe := RoomReflections.attach(_layout(), _holder(), false)
	assert_not_null(probe)
	assert_eq(probe.update_mode, ReflectionProbe.UPDATE_ONCE, "rendue une seule fois")
	assert_true(probe.box_projection)
	assert_true(probe.interior)
	assert_false(probe.enable_shadows)
	assert_true(probe.size.x >= 10.0 and probe.size.y >= 6.0 and probe.size.z >= 20.0)
	assert_almost_eq(probe.position.y, 3.0, 0.001)
	assert_almost_eq(probe.position.y + probe.origin_offset.y, RoomReflections.EYE_HEIGHT, 0.001)
	assert_true(probe.is_in_group(RoomReflections.GROUP))


func test_room_without_bake_or_outdoor_gets_none() -> void:
	var plain := RoomLayout.from_data({"id": "nu", "size": {"width": 4, "depth": 4, "height": 3}})
	assert_null(RoomReflections.attach(plain, _holder(), false))
	assert_null(RoomReflections.attach(_layout(), _holder(), true), "pas en plein air")


func test_section_can_tune_or_remove_the_probe() -> void:
	assert_null(RoomReflections.attach(_layout({"reflets": false}), _holder(), false))
	var tuned := RoomReflections.attach(_layout({"reflets": {"centre": [1, 2, 3],
		"taille": [4, 5, 6], "intensite": 0.5}}), _holder(), false)
	assert_eq(tuned.position, Vector3(1, 2, 3))
	assert_eq(tuned.size, Vector3(4, 5, 6))
	assert_almost_eq(tuned.intensity, 0.5, 0.001)
	var plain := RoomLayout.from_data({"id": "nu", "size": {"width": 4, "depth": 4, "height": 3},
		"reflets": {}})
	assert_not_null(RoomReflections.attach(plain, _holder(), false), "section seule : sonde")


func test_throne_room_has_its_probe_in_game() -> void:
	var layout := RoomLayout.load_place("salle_du_trone")
	assert_false(RoomReflections.spec(layout, false).is_empty())


func test_tiers_show_or_hide_reflections() -> void:
	var tiers := QualityTiers.load_default()
	assert_true(bool(tiers.settings("haut").get("reflets", false)))
	# Mesuré sur le S21 (12 décembre) : 4,6 ms de carte graphique, sous 30 images/s à chaud.
	assert_false(bool(tiers.settings("moyen").get("reflets", true)))
	assert_false(bool(tiers.settings("bas").get("reflets", true)))
