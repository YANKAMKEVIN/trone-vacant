extends GutTest
## Lieux tracés (`docs/tech/traces.md`) : tracé valide, tout ce qui sert au jeu (départ,
## déclencheurs, personnages, trouvailles, chemin du bot, places des combattants) sur le
## praticable, terrains de combat sur des paliers, Kamé retenu par les bords, posé sur le sol, et
## trouvailles qui se prennent.

const PLACES: Array[String] = ["sentier_brumes", "foret_brumes", "foret_fleuve", "cretes", "forge_sommet",
	"passe_basse"]
## Marge autour d'un point de passage : le corps de Kamé (0,25 m) et un peu d'air.
const CLEARANCE: float = 0.35
const BOT_FILES: Array[String] = ["res://data/bot/chapitre1.json", "res://data/bot/prologue.json"]
## Places des combattants autour du centre d'un terrain (comme test_chapitre1).
const BATTLE_SLOTS: Array[Vector2] = [Vector2(-2.1, 1.2), Vector2(-3.0, -0.2), Vector2(-3.9, -1.6),
	Vector2(2.1, 1.4), Vector2(3.0, 0.0), Vector2(3.9, -1.4), Vector2(3.7, -0.4), Vector2(4.6, -1.8)]


func _layout(id: String) -> RoomLayout:
	return RoomLayout.load_place(id)


func test_every_trail_is_valid() -> void:
	for id in PLACES:
		var layout := _layout(id)
		assert_not_null(layout.trail, "%s a un tracé" % id)
		assert_eq(layout.validate(), [] as Array[String], id)
		assert_eq(Finds.validate(layout.data), [] as Array[String], id)


func test_story_points_are_on_the_way() -> void:
	for id in PLACES:
		var trail := _layout(id).trail
		for trigger in StoryCatalog.triggers(id):
			assert_true(trail.walkable(_xz(trigger.position), CLEARANCE),
				"%s : déclencheur %s hors du tracé" % [id, trigger.get("id", "?")])
		for actor in StoryCatalog.actors(id):
			assert_true(trail.walkable(_xz(actor.position), CLEARANCE),
				"%s : personnage %s hors du tracé" % [id, actor.get("id", "?")])
		for find: Dictionary in _layout(id).data.get("trouvailles", []):
			assert_true(trail.walkable(_xz(find.position), 0.2), "%s : trouvaille %s" % [id, find.id])
		for point: Dictionary in _layout(id).data.get("recolte", []):
			assert_true(trail.walkable(_xz(point.position), CLEARANCE), "%s : récolte %s" % [id, point.id])


func test_bot_paths_stay_on_the_way() -> void:
	for file in BOT_FILES:
		for step: Dictionary in DataFile.load_dict(file).get("etapes", []):
			var id := str(step.get("place", ""))
			if not id in PLACES:
				continue
			var trail := _layout(id).trail
			# Sans bornes, les murs du lieu seuls retiennent Kamé : le bot peut couper.
			if not trail.bornes:
				continue
			var points: Array[Vector2] = []
			for waypoint: Variant in step.get("waypoints", []):
				points.append(_xz(waypoint.position if waypoint is Dictionary else waypoint))
			for i in points.size():
				assert_true(trail.walkable(points[i], CLEARANCE), "%s : point %s" % [id, points[i]])
				if i > 0:
					assert_true(trail.segment_walkable(points[i - 1], points[i], 0.25),
						"%s : %s → %s sort du tracé" % [id, points[i - 1], points[i]])


func test_battle_grounds_are_flat_clearings() -> void:
	for id in PLACES:
		var path := "res://data/battle/placements/%s.json" % id
		if not FileAccess.file_exists(path):
			continue
		var trail := _layout(id).trail
		for encounter: Dictionary in DataFile.load_dict(path).get("rencontres", []):
			var centre := _xz(encounter.terrain.centre)
			var yaw := deg_to_rad(float(encounter.terrain.get("yaw_deg", 0.0)))
			assert_true(trail.flat(centre, 4.0), "%s, %s : terrain en pente" % [id, encounter.id])
			for slot in BATTLE_SLOTS:
				var at := centre + slot.rotated(-yaw)
				assert_true(trail.walkable(at, 0.3), "%s, %s : place %s hors du tracé" % [id,
					encounter.id, at])


func test_kame_stands_on_the_ground_and_borders_hold() -> void:
	for id in ["sentier_brumes", "foret_brumes"]:
		var layout := _layout(id)
		var state := GameState.new()
		state.place = id
		state.flags = {"prologue.fini": true, "ch1.etape": "fin"}
		# Au milieu du sentier, à mi-hauteur : Kamé arrive posé sur le sol.
		var probe := layout.trail.voies[0].samples[int(layout.trail.voies[0].samples.size() / 2)] as Vector3
		state.position = Vector3(probe.x, 0.0, probe.z)
		var place := Place.create(state)
		add_child_autofree(place)
		await wait_physics_frames(10)
		var feet := place.player.global_position
		assert_almost_eq(feet.y, layout.ground_y(feet.x, feet.z), 0.15, "%s : Kamé sur le sol" % id)
		# Il marche droit vers l'extérieur pendant 3 s : le bord le retient.
		var outward := Vector2(probe.x, probe.z).normalized()
		if outward == Vector2.ZERO:
			outward = Vector2.RIGHT
		place.player.camera_yaw = 0.0
		place.player.forced_input = Vector2(outward.x, -outward.y)
		await wait_physics_frames(180)
		var at := Vector2(place.player.global_position.x, place.player.global_position.z)
		assert_true(layout.trail.walkable(at, 0.0), "%s : Kamé est resté sur le tracé (%s)" % [id, at])
		place.free()


func test_a_find_is_taken_once_and_saved_as_a_flag() -> void:
	var state := GameState.new()
	state.place = "sentier_brumes"
	state.flags = {"prologue.fini": true, "ch1.etape": "fin"}
	state.position = Vector3(15.6, 0.0, 5.4)
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(4)
	place.player.set_facing(0.0)
	await wait_physics_frames(2)
	assert_eq(place.story.offered_id(), "trouvaille_eboulis")
	var before := state.party.count("baume")
	assert_true(place.story.act())
	assert_eq(state.party.count("baume"), before + 2)
	assert_true(state.flags.get(Finds.flag("sentier_brumes", "eboulis"), false))
	await wait_physics_frames(2)
	assert_ne(place.story.offered_id(), "trouvaille_eboulis", "la jarre est vide")


func test_grass_lowers_the_watch() -> void:
	var state := GameState.new()
	state.place = "foret_brumes"
	state.flags = {"prologue.fini": true, "ch1.etape": "fin"}
	var patch: Dictionary = _layout("foret_brumes").trail.herbes[0]
	state.position = Vector3(patch.centre.x, 0.0, patch.centre.y)
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(4)
	assert_has(place.ground.zones, ZoneMap.GRASS_ZONE)
	assert_lt(place.watch_range(6.0), 3.0, "on voit Kamé de moins loin dans les hautes herbes")


func _xz(at: Array) -> Vector2:
	return Vector2(float(at[0]), float(at[1]))
