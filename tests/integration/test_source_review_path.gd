extends GutTest
## Le conducteur doit contourner les vraies lampes, sans les supprimer du décor.
var _hero_flags: Dictionary


func before_each() -> void:
	_hero_flags = HeroNames.flags


func after_each() -> void:
	HeroNames.flags = _hero_flags


func test_reading_route_has_room_for_the_child_capsule() -> void:
	var state := Boot.debug_state("chapitre3_region")
	state.flags["ch3.etape"] = "fouille"
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	place.story.set_process(false)
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = 1
	query.exclude = [place.player.get_rid()]
	var space := place.get_world_3d().direct_space_state
	query.transform.origin = Vector3(-37, place.layout.ground_y(-37, -46.4) + 1.0, -46.4)
	assert_false(space.intersect_shape(query).is_empty(), "la lampe qui bloquait la prise existe toujours")
	var route: BotRoute = BotJourney.load_journey("chapitre3_region").legs[-2]
	var start: int = route.waypoints.find(Vector2(-34.6, -22.4))
	assert_gte(start, 0)
	if start < 0: return
	var path := route.waypoints.slice(start)
	for i in range(1, path.size()):
		var clear := true
		for sample in 40:
			var at: Vector2 = path[i - 1].lerp(path[i], sample / 39.0)
			query.transform.origin = Vector3(at.x, place.layout.ground_y(at.x, at.y) + 1.0, at.y)
			if not space.intersect_shape(query).is_empty(): clear = false
		assert_true(clear, "passage physique du segment " + str(i))
