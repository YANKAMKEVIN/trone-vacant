extends GutTest
## Le milieu change le déplacement : hautes herbes, brume, passerelles mouillées, boue, échos.

var cat: ClimateCatalog


func before_all() -> void:
	cat = ClimateCatalog.shared()


func _move(zones: Array[String], weather: Array[String], running: bool) -> Dictionary:
	return ClimateMovement.compute(cat, zones, weather, running, 6.0)


func test_tall_grass_hides_the_walker_not_the_runner() -> void:
	assert_almost_eq(float(_move(["hautes_herbes"], [], false)["guet"]), 2.5, 0.001)
	assert_almost_eq(float(_move(["hautes_herbes"], [], true)["guet"]), 6.0, 0.001)


func test_mist_halves_the_watch() -> void:
	assert_almost_eq(float(_move([], ["brume"], true)["guet"]), 3.0, 0.001, "6 m → 3 m")


func test_wet_walkways_forbid_running_only_after_a_shower() -> void:
	assert_false(bool(_move(["passerelle_mouillee"], ["averse"], false)["course"]))
	assert_true(bool(_move(["passerelle_mouillee"], [], false)["course"]))
	assert_false(bool(_move(["pont_de_corde"], ["vent_fort"], true)["course"]))


func test_mud_and_dry_riverbeds_change_speed() -> void:
	assert_almost_eq(float(_move(["boue"], [], true)["vitesse"]), 0.7, 0.001)
	var bed := _move(["lit_a_sec"], [], true)
	assert_almost_eq(float(bed["vitesse"]), 1.15, 0.001)
	assert_almost_eq(float(bed["guet"]), 9.0, 0.001, "exposé : guet ×1,5")


func test_echoes_betray_the_runner() -> void:
	assert_almost_eq(float(_move(["gorge_echos"], [], true)["guet"]), 12.0, 0.001)
	assert_almost_eq(float(_move(["gorge_echos"], [], false)["guet"]), 6.0, 0.001)


func test_no_zone_changes_nothing() -> void:
	assert_eq(_move([], [], true), {"vitesse": 1.0, "course": true, "guet": 6.0})
