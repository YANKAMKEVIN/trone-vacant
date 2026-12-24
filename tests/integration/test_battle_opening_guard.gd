extends GutTest
## Point 79 : mise en garde avant le premier tour.
var _flags: Dictionary
var _battle: Battle

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags

func make_stage() -> BattleStage:
	_battle = Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	_battle.fighters.assign([_battle.find("kame"), _battle.find("garde_essomba#1")])
	_battle.start()
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(_battle)
	return stage

func test_fighters_step_in_and_end_exactly_home() -> void:
	var stage := make_stage()
	var uids := BattleOpeningGuard.movers(stage, _battle)
	assert_eq(uids, ["kame", "garde_essomba#1"] as Array[String])
	var homes := {}
	for uid in uids:
		homes[uid] = stage.home_of(uid).origin
	var seconds := BattleOpeningGuard.play(stage, _battle)
	assert_gt(seconds, 0.0)
	for uid in uids:
		assert_gt(stage.figure(uid).position.distance_to(homes[uid]), 0.1, uid + " part en retrait")
	await wait_seconds(seconds + 0.2)
	for uid in uids:
		assert_almost_eq(stage.figure(uid).position, homes[uid] as Vector3, Vector3.ONE * 0.001, uid + " à sa place")

func test_step_back_is_away_from_the_foes() -> void:
	var stage := make_stage()
	var home := stage.home_of("kame").origin
	var foe := stage.home_of("garde_essomba#1").origin
	BattleOpeningGuard.play(stage, _battle)
	var start := stage.figure("kame").position
	assert_gt(start.distance_to(foe), home.distance_to(foe), "recule loin de l'ennemi")
	await wait_seconds(1.0)

func test_reduced_motion_and_2d_do_nothing() -> void:
	var stage := make_stage()
	stage.reduced_motion = true
	var home := stage.figure("kame").position
	assert_eq(BattleOpeningGuard.play(stage, _battle), 0.0)
	assert_eq(stage.figure("kame").position, home)
	var flat := BattleStage2D.new()
	assert_false(BattleOpeningGuard.enabled(flat))
	flat.free()
