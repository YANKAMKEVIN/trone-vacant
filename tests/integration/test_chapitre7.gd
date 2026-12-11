extends GutTest
## Le chapitre 7 (dossier 07, les Collines de Fer) : ses huit lieux se chargent sous le climat des
## Collines de Fer, sont habillés, ne posent rien de solide sur un point de passage (portes,
## arrivées, trouvailles, départ) ni sur une place de combat, et tiennent le budget de chaque niveau
## graphique. Les portes relient les lieux dans les deux sens.

const PLACES: Array[String] = ["piste_scories", "sombe", "mines_pente", "mine_profonde",
	"crete_paratonnerres", "grand_fourneau", "coeur_fourneau", "chambre_foudre"]
const TRACED: Array[String] = ["piste_scories", "mines_pente", "crete_paratonnerres"]
const INDOOR: Array[String] = ["mine_profonde", "coeur_fourneau", "chambre_foudre"]
const BOT_PATH: String = "res://data/bot/chapitre7.json"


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


func test_places_are_in_the_iron_hills_climate() -> void:
	for id in PLACES:
		var place := await _place(id)
		assert_eq(str(place.climate.get("region", "")), "collines_de_fer", id)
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
			if str(trigger.get("verbe", "")) != "OUVRIR":
				continue  # les scènes de l'histoire, pas des portes
			var steps: Array = DataFile.load_dict(StoryCatalog.scene_path(str(trigger.recit))).get("etapes", [])
			assert_false(steps.is_empty(), "%s : la porte %s mène quelque part" % [id, trigger.id])
			for step: Dictionary in steps:
				var to := str(step.get("lieu", ""))
				assert_has(PLACES, to, "%s, %s" % [id, trigger.id])
				links["%s>%s" % [id, to]] = true
	for link: String in links:
		var ends := link.split(">")
		assert_true(links.has("%s>%s" % [ends[1], ends[0]]), "%s : pas de retour" % link)
	assert_true(links.has("piste_scories>sombe"))
	assert_true(links.has("sombe>crete_paratonnerres"))
	assert_true(links.has("coeur_fourneau>chambre_foudre"))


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


func test_debug_start_opens_the_chapter_on_the_slag_track() -> void:
	var start := DataFile.load_dict("res://data/debug_start/chapitre7.json")
	assert_eq(str(start.place), "piste_scories")
	assert_eq(str(start.flags.heros), "kame")
	var party := PartyState.from_dict(start.party)
	assert_eq(PartyProgress.new().level(party, "kame"), 20, "fin du chapitre 5 (niveaux_vises « 5 »)")
	assert_true(party.active.has("nafi"), "Nafi suit Kamé depuis le chapitre 5")


## Les galeries et la forge ancienne sont fermées ; le reste est en plein air (l'Orage du soir).
func test_mines_and_forge_are_indoors() -> void:
	for id in PLACES:
		assert_eq(bool(RoomLayout.load_place(id).data.get("plein_air", false)), not id in INDOOR, id)


## Le gibet se dresse au milieu de la place de Sombe, et la passerelle de Bilé domine la chambre.
func test_gallows_and_walkway_stand() -> void:
	var ids := []
	for b: Dictionary in RoomLayout.load_place("sombe").data.batisses:
		ids.append(b.id)
	assert_has(ids, "gibet_traverse")
	var walkway := false
	for b: Dictionary in RoomLayout.load_place("chambre_foudre").data.batisses:
		walkway = walkway or (b.id == "passerelle" and float(b.position[1]) > 1.0)
	assert_true(walkway)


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
