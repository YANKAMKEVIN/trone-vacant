extends GutTest
## Conditions d'un lieu à un moment : prévisibles, un seul état, aucun en intérieur, un lieu qui
## remplace l'état de sa province, des drapeaux de l'histoire qui l'allument ou le retirent.

var cat: ClimateCatalog


func before_all() -> void:
	cat = ClimateCatalog.shared()


func _state(region: String, place: String, moment: String, chapter: int,
		flags: Dictionary = {}) -> String:
	return String(ClimateResolver.resolve(cat, region, place, moment, chapter, flags)["etat"])


func test_clock_waits_to_the_next_moment_and_loops() -> void:
	var clock := ClimateClock.new(cat.moments, "soir")
	assert_eq(clock.wait(), "nuit")
	assert_eq(clock.wait(), "matin", "la nuit revient au matin")
	assert_eq(clock.wait_until("soir"), 2)
	assert_eq(clock.wait_until("soir"), 0, "déjà le soir")
	assert_false(clock.set_moment("minuit"), "moment inconnu refusé")
	assert_eq(clock.current, "soir")


func test_mist_lakes_mist_morning_and_evening_only() -> void:
	assert_eq(_state("lacs_de_brume", "rizieres", "matin", 6), "brume")
	assert_eq(_state("lacs_de_brume", "rizieres", "soir", 6), "brume")
	assert_eq(_state("lacs_de_brume", "rizieres", "jour", 6), "", "midi rouvre la vue")
	assert_eq(_state("lacs_de_brume", "rizieres", "jour", 6, {"lacs.puits_rallumes": true}),
		"brume", "les puits rallumés soufflent la brume")


func test_mountains_cold_all_day_as_a_child_only_at_night_grown_up() -> void:
	for m in cat.moments:
		assert_eq(_state("monts_voiles", "sentier_des_brumes", m, 1), "froid", m)
	assert_eq(_state("monts_voiles", "sentier_des_brumes", "jour", 2), "")
	assert_eq(_state("monts_voiles", "sentier_des_brumes", "nuit", 2), "froid")
	assert_eq(_state("monts_voiles", "cretes", "nuit", 2), "vent_cretes",
		"le lieu remplace l'état de la province, jamais les deux")


func test_kossa_marsh_until_the_dyke_is_repaired() -> void:
	assert_eq(_state("source", "kossa", "jour", 4), "marais")
	assert_eq(_state("source", "kossa", "jour", 4, {"kossa.digue_reparee": true}), "")
	assert_eq(_state("source", "cour", "jour", 3), "source")


func test_no_state_indoors() -> void:
	var c := ClimateResolver.resolve(cat, "source", "maison_des_soins", "nuit", 3)
	assert_eq(String(c["etat"]), "")
	assert_true(c["meteo"].is_empty(), "pas de météo sous un toit")
	assert_eq(_state("capitale", "salle_du_trone", "nuit", 0), "")
	assert_eq(_state("capitale", "plaine_du_siege", "jour", 14), "fumee")


func test_savanna_harmattan_in_the_afternoon_and_ford_storm_at_dusk() -> void:
	assert_eq(_state("hautes_savanes", "col_des_vents", "jour", 5), "harmattan")
	assert_eq(_state("hautes_savanes", "col_des_vents", "matin", 5), "")
	assert_eq(_state("gue_et_camp", "gue", "soir", 11), "orage")
	assert_eq(_state("gue_et_camp", "camp_de_l_aube", "soir", 12), "")


func test_forest_gloom_under_the_canopy_never_in_the_open_glades() -> void:
	var under := ClimateResolver.resolve(cat, "foret_des_racines", "couvert", "jour", 8)
	assert_eq(String(under.etat), "penombre")
	assert_has(under.zones, "canopee")
	for open_sky in ["clairieres", "lisiere_brulee"]:
		assert_eq(String(ClimateResolver.resolve(cat, "foret_des_racines", open_sky, "jour", 8).etat), "",
			"%s : ciel ouvert, pas de Pénombre" % open_sky)


func test_resolution_is_deterministic_and_carries_light_and_season() -> void:
	var a := ClimateResolver.resolve(cat, "hautes_terres", "plateaux", "nuit", 10)
	var b := ClimateResolver.resolve(cat, "hautes_terres", "plateaux", "nuit", 10)
	assert_eq(a, b, "mêmes entrées, mêmes conditions")
	assert_eq(String(a["saison"]), "seche_froide")
	assert_eq(String(a["etat"]), "nuit_glacee")
	assert_true("vent_fort" in a["meteo"], "la météo du lieu s'ajoute à celle du moment")
	assert_false((a["lumiere"] as Dictionary).is_empty())
	assert_eq(String(a["ambiance"]), "hautes_terres_nuit")
