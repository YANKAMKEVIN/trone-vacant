extends GutTest
## Tentures peintes : panneau à la bonne taille, tourné vers la salle, tissu qui ondule ou non.

const BANNER := "res://assets/decor/salle_du_trone/textures/banniere.jpg"


func test_banner_is_a_sized_panel_facing_the_room() -> void:
	var node := WallHangings.place({"id": "b", "texture": BANNER, "position": [6.97, 5.2, 2.0],
		"yaw_deg": -90, "size": [1.2, 4.8]})
	assert_not_null(node)
	assert_eq((node.mesh as QuadMesh).size, Vector2(1.2, 4.8))
	assert_almost_eq(node.position, Vector3(6.97, 5.2, 2.0), Vector3.ONE * 0.0001)
	# Mur est : la face du panneau (+z local) regarde vers l'intérieur (-x).
	var facing := node.transform.basis.z
	assert_almost_eq(facing.x, -1.0, 0.0001)
	assert_eq(node.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	node.free()


func test_cloth_sways_and_rigid_panel_does_not() -> void:
	var cloth := WallHangings.place({"texture": BANNER, "sway": 0.04})
	assert_true(cloth.material_override is ShaderMaterial)
	assert_gt((cloth.mesh as QuadMesh).subdivide_depth, 0, "assez de sommets pour onduler")
	var rigid := WallHangings.place({"texture": BANNER})
	assert_true(rigid.material_override is StandardMaterial3D)
	cloth.free()
	rigid.free()


func test_window_can_glow() -> void:
	var window := WallHangings.place({"texture": BANNER, "emission": 1.5})
	var material := window.material_override as StandardMaterial3D
	assert_true(material.emission_enabled)
	assert_almost_eq(material.emission_energy_multiplier, 1.5, 0.0001)
	window.free()


func test_missing_texture_places_nothing() -> void:
	assert_null(WallHangings.place({"id": "x", "texture": "res://introuvable.jpg"}))
	assert_push_error("Tenture sans texture")
