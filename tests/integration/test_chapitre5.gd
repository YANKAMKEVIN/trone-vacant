extends GutTest
## Le chapitre 5 (dossier 05, les Hautes Savanes) : ses huit lieux se chargent sous le climat des
## Hautes Savanes, sont habillés, ne posent rien de solide sur un point de passage (portes,
## arrivées, trouvailles, départ) ni sur une place de combat, et tiennent le budget de chaque niveau
## graphique. Les portes relient les lieux dans les deux sens.

const PLACES: Array[String] = ["col_des_vents", "kelenga", "piste_termitieres", "camp_deserteurs",
	"falaises_vent", "abords_grenier", "grand_grenier", "toit_tour"]
const TRACED: Array[String] = ["col_des_vents", "piste_termitieres", "falaises_vent"]
const BOT_PATH: String = "res://data/bot/chapitre5_justice.json"


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String, flags: Dictionary = {}) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = RoomLayout.load_place(place_id).spawn
	state.flags = flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


## Les arrivées des portes qui mènent dans [param place_id] (là où Kamé apparaît).
func _arrivals(place_id: String) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for id in PLACES:
		for trigger in StoryCatalog.triggers(id):
			for step: Dictionary in DataFile.load_dict(StoryCatalog.scene_path(str(trigger.recit))).get("etapes", []):
				if str(step.get("lieu", "")) == place_id:
					points.append(PlaceChecks.xz(step.position))
	return points


func test_places_are_in_the_savanna_climate() -> void:
	for id in PLACES:
		var place := await _place(id)
		assert_eq(str(place.climate.get("region", "")), "hautes_savanes", id)
		place.free()


func test_every_place_is_dressed() -> void:
	for id in PLACES:
		var place := await _place(id)
		var data := place.layout.data
		assert_eq(place.get_node("Salle/Objets").get_child_count(), data.get("props", []).size(),
			"%s : un objet par ligne" % id)
		assert_eq(place.get_node("Salle/Batisses").get_child_count(), data.get("batisses", []).size(),
			"%s : une bâtisse par ligne" % id)
		place.free()


func test_outdoor_routes_are_traced() -> void:
	for id in TRACED:
		var layout := RoomLayout.load_place(id)
		assert_not_null(layout.trail, id)
		assert_eq(layout.validate(), [] as Array[String], id)
		assert_eq(Finds.validate(layout.data), [] as Array[String], id)
		var roles := []
		for v in layout.trail.voies:
			roles.append(v.role)
		assert_has(roles, "principale", id)
		assert_has(roles, "cul_de_sac", "%s : une fausse route qui paie" % id)


## Chaque porte mène à un lieu du chapitre, et ce lieu a une porte qui ramène.
func test_doors_go_both_ways() -> void:
	var links := {}
	for id in PLACES:
		for trigger in StoryCatalog.triggers(id):
			if not str(trigger.recit).begins_with("ch5_porte_"):
				continue
			var steps: Array = DataFile.load_dict(StoryCatalog.scene_path(str(trigger.recit))).get("etapes", [])
			assert_false(steps.is_empty(), "%s : la porte %s mène quelque part" % [id, trigger.id])
			for step: Dictionary in steps:
				var to := str(step.get("lieu", ""))
				assert_has(PLACES, to, "%s, %s" % [id, trigger.id])
				links["%s>%s" % [id, to]] = true
	for link: String in links:
		var ends := link.split(">")
		assert_true(links.has("%s>%s" % [ends[1], ends[0]]), "%s : pas de retour" % link)
	assert_true(links.has("col_des_vents>kelenga"))
	assert_true(links.has("grand_grenier>toit_tour"))


func test_nothing_solid_on_a_passage_point() -> void:
	for id in PLACES:
		var place := await _place(id)
		var points := PlaceChecks.passage_points(id, BOT_PATH)
		points.append_array(_arrivals(id))
		for shape in PlaceChecks.solid_shapes(place):
			for point in points:
				assert_false(PlaceChecks.overlaps(shape, point, PlaceChecks.CLEARANCE),
					"%s : %s sur le point %s" % [id, shape.get_parent().name, point])
		place.free()


func test_battle_slots_are_clear() -> void:
	var checked := 0
	for id in PLACES:
		var slots := PlaceChecks.battle_slots(id)
		if slots.is_empty():
			continue
		var place := await _place(id)
		for shape in PlaceChecks.solid_shapes(place):
			for slot in slots:
				assert_false(PlaceChecks.overlaps(shape, slot.point, PlaceChecks.FIGHTER_RADIUS),
					"%s, %s : %s sur la place %s" % [id, slot.rencontre, shape.get_parent().name, slot.point])
		checked += slots.size()
		place.free()
	if checked == 0:
		pass_test("aucun terrain de combat posé pour l'instant")


func test_debug_start_opens_the_chapter_at_the_pass() -> void:
	var start := DataFile.load_dict("res://data/debug_start/chapitre5.json")
	assert_eq(str(start.place), "col_des_vents")
	assert_eq(str(start.flags.heros), "kame")


func test_places_fit_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for id in PLACES:
		for tier in Graphics.tiers.order:
			# Le niveau choisit la finesse des modèles à la construction ([ModelVariants]) : un lieu par niveau.
			Graphics.apply(tier)
			var state := GameState.new()
			state.place = id
			var place := Place.create(state)
			add_child_autofree(place)
			Graphics.apply_to_scene(place)
			var stats := SceneStats.collect(place)
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s, %s : %s" % [id, tier, stats])
			place.free()
