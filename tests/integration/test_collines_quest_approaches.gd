extends GutTest
## Le conducteur doit s'arrêter face aux deux objets, pas seulement à portée.
var _hero_flags: Dictionary


func before_each() -> void:
	_hero_flags = HeroNames.flags


func after_each() -> void:
	HeroNames.flags = _hero_flags


func test_crest_stops_offer_the_actual_quest_buttons_in_order() -> void:
	var route: BotRoute = BotJourney.load_journey("chapitre7_region").legs[4]
	for row: Array in [["herbe", "ch7_06_herbe", Vector2(-67.8, -25.2)],
			["minerai", "ch7_06_minerai", Vector2(-90, -37.9)]]:
		var state := Boot.debug_state("chapitre7_region")
		state.flags["ch7.etape"] = "paratonnerres"
		state.flags["ch7.main"] = "commencee"
		state.flags["ch7.seydou"] = "commencee"
		state.flags["combat.crete_1"] = true
		state.flags["combat.crete_2"] = true
		ChapterCards.mark_seen(state.flags)
		var at: Vector2 = row[2]
		var index := route.waypoints.find(at)
		assert_gt(index, 0)
		if index < 1: continue
		var layout := RoomLayout.load_place("collines_region")
		state.position = Vector3(at.x, layout.ground_y(at.x, at.y) + 0.1, at.y)
		var place := Place.create(state)
		add_child_autofree(place)
		await wait_physics_frames(5)
		place.player.set_facing(PlayerMotor.facing_yaw(at - route.waypoints[index - 1]))
		await wait_physics_frames(3)
		assert_eq(place.story.offered_id(), str(row[0]))
		assert_true(place.story.act())
		assert_not_null(place.story.runner)
		if place.story.runner != null: assert_eq(place.story.runner.scene.id, str(row[1]))
		place.free()
		await wait_physics_frames(4)
