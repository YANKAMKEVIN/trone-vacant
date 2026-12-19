extends GutTest
## Éventail du regard ([VisionFan2D]) : franc au pied du garde, fondu vers le bord de sa portée.


func _fan() -> Polygon2D:
	var cone := Polygon2D.new()
	cone.polygon = PackedVector2Array([Vector2.ZERO, Vector2(10, -40), Vector2(0, -42), Vector2(-10, -40)])
	add_child_autofree(cone)
	return cone


func test_fan_is_strong_at_the_guard_and_fades_at_the_rim() -> void:
	var cone := _fan()
	VisionFan2D.paint(cone, 0.4)
	assert_eq(cone.vertex_colors.size(), cone.polygon.size(), "une couleur par sommet")
	assert_almost_eq(cone.vertex_colors[0].a, 0.4, 0.001, "plein au pied du garde")
	for i in range(1, cone.polygon.size()):
		assert_almost_eq(cone.vertex_colors[i].a, 0.4 * VisionFan2D.RIM_SHARE, 0.001, "fondu au bord")
	assert_almost_eq(cone.color.a, 0.4, 0.001, "l'opacité du centre reste lisible")


func test_fan_keeps_following_a_changing_shape_and_the_veil() -> void:
	var cone := _fan()
	VisionFan2D.paint(cone, 0.4)
	cone.polygon = PackedVector2Array([Vector2.ZERO, Vector2(5, -20), Vector2(-5, -20)])
	VisionFan2D.paint(cone, 0.08)
	assert_eq(cone.vertex_colors.size(), 3)
	assert_almost_eq(cone.vertex_colors[0].a, 0.08, 0.001, "voilée : presque effacée")


func test_the_fan_uses_the_ember_color() -> void:
	var cone := _fan()
	VisionFan2D.paint(cone, 0.4)
	var ember := UiTokens.color("BRAISE")
	assert_eq(Color(cone.vertex_colors[0], 1.0), Color(ember, 1.0))


func test_guard_posts_and_stealth_cones_are_feathered() -> void:
	var state := GameState.new()
	state.place = "jardins_fleuve"
	state.flags = {"eclairage": "nuit"}
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	var field := place.get_node("Rencontres") as EncounterField2D
	var g := field.posts.post({"id": "essai", "rencontre": "prologue_jardins", "regard_deg": 0.0,
		"terrain": {"centre": [0.0, 0.0]}})
	var cone := g["cone"] as Polygon2D
	assert_eq(cone.vertex_colors.size(), cone.polygon.size())
	assert_gt(cone.vertex_colors[0].a, cone.vertex_colors[1].a, "plus franc près du garde")
