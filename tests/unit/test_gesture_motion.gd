extends GutTest
## Gestes contextuels : offres d'un passage et trajectoire du corps (logique pure).

var motion: GestureMotion


func before_each() -> void:
	motion = GestureMotion.load_default()


func test_every_gesture_has_a_verb_a_duration_and_a_return() -> void:
	for id in ["sauter", "grimper", "descendre", "enjamber", "glisser"]:
		var g := motion.gesture(id)
		assert_false(g.is_empty(), id)
		assert_ne(str(g.get("verbe", "")), "", id + " : verbe")
		assert_true(motion.duration(id) > 0.2, id + " : durée")
		assert_false(motion.gesture(str(g.get("retour", ""))).is_empty(), id + " : retour connu")


func test_a_passage_offers_both_ways_with_the_right_gesture() -> void:
	var offers := motion.offers({"id": "r", "geste": "grimper", "a": [0, 0], "b": [0, -2]})
	assert_eq(offers.size(), 2)
	assert_eq(offers[0].geste, "grimper")
	assert_eq(offers[0].from, Vector2(0, 0))
	assert_eq(offers[1].geste, "descendre", "le retour d'un rebord se descend")
	assert_eq(offers[1].from, Vector2(0, -2))
	assert_eq(offers[1].verbe, "DESCENDRE")


func test_one_way_and_broken_passages() -> void:
	assert_eq(motion.offers({"geste": "sauter", "a": [0, 0], "b": [0, 2], "deux_sens": false}).size(), 1)
	assert_eq(motion.offers({"geste": "voler", "a": [0, 0], "b": [0, 2]}).size(), 0, "geste inconnu")
	assert_eq(motion.offers({"geste": "sauter", "a": [0, 0]}).size(), 0, "sans arrivée")


func test_sample_starts_and_ends_exactly() -> void:
	var start := Vector3(0, 0, 0)
	var end := Vector3(0, 1.2, -2)
	for id in ["sauter", "grimper", "descendre", "enjamber", "glisser"]:
		assert_eq(motion.sample(id, start, end, 0.0).position, start, id + " : départ")
		assert_true((motion.sample(id, start, end, 1.0).position as Vector3).distance_to(end) < 1e-5, id + " : arrivée")


func test_jump_rises_above_the_line() -> void:
	var mid: Vector3 = motion.sample("sauter", Vector3.ZERO, Vector3(0, 0, -3), 0.5).position
	assert_almost_eq(mid.y, float(motion.gesture("sauter").arc_m), 1e-4, "au sommet de l'arc")


func test_climb_rises_before_moving_forward() -> void:
	var early: Vector3 = motion.sample("grimper", Vector3.ZERO, Vector3(0, 1.2, -2), 0.3).position
	assert_true(early.y > 0.6, "déjà monté (%.2f m)" % early.y)
	assert_true(early.z > -0.2, "encore au pied du rebord (%.2f)" % early.z)


func test_slide_lowers_the_body_in_the_middle() -> void:
	assert_almost_eq(float(motion.sample("glisser", Vector3.ZERO, Vector3(0, 0, -3), 0.5).crouch),
		float(motion.gesture("glisser").accroupi), 1e-4)
	assert_eq(float(motion.sample("glisser", Vector3.ZERO, Vector3(0, 0, -3), 1.0).crouch), 0.0)


func test_glide_is_one_way_and_lasts_with_distance() -> void:
	var offers := motion.offers({"id": "p", "geste": "planer", "a": [0, 0], "b": [0, 12]})
	assert_eq(offers.size(), 1, "on ne remonte pas en planant")
	assert_eq(offers[0].verbe, "PLANER")
	assert_true(motion.duration("planer", 12.0) > motion.duration("planer", 5.0), "plus loin, plus long")
	assert_almost_eq(motion.duration("planer", 12.0), 12.0 / float(motion.gesture("planer").vitesse_m_s), 1e-4)
	assert_eq(motion.duration("planer", 0.5), 0.8, "borné en bas")


func test_glide_flies_steadily_and_comes_down_gently() -> void:
	var start := Vector3(0, 3, 0)
	var end := Vector3(0, 0, 12)
	var quarter: Dictionary = motion.sample("planer", start, end, 0.25)
	assert_almost_eq((quarter.position as Vector3).z, 3.0, 1e-4, "vitesse constante")
	assert_true((quarter.position as Vector3).y > 2.9, "il tient sa hauteur au début du vol")
	assert_eq(float(quarter.glide), 1.0, "corps en vol plané")
	assert_eq(float(motion.sample("planer", start, end, 1.0).glide), 0.0, "il se pose")


func test_glide_needs_alma_breath() -> void:
	assert_false(motion.team_allows("planer", "kame", ["kame"] as Array[String]), "Kamé seul : non")
	assert_true(motion.team_allows("planer", "kame", ["kame", "alma"] as Array[String]), "avec Alma")
	assert_true(motion.team_allows("planer", "kame", ["kame", "sika"] as Array[String]), "avec Sika")
	assert_true(motion.team_allows("planer", "sika", ["sika"] as Array[String]), "en jouant Sika")
	assert_true(motion.team_allows("sauter", "kame", ["kame"] as Array[String]), "les autres gestes : toujours")


func test_a_chest_high_wall_is_climbed_hands_on() -> void:
	var motion := GestureMotion.load_default()
	assert_eq(motion.variant("grimper", 0.8), "grimper", "rebord à hauteur de hanche : la marche haute")
	assert_eq(motion.variant("grimper", 1.2), "escalader", "mur à hauteur de poitrine : les mains posées")
	assert_eq(str(motion.gesture("escalader").clip), "escalade")
	assert_eq(str(motion.gesture("escalader").verbe), "GRIMPER", "même bouton pour le joueur")
	assert_eq(motion.variant("sauter", 2.0), "sauter", "les autres gestes ne changent pas")
