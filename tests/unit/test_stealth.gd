extends GutTest
## Rondes des gardes et passages discrets (couloir des servantes, forêt du fleuve).

const DT := 1.0 / 60.0
## Vitesse de course de Kamé (data/player/motor.json).
const RUN := 3.73


func _patrol(extra := {}) -> Patrol:
	var data := {"id": "g", "ronde": [[0, -8], [0, 8]], "vitesse": 2.0, "pause": 1.0, "vue": 5.0, "angle": 30.0}
	data.merge(extra, true)
	return Patrol.from_data(data)


func test_patrol_pauses_then_walks_looking_ahead() -> void:
	var patrol := _patrol()
	assert_almost_eq(patrol.cycle(), 2.0 * (1.0 + 8.0), 0.001)
	var start := patrol.state_at(0.5)
	assert_eq(start.at, Vector2(0, -8), "pause au premier point")
	assert_eq(start.look, Vector2(0, 1), "il regarde déjà vers le point suivant")
	assert_almost_eq((patrol.state_at(5.0).at as Vector2).y, 0.0, 0.001)
	var back := patrol.state_at(9.5)
	assert_eq(back.at, Vector2(0, 8))
	assert_eq(back.look, Vector2(0, -1))
	assert_eq(patrol.state_at(patrol.cycle() + 0.5).at, Vector2(0, -8), "la ronde boucle")


func test_patrol_sees_in_its_cone_only() -> void:
	var patrol := _patrol()
	assert_true(patrol.sees(Vector2(0, -4), 0.5), "droit devant, à 4 m")
	assert_false(patrol.sees(Vector2(0, -2), 0.5), "trop loin")
	assert_false(patrol.sees(Vector2(3, -6), 0.5), "hors du cône")
	assert_false(patrol.sees(Vector2(0, -9), 0.5), "dans son dos")
	assert_true(patrol.sees(Vector2(0.3, -8.3), 0.5), "trop près : toujours vu")
	assert_false(patrol.sees(Vector2(0, -4), 0.5, true), "caché : jamais vu")


func test_single_point_patrol_stands_still() -> void:
	var patrol := _patrol({"ronde": [[1, 1]]})
	assert_eq(patrol.state_at(3.0).at, Vector2(1, 1))


func _stealth() -> Stealth:
	return Stealth.from_data({
		"gardes": [{"id": "g", "ronde": [[0, -8], [0, 8]], "vitesse": 1.0, "pause": 1.0, "vue": 5.0, "angle": 30.0}],
		"cachettes": [{"id": "A", "position": [2, 0], "rayon": 0.8}],
		"depart": [0, 12], "sortie": {"position": [0, -12], "rayon": 1.0, "drapeau": "sorti"}})


func test_hiding_needs_a_hideout_and_moving_leaves_it() -> void:
	var stealth := _stealth()
	assert_false(stealth.hide(Vector2(0, 5)), "pas de cachette ici")
	assert_eq(stealth.hideout_near(Vector2(2.3, 0.2)), "A")
	assert_true(stealth.hide(Vector2(2.3, 0.2)))
	assert_true(stealth.is_hidden())
	stealth.leave()
	assert_false(stealth.is_hidden())


func test_caught_then_reset_restarts_the_rounds() -> void:
	var stealth := _stealth()
	assert_eq(stealth.step(Vector2(0, -5), 0.5), Stealth.Status.CAUGHT)
	assert_eq(stealth.caught_count, 1)
	assert_eq(stealth.step(Vector2(0, 12), 0.5), Stealth.Status.CAUGHT, "reste pris jusqu'au retour")
	stealth.reset()
	assert_eq(stealth.time, 0.0)
	assert_eq(stealth.step(Vector2(0, 12), 0.5), Stealth.Status.SNEAKING)


func test_hidden_is_safe_and_exit_escapes() -> void:
	var stealth := _stealth()
	stealth.hide(Vector2(2, 0))
	for i in 600:
		assert_eq(stealth.step(Vector2(2, 0), DT), Stealth.Status.SNEAKING)
	stealth.leave()
	assert_eq(stealth.step(Vector2(0.5, -11.5), DT), Stealth.Status.ESCAPED)


func test_validate_reports_problems() -> void:
	var stealth := Stealth.from_data({"gardes": [{"id": "g", "ronde": [[0, 2], [0, 9]], "vue": 5.0}],
		"depart": [0, 4], "sortie": {}})
	var problems := stealth.validate()
	assert_has(problems, "le garde g voit le départ dès le début")
	assert_has(problems, "sortie sans drapeau")
	assert_has(Stealth.from_data({"gardes": [{"id": "h"}], "sortie": {"drapeau": "x"}}).validate(),
		"garde h sans ronde")


