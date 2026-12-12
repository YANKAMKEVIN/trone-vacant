extends GutTest
## Faune ambiante (lot F1) : données, choix par région, moment et météo, comportements des bêtes
## et des petits vols, trajets dans le ciel. Logique pure ([FaunaCatalog], [FaunaMind],
## [FlockMind], [FaunaPaths]).

const MOMENTS: Array[String] = ["matin", "jour", "soir", "nuit"]


func _models_exist(model_id: String) -> bool:
	var entry: Variant = DataFile.load_dict(CharacterModel.PATH).get(model_id, {})
	return entry is Dictionary and ResourceLoader.exists(String((entry as Dictionary).get("model", "")))


func _ids(groups: Array[Dictionary]) -> Array[String]:
	var out: Array[String] = []
	for g in groups:
		out.append(String(g.espece))
	return out


func test_data_is_valid_and_every_region_is_alive_by_day() -> void:
	var catalog := FaunaCatalog.shared()
	assert_eq(catalog.validate(_models_exist), [] as Array[String])
	for region: String in ClimateCatalog.shared().regions:
		assert_true(catalog.regions.has(region), "%s a sa faune" % region)
		var day := catalog.plan(region, "essai_" + region, "", "jour", [], "moyen")
		assert_gt(day.size(), 0, "%s : des bêtes de jour" % region)


func test_plan_is_stable_for_a_place() -> void:
	var catalog := FaunaCatalog.shared()
	var a := catalog.plan("foret_des_racines", "lisiere", "lisiere", "matin", [], "haut")
	var b := catalog.plan("foret_des_racines", "lisiere", "lisiere", "matin", [], "haut")
	assert_eq(a.size(), b.size())
	for i in a.size():
		assert_eq(a[i].espece, b[i].espece)
		assert_eq(a[i].nombre, b[i].nombre)


func test_moments_and_weather_choose_who_is_seen() -> void:
	var catalog := FaunaCatalog.shared()
	var night := _ids(catalog.plan("foret_des_racines", "x", "lisiere", "nuit", [], "haut"))
	assert_has(night, "chauve_souris")
	assert_has(night, "lucioles")
	assert_does_not_have(night, "papillons")
	var day := _ids(catalog.plan("foret_des_racines", "x", "lisiere", "jour", [], "haut"))
	assert_does_not_have(day, "chauve_souris")
	assert_has(day, "papillons")
	var rain := _ids(catalog.plan("foret_des_racines", "x", "lisiere", "jour", ["averse"], "haut"))
	assert_does_not_have(rain, "papillons", "la pluie chasse les papillons")
	var glow := _ids(catalog.plan("foret_des_racines", "x", "lisiere", "nuit", ["lucioles"], "haut"))
	assert_does_not_have(glow, "lucioles", "le climat montre déjà ses lucioles")


func test_milieux_limit_a_species_to_its_places() -> void:
	var catalog := FaunaCatalog.shared()
	assert_has(_ids(catalog.plan("hautes_terres", "x", "plateaux", "jour", [], "haut")), "belier")
	assert_does_not_have(_ids(catalog.plan("hautes_terres", "x", "falaises", "jour", [], "haut")),
		"belier")


func test_tier_caps_bodies_and_low_tier_stays_light() -> void:
	var catalog := FaunaCatalog.shared()
	for tier: String in catalog.tiers:
		var caps: Dictionary = catalog.tiers[tier]
		for region: String in catalog.regions:
			for moment in MOMENTS:
				var used := {}
				for g in catalog.plan(region, "p", "", moment, [], tier):
					var kind := String(g.genre)
					used[kind] = int(used.get(kind, 0)) + (int(g.nombre) if kind == "bete" else 1)
				for kind: String in used:
					assert_lte(int(used[kind]), int(caps[kind]), "%s %s %s %s" % [tier, region, moment, kind])
	assert_lte(int(catalog.tiers.bas.bete), int(catalog.tiers.moyen.bete))
	assert_false(catalog.shadows("moyen"), "pas d'ombre de faune au niveau du S21")


func test_enemy_models_and_place_overrides() -> void:
	var catalog := FaunaCatalog.shared()
	var plain := _ids(catalog.plan("hautes_terres", "x", "plateaux", "jour", [], "haut"))
	assert_has(plain, "belier")
	var guarded := catalog.plan("hautes_terres", "x", "plateaux", "jour", [], "haut", ["belier"])
	assert_does_not_have(_ids(guarded), "belier", "un bélier ennemi n'est pas repris en faune")
	assert_eq(catalog.plan("capitale", "banc_climat", "", "jour", [], "haut").size(), 0)
	var gue := _ids(catalog.plan("grand_fleuve", "gue_hippopotames", "", "matin", [], "haut"))
	assert_has(gue, "hippopotame", "ajout propre au lieu")


