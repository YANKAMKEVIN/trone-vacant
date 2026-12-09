extends GutTest
## Rayons de lune : volume dans l'axe de la fenêtre, tache au sol sans ombre, poussière.

const SHAFT := {"id": "r", "from": [-6.85, 4.2, 2.25], "direction": [1.0, -0.75, -0.15],
	"size": [1.9, 3.4], "length": 8.0, "intensity": 0.2, "light": 1.0, "dust": 36}


func test_shaft_points_along_its_direction() -> void:
	var shaft := LightShafts.place(SHAFT)
	var forward := -shaft.basis.z
	assert_almost_eq(forward, Vector3(1.0, -0.75, -0.15).normalized(), Vector3.ONE * 0.0001)
	var volume := shaft.get_node("Volume") as MeshInstance3D
	assert_eq((volume.mesh as BoxMesh).size, Vector3(1.9, 3.4, 8.0))
	assert_almost_eq(volume.position.z, -4.0, 0.0001, "le volume part de la fenêtre")
	assert_eq(volume.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	shaft.free()


func test_floor_patch_never_casts_shadows() -> void:
	var shaft := LightShafts.place(SHAFT)
	var spot := shaft.get_node("Tache") as SpotLight3D
	assert_false(spot.shadow_enabled)
	assert_false(spot.get_meta("casts_shadow"), "aucun niveau de graphismes ne lui donne d'ombre")
	assert_gt(spot.spot_range, 8.0)
	shaft.free()


func test_dust_and_patch_are_optional() -> void:
	var shaft := LightShafts.place({"length": 5.0})
	assert_null(shaft.get_node_or_null("Tache"))
	assert_null(shaft.get_node_or_null("Poussiere"))
	assert_not_null(shaft.get_node_or_null("Volume"))
	shaft.free()


func test_dust_floats_inside_the_beam() -> void:
	var shaft := LightShafts.place(SHAFT)
	var dust := shaft.get_node("Poussiere") as CPUParticles3D
	assert_eq(dust.amount, 36)
	assert_true(dust.local_coords)
	var extents := dust.emission_box_extents
	assert_true(extents.x < 0.95 and extents.y < 1.7 and extents.z < 4.0)
	shaft.free()
