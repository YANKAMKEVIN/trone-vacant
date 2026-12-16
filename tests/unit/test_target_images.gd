extends GutTest
## Correspondance lieu / image cible (`docs/design/reference/correspondance.json`), lue par la
## planche « image cible contre rendu » : chaque ligne vise un lieu et une image qui existent, et
## une capture qu'un des scripts de capture produit vraiment.

const SPEC: String = "res://docs/design/reference/correspondance.json"
const SCRIPTS: Array[String] = ["capture_lieux", "capture_chapitre1", "capture_chapitre2",
	"capture_chapitre3", "capture_chapitre4", "capture_chapitre5", "capture_chapitre6", "capture_chapitre7"]


func _places() -> Dictionary:
	return DataFile.load_dict(SPEC).get("lieux", {})


## Image cible d'une ligne : la chaîne seule, ou la clé `cible`.
func _target(entry: Variant) -> String:
	return String((entry as Dictionary).cible) if entry is Dictionary else String(entry)


func test_every_target_exists_for_a_real_place() -> void:
	var places := _places()
	assert_gt(places.size(), 0)
	for id: String in places:
		assert_true(FileAccess.file_exists("res://data/lieux/%s.json" % id), id + " : lieu")
		var target := _target(places[id])
		var path := "res://%s" % target if target.begins_with("assets/") \
			else "res://docs/design/reference/%s" % target
		assert_true(FileAccess.file_exists(path), "%s : image cible" % id)


func test_every_chapter_one_to_four_target_is_mapped() -> void:
	var mapped: Array[String] = []
	for entry: Variant in _places().values():
		mapped.append(_target(entry))
	for file in DirAccess.get_files_at("res://docs/design/reference"):
		if file.ends_with(".webp") and file.left(4) in ["CH1_", "CH2_", "CH3_", "CH4_"]:
			assert_true(file in mapped, file + " : sans lieu dans la correspondance")


func test_capture_scripts_cover_the_mapped_places() -> void:
	var source := ""
	for script in SCRIPTS:
		source += FileAccess.get_file_as_string("res://tools/capture/%s.gd" % script)
	var places := _places()
	for id: String in places:
		assert_true(source.contains('"%s"' % id), id + " : capturé par un script de capture")


func test_mist_near_the_ground_is_thinner_than_the_old_white_floor() -> void:
	# Le brouillard au ras du sol à 0,6 blanchissait tout le sol des lieux à brume des Monts.
	var catalog := ClimateCatalog.shared()
	for moment in ["matin", "soir", "nuit"]:
		var profile := SkyProfile.build(
			ClimateResolver.resolve(catalog, "monts_voiles", "", moment, 1), "moyen")
		assert_lt(float(profile.brume_basse), 0.3, moment)


func test_shown_weather_leaves_the_game_weather_alone() -> void:
	var conditions := PlaceClimate.conditions(ClimateCatalog.shared(),
		RoomLayout.load_place("digue_kossa").data.get("climat", {}))
	assert_false("pluie_fine" in conditions.meteo, "pas de pluie dans le jeu")
	var ids: Array = SkyProfile.build(conditions, "moyen").effets.map(
		func(effect: Dictionary) -> String: return effect.id)
	assert_true("pluie_fine" in ids, "pluie montrée")
