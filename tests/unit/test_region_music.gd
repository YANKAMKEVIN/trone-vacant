extends GutTest
## Musiques de région (`regions` de `data/audio/audio.json`) : une boucle de jour et une de nuit
## pour chacune des dix régions du climat, choisie selon le moment ; la musique propre d'un lieu
## passe avant ; un lieu du prologue sans climat suit son éclairage d'histoire.

var catalog: AudioCatalog


func before_each() -> void:
	catalog = AudioCatalog.load_default()


func test_every_climate_region_has_a_day_and_a_night_loop() -> void:
	var regions: Dictionary = ClimateCatalog.shared().regions
	assert_eq(regions.size(), 10)
	for region: String in regions:
		for moment in ["matin", "jour", "soir", "nuit"]:
			var id := catalog.region_music(region, moment)
			assert_false(id.is_empty(), "%s au %s" % [region, moment])
			assert_true(bool(catalog.music(id).get("boucle", false)), id)


func test_morning_plays_the_day_loop_and_evening_the_night_one() -> void:
	assert_eq(catalog.region_music("monts_voiles", "matin"), "monts_voiles_jour")
	assert_eq(catalog.region_music("monts_voiles", "jour"), "monts_voiles_jour")
	assert_eq(catalog.region_music("monts_voiles", "soir"), "monts_voiles_nuit")
	assert_eq(catalog.region_music("monts_voiles", "nuit"), "monts_voiles_nuit")
	assert_eq(catalog.region_music("inconnue", "jour"), "")


func test_place_music_comes_before_its_region() -> void:
	var conditions := {"region": "capitale", "moment": "nuit"}
	assert_eq(catalog.music_for("salle_du_trone", conditions), "salle_du_trone")
	assert_eq(catalog.music_for("cour_armes", {"region": "monts_voiles", "moment": "matin"}),
		"monts_voiles_jour")
	assert_eq(catalog.music_for("lieu_sans_rien"), "", "ni climat ni région : pas de musique")


func test_prologue_places_follow_their_story_lighting() -> void:
	assert_eq(catalog.music_for("grande_cour", {}, "fete"), "capitale_jour")
	assert_eq(catalog.music_for("couloir_servantes", {}, "nuit"), "capitale_nuit")
	assert_eq(catalog.music_for("appartements_aube", {}, "aube"), "capitale_jour")
	assert_eq(catalog.music_for("jardins_fleuve"), "capitale_nuit", "sans éclairage : moment du lieu")


func test_region_loops_are_whole_and_light() -> void:
	for region: String in catalog.data.regions:
		for variant in ["jour", "nuit"]:
			var id := catalog.region_music(region, variant)
			var stream: AudioStreamOggVorbis = load(String(catalog.music(id).fichier))
			assert_between(stream.get_length(), 30.0, 70.0, id)
			var size := FileAccess.get_file_as_bytes(String(catalog.music(id).fichier)).size()
			assert_true(size <= 1200 * 1024, "%s : %d Ko" % [id, size / 1024])


func test_a_region_without_its_night_is_reported() -> void:
	var bad := AudioCatalog.from_dict({"musiques": {"a_jour": {"fichier": "res://absent.ogg"}},
		"regions": {"a": {"jour": "a_jour"}}, "moments": {"jour": "jour", "nuit": "nuit"}})
	assert_has(bad.problems(), "musique inconnue : a (nuit)")
