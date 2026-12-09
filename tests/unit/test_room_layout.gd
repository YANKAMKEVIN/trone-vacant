extends GutTest
## La salle du trône du socle et le chemin du bot sont cohérents.

const PLAYER_RADIUS := 0.32


func test_throne_room_is_valid() -> void:
	var layout := RoomLayout.load_place("salle_du_trone")
	assert_eq(layout.validate(), [] as Array[String])
	assert_eq(layout.columns.size(), 8)


func test_bot_path_avoids_columns() -> void:
	var layout := RoomLayout.load_place("salle_du_trone")
	var route := BotRoute.load_route("salle_du_trone")
	var from := Vector2(layout.spawn.x, layout.spawn.z)
	for point in route.waypoints:
		assert_true(layout.inside(point, PLAYER_RADIUS), "%s dans la salle" % point)
		assert_true(layout.segment_clear(from, point, PLAYER_RADIUS), "%s → %s libre" % [from, point])
		from = point


func test_validate_reports_problems() -> void:
	var layout := RoomLayout.from_data({"size": {"width": 4, "height": 3, "depth": 4},
		"spawn": {"position": [9, 0, 0]}, "columns": {"radius": 0.5, "positions": [[9, 9]]}})
	var problems := layout.validate()
	assert_has(problems, "id absent")
	assert_has(problems, "départ hors de la salle")
	assert_eq(problems.size(), 3)


func test_hits_column() -> void:
	var layout := RoomLayout.load_place("salle_du_trone")
	assert_true(layout.hits_column(Vector2(-5.0, -0.5), 0.1))
	assert_false(layout.hits_column(Vector2(0, 2.0), PLAYER_RADIUS))


func test_lighting_variant_replaces_keys() -> void:
	var base := RoomLayout.load_place("appartements_aube")
	var night := RoomLayout.load_place("appartements_aube", "nuit")
	assert_eq(base.lighting, "")
	assert_eq(night.lighting, "nuit")
	assert_ne(str(night.data.get("contexte")), str(base.data.get("contexte")))
	assert_eq(RoomLayout.load_place("appartements_aube", "inconnu").lighting, "", "variante inconnue : le lieu tel quel")


func test_prologue_places_are_valid() -> void:
	for place_id in ["appartements_aube", "grande_cour", "couloir_servantes", "jardins_fleuve",
			"foret_fleuve", "portes_veilleuses"]:
		var layout := RoomLayout.load_place(place_id)
		assert_eq(layout.validate(), [] as Array[String], place_id)
		assert_false(str(layout.data.get("nom", "")).is_empty(), "%s a un nom" % place_id)
