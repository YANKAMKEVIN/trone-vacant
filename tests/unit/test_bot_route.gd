extends GutTest

const DT := 1.0 / 60.0


func _route(points: Array, extra := {}) -> BotRoute:
	var data := {"place": "t", "waypoints": points, "arrive_radius": 0.3, "timeout_s": 5.0, "stuck_s": 1.0}
	data.merge(extra, true)
	return BotRoute.from_data(data)


func test_follows_waypoints_until_arrived() -> void:
	var route := _route([[0, -2], [2, -2]])
	var at := Vector2.ZERO
	for i in 600:
		var dir := route.steer(at, DT)
		if route.status != BotRoute.Status.RUNNING:
			break
		at += dir * 3.0 * DT
	assert_eq(route.status, BotRoute.Status.ARRIVED)
	assert_true(at.distance_to(Vector2(2, -2)) <= 0.3)


func test_stuck_when_no_progress() -> void:
	var route := _route([[0, -5]])
	for i in 120:
		route.steer(Vector2.ZERO, DT)
	assert_eq(route.status, BotRoute.Status.STUCK)
	assert_eq(route.status_name(), "STUCK")


func test_timeout() -> void:
	var route := _route([[0, -50]], {"stuck_s": 100.0})
	var at := Vector2.ZERO
	for i in 400:
		at += route.steer(at, DT) * 0.5 * DT
	assert_eq(route.status, BotRoute.Status.TIMEOUT)


func test_to_stick_inverts_world_direction() -> void:
	for yaw in [0.0, 0.7, -2.1, PI]:
		var stick := Vector2(0.3, 0.8).normalized()
		var world := PlayerMotor.world_direction(stick, yaw)
		assert_almost_eq(BotRoute.to_stick(world, yaw), stick, Vector2.ONE * 1e-5)


func test_real_route_loads() -> void:
	var route := BotRoute.load_route("salle_du_trone")
	assert_eq(route.place, "salle_du_trone")
	assert_true(route.waypoints.size() >= 2)
	assert_has(route.expect_flags, "salle_du_trone.trone_approche")


func test_hold_waits_at_a_waypoint() -> void:
	var route := _route([{"position": [0, 0], "attendre": 0.5}, [0, -1]])
	assert_false(route.is_holding())
	assert_eq(route.steer(Vector2.ZERO, DT), Vector2.ZERO)
	assert_true(route.is_holding())
	for i in 40:
		route.steer(Vector2.ZERO, DT)
	assert_false(route.is_holding(), "pause finie")
	assert_eq(route.index, 1)
	assert_eq(route.status, BotRoute.Status.RUNNING)


func test_journey_moves_to_the_leg_of_each_place() -> void:
	var journey := BotJourney.from_data({"expect_flags": ["f"], "timeout_s": 9.0, "etapes": [
		{"place": "a", "attendre_voyage": true}, {"place": "b"}, {"place": "a"}]})
	assert_eq(journey.legs.size(), 3)
	assert_true(journey.current().await_travel)
	assert_false(journey.arrive("c"), "lieu sans étape")
	assert_true(journey.arrive("b"))
	assert_true(journey.arrive("a"), "un lieu revisité a sa propre étape")
	assert_eq(journey.index, 2)
	assert_true(journey.is_last())
	assert_eq(journey.timeout_s, 9.0)


func test_journey_travel_into_the_same_place_takes_the_next_leg_only() -> void:
	var journey := BotJourney.from_data({"etapes": [
		{"place": "a", "attendre_voyage": true}, {"place": "a"}, {"place": "b"}, {"place": "a"}]})
	assert_false(journey.arrive_next("b"), "seulement l'étape qui suit")
	assert_true(journey.arrive_next("a"), "la cour au couronnement : un voyage vers la cour")
	assert_eq(journey.index, 1)
	assert_false(journey.arrive_next("a"), "l'étape suivante est ailleurs")


func test_single_place_file_is_one_leg() -> void:
	var journey := BotJourney.load_journey("salle_du_trone")
	assert_eq(journey.legs.size(), 1)
	assert_true(journey.is_last())


func test_chapter_one_journey_really_arrives_after_the_adult_ellipse() -> void:
	var journey := BotJourney.load_journey("chapitre1")
	assert_eq(journey.legs[0].place, "sentier_brumes")
	assert_eq(journey.legs.back().place, "sentier_brumes")
	assert_true(journey.legs[-2].await_travel, "attendre le voyage après le carton")
	assert_true(journey.legs.back().waypoints.is_empty(), "l’arrivée réelle termine le parcours")
	assert_true(journey.arrive("refuge_maitres"))
	assert_has(journey.expect_flags, "chapitre1.fini")


