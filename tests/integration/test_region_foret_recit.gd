extends GutTest
## Le chapitre 8 posé dans la Forêt des Racines : places des scènes et des combats, sève liée à la source, eau rendue, arches.

const REGION := "foret_region"


func _place(flags: Dictionary, at: Vector3) -> Place:
	var state := Boot.debug_state("chapitre8_region")
	state.flags.merge(flags, true)
	state.position = at
	var place := Place.create(state)
	add_child_autofree(place)
	return place


func _field(place: Place) -> EncounterField:
	return place.get_node("Rencontres")


func _walk_into(place: Place, a: Vector2, b: Vector2) -> bool:
	var steps := ceili(a.distance_to(b) / 0.8)
	for i in steps + 1:
		var p := a.lerp(b, float(i) / steps)
		place.player.global_position = Vector3(p.x, place.layout.ground_y(p.x, p.y) + 0.05, p.y)
		await wait_physics_frames(6)
		if _field(place).busy:
			return true
	return false


## Trouvé par le bot : on traversait le couvert sans que les traqueurs attaquent.
func test_trackers_bar_the_way_to_the_camp() -> void:
	var place := _place({"ch8.etape": "couvert", "ch8.pas": 4, "recit.ch8_region_matin": true, "recit.ch8_04_yande": true}, Vector3(70, 0, 6))
	await wait_physics_frames(5)
	var posted := _field(place).guards.map(func(g: Dictionary) -> String: return str(g.id))
	assert_has(posted, "traqueurs")
	assert_true(await _walk_into(place, Vector2(76, 3), Vector2(92, -10)), "les traqueurs attaquent")


## Un groupe qui garde un chemin s'y tient vraiment : on ne le frôle pas sans le voir.
func test_guards_stand_on_the_way() -> void:
	var place := _place({"ch8.etape": "lisiere"}, Vector3(0, 0, 141))
	var road: PackedVector2Array = BotRoute.load_route(REGION).waypoints
	for entry: Dictionary in _field(place)._entries:
		if bool(entry.get("sur_demande", false)) or str(entry.id).begins_with("reg_"):
			continue
		var g := _field(place)._post(entry)
		var at: Vector2 = (g.watch as EncounterWatch).position
		var near := INF
		for i in range(1, road.size()):
			near = minf(near, Geometry2D.get_closest_point_to_segment(at, road[i - 1], road[i]).distance_to(at))
		assert_lt(near, 1.3, "%s se tient en %s" % [entry.id, at])
		for figure: Node3D in g.figures:
			figure.queue_free()
