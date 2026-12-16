extends GutTest
## Caméra de passage : réglages purs ([PassageShot]).

const DATA := {"gestes": ["sauter", "planer"], "plongee": {"pitch_deg": -55.0},
	"arrivee": {"hold_s": 1.0}}


func test_applies_only_to_listed_gestures() -> void:
	assert_true(PassageShot.applies("sauter", DATA))
	assert_false(PassageShot.applies("enjamber", DATA), "un petit geste ne bouge pas la caméra")
	assert_false(PassageShot.applies("sauter", {}))


func test_given_values_win_and_the_rest_is_default() -> void:
	var dive := PassageShot.dive(DATA)
	assert_eq(dive.pitch_deg, -55.0)
	assert_eq(dive.distance, PassageShot.DEFAULT_DIVE.distance)
	assert_eq(PassageShot.arrival(DATA).hold_s, 1.0)
	assert_eq(PassageShot.arrival({}).pitch_deg, PassageShot.DEFAULT_ARRIVAL.pitch_deg)


func test_the_shipped_camera_data_covers_the_big_gestures() -> void:
	var data: Dictionary = DataFile.load_dict("res://data/player/camera.json").get("passage", {})
	for kind: String in ["sauter", "descendre", "planer"]:
		assert_true(PassageShot.applies(kind, data), kind)
	assert_false(PassageShot.applies("glisser", data))
	assert_lt(float(PassageShot.dive(data).pitch_deg), float(PassageShot.arrival(data).pitch_deg),
		"la plongée regarde plus bas que le plan d'arrivée")


func test_grapple_has_a_signal_an_anchor_and_a_swing() -> void:
	var motion := GestureMotion.load_default()
	assert_gt(motion.signal_time("accrocher"), 0.0, "un signal avant l'action")
	assert_gt(motion.anchor_height("accrocher"), 0.0)
	assert_eq(motion.signal_time("sauter"), 0.0)
	assert_eq(motion.anchor_height("planer"), 0.0, "le plané n'a pas de corde")
	var start := Vector3.ZERO
	var end := Vector3(0, 1.2, -8)
	var mid := motion.sample("accrocher", start, end, 0.5)
	assert_gt(mid.position.y, 0.6 + 1.0, "balancier : au-dessus de la droite")
	assert_gt(mid.glide, 0.0, "penché en avant")
	assert_eq(motion.sample("accrocher", start, end, 1.0).position, end, "arrivée exacte")
	assert_true(PassageShot.applies("accrocher", DataFile.load_dict("res://data/player/camera.json").get("passage", {})))
