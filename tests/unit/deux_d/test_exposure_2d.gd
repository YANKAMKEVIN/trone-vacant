extends GutTest
## Relève des lieux sombres (remarque de Kevin du 15/12 : personnages et décor trop sombres).


func test_dark_scene_is_lifted_and_bright_scene_untouched() -> void:
	assert_gt(Exposure2D.lift_for(0.2), 1.3, "une scène sombre est relevée")
	assert_eq(Exposure2D.lift_for(0.5), 1.0, "une scène claire ne bouge pas")
	assert_eq(Exposure2D.lift_for(-1.0), 1.0, "sans mesure : rien")
	assert_lte(Exposure2D.lift_for(0.01), Exposure2D.LIFT_MAX, "relève bornée")


func test_lift_brings_the_mean_to_the_target() -> void:
	var lift := Exposure2D.lift_for(0.22)
	assert_almost_eq(pow(0.22, 1.0 / lift), Exposure2D.TARGET, 0.01)


func test_curve_keeps_black_and_white() -> void:
	var g := Exposure2D.curve(1.6).gradient
	assert_almost_eq(g.sample(0.0).r, 0.0, 0.01)
	assert_almost_eq(g.sample(1.0).r, 1.0, 0.01)
	assert_gt(g.sample(0.2).r, 0.3, "les ombres sont relevées")


func test_every_painted_place_has_its_brightness_measured() -> void:
	# Une peinture neuve sans mesure resterait sombre : relancer tools/assets/mesure_luminance.py.
	var dir := DirAccess.open("res://data/deux_d/lieux")
	for f in dir.get_files():
		if not f.ends_with(".json"):
			continue
		var d: Dictionary = DataFile.load_dict("res://data/deux_d/lieux/" + f)
		if (d.get("couches", []) as Array).is_empty():
			continue
		var id := str(d.get("id", f.get_basename()))
		assert_gt(Exposure2D.painted_mean(id), 0.0, "luminosité mesurée : " + id)
		if (d.get("fond_combat", {}) as Dictionary).has("image"):
			assert_gt(Exposure2D.painted_mean(id, "combats"), 0.0, "fond de combat mesuré : " + id)


func test_the_prologue_room_is_lifted() -> void:
	assert_gt(Exposure2D.lift_for(Exposure2D.painted_mean("appartements_aube")), 1.2)
