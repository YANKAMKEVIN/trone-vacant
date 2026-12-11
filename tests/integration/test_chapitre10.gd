extends GutTest
## Le chapitre 10 (dossier 10, les Hautes Terres), lot 1 : ses dix lieux se chargent sous le
## climat des Hautes Terres, sont habillés, ont un tracé valide (une principale et des détours qui
## paient), des paliers de combat plats et dégagés, et tiennent le budget de chaque niveau.

const PLACES: Array[String] = ["sentier_falaises", "mbehla", "vallee", "bergeries",
	"falaises_aigles", "pierre_serment", "cretes_feux", "fort_col"]
## Les deux pièces sans tracé : le haut de la tour du Feu-signal (plein air) et la tour de Mvondo (intérieur).
const ROOMS: Array[String] = ["tour_feu_signal", "tour_mvondo"]
## Paliers où les combats du chapitre se poseront (lot 3) [D].
const FIGHT_CLEARINGS: Dictionary = {
	"sentier_falaises": ["corniche_1", "corniche_2"],
	"vallee": ["aire", "sentier_bas"],
	"bergeries": ["enclos_est", "enclos_ouest"],
	"falaises_aigles": ["corniche", "grotte"],
	"pierre_serment": ["plateau"],
	"cretes_feux": ["tour_1", "tour_2"],
	"fort_col": ["cour", "falaise_1", "falaise_2"],
}


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = RoomLayout.load_place(place_id).spawn
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func test_places_are_in_the_highlands() -> void:
	for id in PLACES + ROOMS:
		var place := await _place(id)
		assert_eq(str(place.climate.get("region", "")), "hautes_terres", id)
		place.free()


func test_places_are_on_the_map() -> void:
	var map := DataFile.load_dict("res://data/monde/carte.json")
	for id in PLACES + ROOMS:
		assert_eq(str(map.lieux.get(id, "")), "hautes_terres", id)


func test_every_place_is_dressed() -> void:
	for id in PLACES + ROOMS:
		var place := await _place(id)
		var data := place.layout.data
		assert_eq(place.get_node("Salle/Objets").get_child_count(), data.get("props", []).size(),
			"%s : un objet par ligne" % id)
		assert_eq(place.get_node("Salle/Batisses").get_child_count(), data.get("batisses", []).size(),
			"%s : une bâtisse par ligne" % id)
		place.free()


## Une route qui récompense : une seule principale, au moins un détour qui finit sur une trouvaille.
func test_every_route_is_traced_and_pays() -> void:
	for id in PLACES:
		var layout := RoomLayout.load_place(id)
		assert_not_null(layout.trail, id)
		assert_eq(layout.validate(), [] as Array[String], id)
		assert_eq(Finds.validate(layout.data), [] as Array[String], id)
		var roles := []
		for v in layout.trail.voies:
			roles.append(v.role)
		assert_eq(roles.count("principale"), 1, "%s : une principale" % id)
		assert_true(roles.has("cul_de_sac") or roles.has("belvedere"), "%s : un détour" % id)
		assert_false(layout.data.get("trouvailles", []).is_empty(), "%s : une trouvaille" % id)


func test_fight_clearings_are_flat_and_clear() -> void:
	for id: String in FIGHT_CLEARINGS:
		var layout := RoomLayout.load_place(id)
		var centres := {}
		for c: Dictionary in layout.data.trace.clairieres:
			centres[c.id] = PlaceChecks.xz(c.centre)
		var place := await _place(id)
		var shapes := PlaceChecks.solid_shapes(place)
		for clearing: String in FIGHT_CLEARINGS[id]:
			assert_true(centres.has(clearing), "%s : palier %s" % [id, clearing])
			var centre: Vector2 = centres.get(clearing, Vector2.ZERO)
			assert_true(layout.trail.flat(centre, 4.0), "%s, %s : en pente" % [id, clearing])
			for slot in PlaceChecks.BATTLE_SLOTS:
				var at := centre + slot
				assert_true(layout.trail.walkable(at, 0.3), "%s, %s : place %s hors du tracé" % [id, clearing, at])
				for shape in shapes:
					assert_false(PlaceChecks.overlaps(shape, at, PlaceChecks.FIGHTER_RADIUS),
						"%s, %s : %s sur la place %s" % [id, clearing, shape.get_parent().name, at])
		place.free()


func test_places_fit_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for id in PLACES + ROOMS:
		var state := GameState.new()
		state.place = id
		var place := Place.create(state)
		add_child_autofree(place)
		for tier in Graphics.tiers.order:
			Graphics.apply(tier)
			Graphics.apply_to_scene(place)
			var stats := SceneStats.collect(place)
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s, %s : %s" % [id, tier, stats])
		place.free()


## La tour de Mvondo est un intérieur (pas d'état de climat) ; le haut de la tour du Feu-signal est
## en plein air ; Mbéhla est un village de pierre (un feu proche y annule la Nuit glacée).
func test_rooms_climate() -> void:
	assert_false(bool(RoomLayout.load_place("tour_mvondo").data.get("plein_air", false)))
	assert_true(bool(RoomLayout.load_place("tour_feu_signal").data.get("plein_air", false)))
	assert_eq(str(RoomLayout.load_place("mbehla").data.climat.lieu), "villages_de_pierre")


## Les deux chemins du fort (la porte, la falaise) mènent tous deux au pied de la tour.
func test_fort_has_two_ways_to_the_tower() -> void:
	var layout := RoomLayout.load_place("fort_col")
	var roles := {}
	for v in layout.trail.voies:
		roles[v.id] = v.role
	assert_eq(roles.get("porte", ""), "principale")
	assert_eq(roles.get("falaise", ""), "raccourci")
	var foot := Vector2.ZERO
	for c: Dictionary in layout.data.trace.clairieres:
		if c.id == "pied_tour":
			foot = PlaceChecks.xz(c.centre)
	for v: Dictionary in layout.data.trace.voies:
		if v.id in ["porte", "falaise"]:
			var last: Array = v.points[-1] if v.id == "falaise" else v.points[-2]
			assert_lt(Vector2(last[0], last[1]).distance_to(foot), 4.0, v.id)