func test_prologue_journey_visits_every_place_in_order() -> void:
	var journey := BotJourney.load_journey("prologue")
	var places: Array[String] = []
	for leg in journey.legs:
		places.append(leg.place)
	assert_eq(places, ["appartements_aube", "grande_cour", "salle_du_trone", "appartements_aube",
		"couloir_servantes", "salle_du_trone", "appartements_aube", "jardins_fleuve", "foret_fleuve",
		"portes_veilleuses", "monts_region"] as Array[String], "la fin du prologue mène aux Monts")
	assert_has(journey.expect_flags, "prologue.fini")


## Une scène emmène le joueur ailleurs dans le même lieu pendant une pause : le point compte comme
## atteint, et le bot ne se croit pas bloqué en repartant de loin (bug du bot du chapitre 3).
func test_travel_during_a_hold_counts_the_point_as_reached() -> void:
	var route := BotRoute.from_data({"place": "a", "stuck_s": 1.0,
		"waypoints": [{"position": [0, 0], "attendre": 5.0}, [0, -2]]})
	route.steer(Vector2(0, 0.1), 0.1)
	route.steer(Vector2(0, 0.1), 0.1)
	assert_true(route.is_holding())
	route.on_travel()
	assert_eq(route.index, 1)
	for i in 15:
		route.steer(Vector2(-7, 6).lerp(Vector2(0, -2), i / 30.0), 0.1)
	assert_eq(route.status, BotRoute.Status.RUNNING, "repartir de loin n'est pas être bloqué")


func test_chapter_three_journey_ends_in_the_searched_yard() -> void:
	var journey := BotJourney.load_journey("chapitre3")
	assert_eq(journey.legs[0].place, "cour_novices")
	assert_eq(journey.legs.back().place, "cour_novices")
	assert_has(journey.legs.back().act_on, "cachette_A")
	assert_has(journey.expect_flags, "chapitre3.fini")


func test_rest_planned_until_the_bot_has_rested() -> void:
	# Bogue du banc du foyer : le bot mangeait ses baumes juste avant de dormir au feu.
	var route := _route([[0, -2]], {"camp": ["fabriquer:baume", "reposer", "partir"]})
	assert_true(route.rest_planned())
	assert_eq(route.next_camp(), "fabriquer:baume")
	assert_true(route.rest_planned())
	assert_eq(route.next_camp(), "reposer")
	assert_false(route.rest_planned())
	assert_false(_route([[0, -2]]).rest_planned())


func test_fleuve_first_travel_can_finish_on_entering_the_itondo_trigger() -> void:
	for id in ["chapitre9_region", "chapitre9_region_racheter"]:
		var route := BotJourney.load_journey(id).current()
		# Déclencheur automatique centré en (0, 50), rayon 3 : il peut partir avant (0, 49).
		for i in route.waypoints.size() - 1:
			route.steer(route.waypoints[i], DT)
		assert_eq(route.steer(Vector2(0, 52.9), DT).length(), 1.0)
		assert_true(route.at_end(), "la scène peut voyager dès l’entrée du rayon, sans retour sur la piste")
		assert_true(route.await_travel)


func test_a_short_scene_move_consumes_its_already_triggered_waypoint() -> void:
	var route:=_route([{"position":[3,4.2],"attendre":2.5},[0,6.6]],{"arrive_radius":.5})
	route.steer(Vector2(3,4.2),DT)
	assert_true(route.is_holding())
	route.after_scene(Vector2(3,4.2),Vector2(4.85,2.45))
	assert_eq(route.index,1,"le geste du tombeau est joué ; ne pas remarcher dans la pierre")
	assert_eq(route.status,BotRoute.Status.RUNNING)
	assert_gt(route.steer(Vector2(4.85,2.45),DT).dot((Vector2(0,6.6)-Vector2(4.85,2.45)).normalized()),.99)
	route.after_scene(Vector2(3,4.2),Vector2(4.85,2.45))
	assert_eq(route.index,1,"pas de double consommation au raccord")


func test_an_unmoved_conversation_keeps_its_pause_and_next_action() -> void:
	var route:=_route([{"position":[3,4.2],"attendre":2.5},[0,6.6]],{"arrive_radius":.5})
	route.steer(Vector2(3,4.2),DT)
	route.after_scene(Vector2(3,4.2),Vector2(3.1,4.2))
	assert_eq(route.index,0)
	assert_true(route.is_holding())
	assert_eq(route.steer(Vector2(3.1,4.2),DT),Vector2.ZERO)


func test_a_scene_before_reaching_a_waypoint_does_not_skip_it() -> void:
	var route:=_route([[3,4.2],[0,6.6]])
	route.after_scene(Vector2.ZERO,Vector2(2,2))
	assert_eq(route.index,0)
	assert_eq(route.status,BotRoute.Status.RUNNING)