func test_prologue_passages_are_valid() -> void:
	for place_id in ["couloir_servantes", "foret_fleuve"]:
		var data := DataFile.load_dict(StealthField.DIR + place_id + ".json")
		var stealth := Stealth.from_data(data)
		assert_eq(stealth.validate(), [] as Array[String], place_id)
		assert_eq(str(data.get("si")), "prologue.en_cours")
		var layout := RoomLayout.load_place(place_id)
		assert_true(layout.inside(stealth.start, 0.3), "%s : départ dans le lieu" % place_id)
		assert_true(layout.inside(stealth.exit_at, 0.3), "%s : sortie dans le lieu" % place_id)
		for spot in stealth.hideouts:
			assert_true(layout.inside(spot.at, 0.3), "%s : cachette %s dans le lieu" % [place_id, spot.id])


## Kamé suit des segments en courant ; une pause dans une cachette = caché. Rend le statut final.
func _run_plan(stealth: Stealth, plan: Array) -> Stealth.Status:
	var at := stealth.start
	for leg: Dictionary in plan:
		if leg.has("cacher"):
			assert_true(stealth.hide(at), "cachette à %s" % at)
			var held := 0.0
			while held < float(leg.cacher):
				held += DT
				if stealth.step(at, DT) != Stealth.Status.SNEAKING:
					return stealth.status
			stealth.leave()
			continue
		var target := Vector2(leg.vers[0], leg.vers[1])
		while at.distance_to(target) > 0.05:
			at = at.move_toward(target, RUN * DT)
			if stealth.step(at, DT) != Stealth.Status.SNEAKING:
				return stealth.status
	return stealth.status


## Le couloir se passe comme le dossier le dit : caché au rideau pendant que le soldat monte,
## puis courir dès qu'il a dépassé ; foncer tout droit se fait prendre.
func test_corridor_needs_the_hideout() -> void:
	var data := DataFile.load_dict(StealthField.DIR + "couloir_servantes.json")
	assert_eq(_run_plan(Stealth.from_data(data), [{"vers": [0, -13]}]), Stealth.Status.CAUGHT)
	var plan := [{"vers": [1.5, 5]}, {"cacher": 11.0}, {"vers": [0, -13]}]
	assert_eq(_run_plan(Stealth.from_data(data), plan), Stealth.Status.ESCAPED)


func test_forest_needs_the_thicket() -> void:
	var data := DataFile.load_dict(StealthField.DIR + "foret_fleuve.json")
	var plan := [{"vers": [-4, -5]}, {"cacher": 4.5}, {"vers": [-4.5, -18]}]
	assert_eq(_run_plan(Stealth.from_data(data), plan), Stealth.Status.ESCAPED)


## Le Voile (dossier 06) : quelques secondes sans être vue, puis une recharge.
func test_veil_hides_for_a_while_then_recharges() -> void:
	var stealth := Stealth.from_data({"gardes": [{"id": "g", "ronde": [[0, -8]], "vue": 5.0,
		"angle": 30.0}], "depart": [0, 10], "sortie": {"position": [20, 20], "drapeau": "x"},
		"voile": {"duree": 2.0, "recharge": 3.0}})
	var seen := Vector2(0.3, -7.7)  # tout contre le garde : toujours vue sans Voile
	assert_true(stealth.veil())
	assert_false(stealth.can_veil(), "pas deux Voiles à la fois")
	assert_eq(stealth.step(seen, 1.0), Stealth.Status.SNEAKING, "Voilée devant le garde : pas vue")
	assert_eq(stealth.step(seen, 0.9), Stealth.Status.SNEAKING)
	stealth.step(Vector2(0, 10), 0.2)
	assert_false(stealth.is_veiled(), "le Voile tombe après sa durée")
	assert_false(stealth.can_veil(), "recharge")
	assert_almost_eq(stealth.veil_ratio(), 0.0, 0.001)
	stealth.step(Vector2(0, 10), 3.0)
	assert_true(stealth.can_veil(), "rechargé")
	assert_eq(stealth.step(seen, 0.1), Stealth.Status.CAUGHT, "sans Voile, le garde la voit")
	stealth.reset()
	assert_true(stealth.can_veil(), "reprise : le Voile est de nouveau prêt")


func test_veil_defaults_when_the_passage_says_nothing() -> void:
	var stealth := Stealth.from_data({})
	assert_gt(stealth.veil_duration, 0.0)
	assert_gt(stealth.veil_recharge, 0.0)
