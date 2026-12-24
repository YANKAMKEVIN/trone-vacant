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
