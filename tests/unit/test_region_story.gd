extends GutTest
## Le chapitre 5 joué dans la région : voyages redirigés, marche sans écran noir, énergie des machines.

const IN_REGION := {"region.savanes": true}


func _trip(place: String, at: Array, moment := "jour") -> Dictionary:
	return {"lieu": place, "position": at, "moment": moment}


func test_a_game_begun_before_keeps_its_places() -> void:
	var step := _trip("kelenga", [0.0, 4.5])
	assert_eq(RegionStory.redirect(step, {}), step)


func test_travels_lead_to_the_matching_spot() -> void:
	var gate := RegionStory.redirect(_trip("abords_grenier", [0.0, -9.6]), IN_REGION)
	var caves := RegionStory.redirect(_trip("abords_grenier", [-8.6, -9.0]), IN_REGION)
	assert_eq(str(gate.lieu), "savanes_region")
	assert_eq(Vector2(gate.position[0], gate.position[1]), Vector2(0, -96))
	assert_eq(Vector2(caves.position[0], caves.position[1]), Vector2(-33.5, -112))


func test_other_places_are_untouched() -> void:
	var step := _trip("grand_grenier", [3.0, 11.5])
	assert_eq(RegionStory.redirect(step, IN_REGION), step)


func test_same_hour_in_the_region_is_walked() -> void:
	var step := _trip("kelenga", [0.0, 4.5])
	assert_true(RegionStory.redirect(step, IN_REGION, "savanes_region", "jour").a_pied)
	assert_false(RegionStory.redirect(step, IN_REGION, "savanes_region", "soir").a_pied, "l'heure change")
	assert_false(RegionStory.redirect(step, IN_REGION, "toit_tour", "jour").a_pied, "autre lieu")


func test_the_oath_is_sworn_by_night() -> void:
	var trip := RegionStory.redirect(_trip("kelenga", [0.0, 4.5]), IN_REGION, "toit_tour", "nuit")
	assert_eq(str(trip.moment), "nuit", "le retour des cristaux se voit dans le noir")


func test_an_interrupted_scene_resumes_in_the_region() -> void:
	assert_true(RegionStory.stands_for("savanes_region", "camp_deserteurs"))
	assert_true(RegionStory.stands_for("kelenga", "kelenga"))
	assert_false(RegionStory.stands_for("kelenga", "camp_deserteurs"))
	assert_false(RegionStory.stands_for("savanes_region", "salle_du_trone"))


func test_machines_die_with_the_tribute_and_wake_after_the_tower() -> void:
	var story := RegionStory.of("savanes_region")
	assert_eq(RegionStory.energy(story, {}), 1.0, "départ d'essai")
	assert_lt(RegionStory.energy(story, {"ch5.etape": "kelenga"}), 0.3)
	assert_eq(RegionStory.energy(story, {"ch5.etape": "serment", "recit.ch5_11_massamba": true}), 1.0)


func test_a_new_chapter_five_enters_the_region_but_an_old_save_is_not_migrated() -> void:
	var flags := {"chapitre4.fini": true}
	var runner := StoryRunner.new(StoryCatalog.shared().scene("ch5_00_raccord"), flags)
	var step := runner.start()
	for i in 20:
		if step.has("lieu"):
			assert_eq(str(RegionStory.redirect(step, flags).lieu), "savanes_region")
			var old := {"ch5.etape": "piste", "ch5.pas": 4}
			assert_eq(str(RegionStory.redirect(_trip("kelenga", [0, 4.5]), old).lieu), "kelenga")
			return
		step = runner.advance()
	fail_test("le raccord n'atteint pas les Savanes")


## Trouvé par le bot : après Bakary, la même heure faisait croire à une marche, et le serment ne venait jamais.
func test_the_forest_oath_follows_the_burnt_edge_at_once() -> void:
	var there := {"region.foret": true}
	assert_false(RegionStory.redirect(_trip("ekok", [0.0, 4.5], "soir"), there, "foret_region", "soir").a_pied)
	assert_true(RegionStory.redirect(_trip("ekok", [0.0, 17.0], "soir"), there, "foret_region", "soir").a_pied)


func test_the_sap_fades_until_the_spring_is_freed() -> void:
	var story := RegionStory.of("foret_region")
	assert_eq(RegionStory.energy(story, {}), 1.0, "départ d'essai")
	assert_lt(RegionStory.energy(story, {"ch8.etape": "ekok"}), 0.3)
	assert_eq(RegionStory.energy(story, {"ch8.etape": "montee", "ch8.source": "liberee"}), 1.0)


func test_the_prologue_enters_the_new_monts_without_migrating_older_saves() -> void:
	var flags := {}
	var runner := StoryRunner.new(StoryCatalog.shared().scene("prologue_09"), flags)
	var step := runner.start()
	for i in 40:
		if step.has("lieu"):
			var trip := RegionStory.redirect(step, flags)
			assert_eq(str(trip.lieu), "monts_region")
			assert_eq(Vector2(trip.position[0], trip.position[1]), Vector2(0, 141))
			assert_true(flags["prologue.fini"])
			assert_eq(str(flags["ch1.etape"]), "montee")
			var legacy := {"prologue.fini": true, "ch1.etape": "foret"}
			assert_eq(str(RegionStory.redirect(_trip("ecole_monts", [0, 8]), legacy).lieu), "ecole_monts")
			return
		step = runner.advance()
	fail_test("la fin du prologue n'atteint pas les Monts")


func test_seven_years_force_a_fade_even_when_the_morning_is_unchanged() -> void:
	var step: Dictionary = StoryCatalog.shared().scene("ch1_07_saut").steps.back()
	var flags := {"region.monts": true, "chapitre1.fini": true, "ch2.etape": "retour"}
	var trip := RegionStory.redirect(step, flags, "monts_region", "matin")
	assert_false(trip.a_pied, "l'ellipse reconstruit le héros adulte et l'arrivée sur le sentier")
	assert_eq(str(trip.lieu), "monts_region")
	assert_eq(Vector2(trip.position[0], trip.position[1]), Vector2(0, 141))
