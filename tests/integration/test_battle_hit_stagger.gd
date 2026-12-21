extends GutTest
## Point 44 : un coup de groupe fait réagir chaque cible à son tour.
var _flags: Dictionary

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags

func make_stage() -> BattleStage:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.start()
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return stage

func _foes(stage: BattleStage) -> Array:
	var out := []
	for uid in ["garde_essomba#1", "garde_essomba#2", "garde_essomba#3"]:
		if stage.figure(uid) != null:
			out.append(uid)
	return out

func test_nearest_target_reacts_first_then_the_others_in_a_wave() -> void:
	var stage := make_stage()
	var foes := _foes(stage)
	if foes.size() < 2:
		pending("rencontre à une seule cible")
		return
	var wave := BattleHitStagger.delays(stage, "kame", foes)
	assert_eq(wave.size(), foes.size())
	var origin := stage.figure("kame").global_position
	var nearest: String = foes[0]
	for uid: String in foes:
		if stage.figure(uid).global_position.distance_to(origin) < stage.figure(nearest).global_position.distance_to(origin):
			nearest = uid
	assert_eq(float(wave[nearest]), 0.0, "le plus proche réagit tout de suite")
	var cap := float(BattleHitStagger.settings().get("max", 0.16)) / stage.speed
	for uid: String in foes:
		assert_lte(float(wave[uid]), cap + 0.0001)
	var values := wave.values()
	values.sort()
	assert_gt(float(values[-1]), 0.0, "les autres suivent")

func test_single_target_and_reduced_motion_react_at_once() -> void:
	var stage := make_stage()
	assert_true(BattleHitStagger.delays(stage, "kame", ["garde_essomba#1"]).is_empty())
	stage.reduced_motion = true
	assert_true(BattleHitStagger.delays(stage, "kame", _foes(stage)).is_empty())

func test_delayed_hit_still_plays() -> void:
	var stage := make_stage()
	var before := stage.figure("garde_essomba#1").position
	BattleHitStagger.play_hit(stage, "garde_essomba#1", true, "kame", 0.1)
	assert_eq(stage.figure("garde_essomba#1").position, before, "rien avant le délai")
	await wait_seconds(0.6)
	assert_true(is_instance_valid(stage.figure("garde_essomba#1")))
