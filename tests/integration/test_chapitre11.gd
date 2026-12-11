extends GutTest
## Le chapitre 11 (dossier 11, le piège et les retrouvailles), lot 1 : ses trois lieux (la rive
## est de Kamé, la rive ouest de Sika, le Gué des Deux Rives) se chargent sous le climat du gué,
## sont sur la carte, habillés, ont un tracé valide et des paliers de combat plats et dégagés ;
## leurs portes mènent l'une à l'autre ; le départ direct pose les deux équipes au niveau 38.

const PLACES: Array[String] = ["rive_est", "rive_ouest", "gue_deux_rives"]
const FIGHT_CLEARINGS: Dictionary = {
	"rive_est": ["berge", "marais"],
	"rive_ouest": ["replat"],
	"gue_deux_rives": ["gue", "camp"],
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


func test_places_are_at_the_ford() -> void:
	var map := DataFile.load_dict("res://data/monde/carte.json")
	for id in PLACES:
		var place := await _place(id)
		assert_eq(str(place.climate.get("region", "")), "gue_et_camp", id)
		assert_eq(str(map.lieux.get(id, "")), "gue_et_camp", id)
		var data := place.layout.data
		assert_eq(place.get_node("Salle/Objets").get_child_count(), data.get("props", []).size(),
			"%s : un objet par ligne" % id)
		place.free()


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


func test_fights_sit_on_their_clearings() -> void:
	for id: String in FIGHT_CLEARINGS:
		var layout := RoomLayout.load_place(id)
		var centres := []
		for c: Dictionary in layout.data.trace.clairieres:
			centres.append(PlaceChecks.xz(c.centre))
		var placements := DataFile.load_dict("res://data/battle/placements/%s.json" % id)
		for r: Dictionary in placements.rencontres:
			var at := PlaceChecks.xz(r.terrain.centre)
			assert_true(centres.any(func(c: Vector2) -> bool: return c.distance_to(at) < 0.5),
				"%s : %s sur un palier" % [id, r.id])


func test_doors_link_the_three_places() -> void:
	var links := {}
	for id in PLACES:
		var triggers := DataFile.load_dict("res://data/recit/declencheurs/%s.json" % id)
		for t: Dictionary in triggers.declencheurs:
			if str(t.get("verbe", "")) != "OUVRIR":
				continue
			var scene := DataFile.load_dict("res://data/recit/scenes/%s.json" % t.recit)
			var to := str(scene.etapes[-1].get("lieu", ""))
			assert_true(to in PLACES, "%s → %s" % [id, to])
			links["%s>%s" % [id, to]] = true
			var spot := PlaceChecks.xz(scene.etapes[-1].position)
			assert_true(RoomLayout.load_place(to).trail.walkable(spot, 0.3), "%s : arrivée hors du tracé" % t.recit)
	for pair in ["rive_est>gue_deux_rives", "rive_ouest>gue_deux_rives", "gue_deux_rives>rive_est",
			"gue_deux_rives>rive_ouest"]:
		assert_true(links.has(pair), pair)


func test_places_fit_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for id in PLACES:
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


## Les passages (portes, trouvailles, récolte, départ) sont hors des collisions.
func test_passage_points_are_reachable() -> void:
	for id in PLACES:
		var place := await _place(id)
		var shapes := PlaceChecks.solid_shapes(place)
		for at in PlaceChecks.passage_points(id):
			for shape in shapes:
				assert_false(PlaceChecks.overlaps(shape, at, 0.3), "%s : %s sous %s" % [id, at, shape.get_parent().name])
		place.free()


func test_debug_start_sets_both_teams_at_level_thirty_eight() -> void:
	var state := Boot.debug_state("chapitre11")
	assert_eq(state.place, "rive_est")
	assert_eq(str(state.flags.get("heros", "")), "kame")
	assert_eq(str(state.flags.get("ch11.etape", "")), "rive_est")
	assert_true(bool(state.flags.get("chapitre10.fini", false)))
	assert_eq(state.party.chief, "kame")
	assert_eq(Progression.shared().level_of(int(state.party.members.kame.xp)), 38)
	assert_true(state.parties.has("sika"), "l'équipe de Sika attend son tour")
	var sika: Dictionary = state.parties.sika
	assert_eq(sika.actifs, ["sika", "ndeye", "coumba", "yande"])
	var progression := DataFile.load_dict("res://data/progression/progression.json")
	assert_eq(int(progression.niveaux_vises.get("11", 0)), 42)