func test_seed_is_stable_and_differs_between_places() -> void:
	assert_eq(FaunaCatalog.seed_of("lisiere"), FaunaCatalog.seed_of("lisiere"))
	assert_ne(FaunaCatalog.seed_of("lisiere"), FaunaCatalog.seed_of("couvert"))


func test_beast_grazes_near_home_then_flees_and_calms() -> void:
	var def := {"fuite": 6.0, "pature": 2.0, "vitesse": [0.5, 3.0]}
	var mind := FaunaMind.create(Vector2(10, 0), def, 3)
	var far := Vector2(-40, 0)
	for i in 1200:
		mind.step(1.0 / 30.0, far)
		assert_lte(mind.position.distance_to(mind.home), 2.05, "pâture autour de chez elle")
	assert_eq(mind.state, FaunaMind.State.GRAZE)
	var kame := mind.position + Vector2(-3, 0)
	mind.step(1.0 / 30.0, kame)
	assert_eq(mind.state, FaunaMind.State.FLEE)
	assert_eq(mind.usage(), "run")
	var before := mind.position.distance_to(kame)
	for i in 150:
		mind.step(1.0 / 30.0, kame)
	assert_gt(mind.position.distance_to(kame), before + 4.0, "elle s'éloigne de Kamé")
	assert_eq(mind.state, FaunaMind.State.CALM)
	assert_lte(mind.position.distance_to(mind.home), FaunaMind.FLEE_REACH * 1.2 + 0.01)


func test_water_beast_dives_then_surfaces_when_kame_is_gone() -> void:
	var def := {"milieu": "eau", "fuite": 7.0, "pature": 1.0, "vitesse": [0.3, 1.0]}
	var mind := FaunaMind.create(Vector2.ZERO, def, 5)
	mind.step(0.1, Vector2(3, 0))
	assert_eq(mind.state, FaunaMind.State.DIVE)
	for i in 60:
		mind.step(0.05, Vector2(3, 0))
	assert_almost_eq(mind.depth, 1.0, 0.001, "sous l'eau tant que Kamé est là")
	for i in 300:
		mind.step(0.05, Vector2(40, 0))
	assert_eq(mind.state, FaunaMind.State.GRAZE)
	assert_almost_eq(mind.depth, 0.0, 0.001, "remontée")


func test_flock_takes_off_circles_and_lands_far_from_kame() -> void:
	var spots: Array[Vector3] = [Vector3(0, 0, 0), Vector3(15, 0, 0), Vector3(-20, 0, 5)]
	var mind := FlockMind.create(spots, {"fuite": 5.0})
	var kame := Vector2(2, 0)
	mind.step(0.1, kame)
	assert_eq(mind.state, FlockMind.State.FLYING)
	for i in int(FlockMind.RISE_TIME * 30.0) + 2:
		mind.step(1.0 / 30.0, kame)
	assert_almost_eq(mind.lift, 1.0, 0.001)
	assert_gt(mind.centre.y, FlockMind.ALTITUDE * 0.9, "en l'air")
	for i in int((FlockMind.FLIGHT_TIME + FlockMind.RISE_TIME * 2.0) * 30.0) + 5:
		mind.step(1.0 / 30.0, kame)
	assert_eq(mind.state, FlockMind.State.PERCHED)
	assert_eq(mind.spot, 2, "posés au plus loin de Kamé")
	assert_eq(mind.centre, spots[2])


func test_fliers_keep_their_height_and_radius() -> void:
	var centre := Vector3(4, 2, -3)
	for t in [0.0, 3.0, 17.5, 80.0]:
		var p := FaunaPaths.flier("cercle", t, centre, 12.0, 20.0, 6.0, 0.5)
		assert_almost_eq(Vector2(p.x - centre.x, p.z - centre.z).length(), 12.0, 0.01)
		assert_almost_eq(p.y - centre.y, 20.0, 1.3)
		var bat := FaunaPaths.flier("volette", t, centre, 6.0, 5.0, 7.0, 0.0)
		assert_gt(bat.y, centre.y + 3.0, "les chauves-souris restent au-dessus des têtes")


func test_repel_pushes_away_only_when_close() -> void:
	assert_eq(FaunaPaths.repel(Vector3(5, 1, 0), Vector3.ZERO, 2.0), Vector3.ZERO)
	var push := FaunaPaths.repel(Vector3(1, 1, 0), Vector3.ZERO, 2.0)
	assert_gt(push.x, 0.0)
	assert_eq(push.y, 0.0)
	assert_almost_eq(FaunaPaths.bank(0.0, 0.0, 0.1), 0.0, 0.0001)
