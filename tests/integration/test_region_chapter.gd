extends GutTest
## Le chapitre 5 posé sur le relief : chaque scène, combat et trouvaille se tient au sec, sur du plat.

const REGION := "savanes_region"
var layout: RoomLayout


func before_all() -> void:
	layout = RoomLayout.load_place(REGION)


## Écart de hauteur (m) autour de [param at], sur [param radius] mètres.
func _drop(at: Vector2, radius: float) -> float:
	var low := INF
	var high := -INF
	for k in 8:
		var p := at + Vector2.from_angle(k * TAU / 8.0) * radius
		var y := layout.ground_y(p.x, p.y)
		low = minf(low, y)
		high = maxf(high, y)
	return high - low


func test_every_scene_of_the_chapter_has_its_spot() -> void:
	for trigger: Dictionary in StoryCatalog.triggers(REGION):
		var at := Vector2(trigger.position[0], trigger.position[1])
		assert_true(FileAccess.file_exists("res://data/recit/scenes/%s.json" % trigger.recit), str(trigger.id))
		assert_lt(_drop(at, 0.8), 1.2, "%s est sur une pente" % trigger.id)


func test_fights_stand_on_flat_ground() -> void:
	for fight: Dictionary in DataFile.load_dict("res://data/battle/placements/%s.json" % REGION).rencontres:
		var c: Array = fight.terrain.centre
		assert_lt(_drop(Vector2(c[0], c[1]), 4.0), 1.0, str(fight.id))


func test_finds_are_apart_and_reachable() -> void:
	var finds: Array = layout.data.trouvailles
	assert_gt(finds.size(), 11)
	for find: Dictionary in finds:
		assert_lt(_drop(Vector2(find.position[0], find.position[1]), 0.6), 1.1, str(find.id))


func test_both_orders_are_open_after_the_fire() -> void:
	var flags := {"ch5.etape": "piste", "ch5.pas": 4, "recit.ch5_03_feu": true}
	var open: Array[String] = []
	for trigger: Dictionary in StoryCatalog.triggers(REGION):
		if StoryScene.holds(str(trigger.get("si", "")), flags):
			open.append(str(trigger.id))
	assert_has(open, "traces", "l'est")
	assert_has(open, "falaises", "l'ouest")


func _region_place(flags: Dictionary) -> Place:
	var state := Boot.debug_state("chapitre5_region")
	state.flags.merge(flags, true)
	var place := Place.create(state)
	add_child_autofree(place)
	return place


func test_steps_follow_the_ground_and_the_bridge() -> void:
	var place := _region_place({})
	assert_eq(place.score.step_sound(Vector3(75.5, 0, 0)), "pas_bois", "le pont")
	assert_eq(place.score.step_sound(Vector3(0, 0, 141)), "pas_terre", "le chemin du col")


func test_layers_rise_in_the_village_and_near_a_threat() -> void:
	var place := _region_place({})
	var field := place.get_node("Rencontres") as EncounterField
	var layers: Array = place.score.story.couches
	place.player.global_position = Vector3(2, 3, 10)
	assert_eq(place.score.target_of(layers[0], field), 1.0, "le village")
	assert_eq(place.score.target_of(layers[1], field), 0.0, "aucun ennemi près")
	place.player.global_position = Vector3(20, 10, 82)
	assert_gt(place.score.target_of(layers[1], field), 0.8, "les hyènes")
	assert_eq(place.score.target_of(layers[2], field), 0.0, "les cristaux ne sont pas revenus")


func test_guards_follow_the_story_without_leaving() -> void:
	var place := _region_place({})
	var field := place.get_node("Rencontres") as EncounterField
	var ids := func() -> Array: return field.guards.map(func(g: Dictionary) -> String: return str(g.id))
	assert_does_not_have(ids.call(), "champ_lance")
	place.state.flags.merge({"ch5.etape": "piste", "ch5.pas": 4}, true)
	for i in 8:
		field.follow_story(Vector2(0, 8))
	assert_has(ids.call(), "champ_lance")
	assert_has(ids.call(), "hyenes_piste")
	assert_does_not_have(ids.call(), "hyenes_col", "les hyènes du matin sont parties")


func test_light_comes_back_as_a_wave() -> void:
	var place := _region_place({"ch5.etape": "serment", "ch5.pas": 11, "recit.ch5_11_massamba": true})
	var energy := place.get_node("Energie") as RegionEnergy
	assert_gte(energy.wave, 0.0, "la vague part")
	assert_true(place.state.flags["region.savanes.rallume"])
	energy._process(20.0)
	assert_lt(energy.wave, 0.0)
	assert_eq(KitWind.energy, 1.0)


func test_the_dark_village_does_not_darken_other_places() -> void:
	var place := _region_place({"ch5.etape": "kelenga"})
	assert_lt(KitWind.energy, 0.3)
	remove_child(place)
	assert_eq(KitWind.energy, 1.0)
	add_child(place)
