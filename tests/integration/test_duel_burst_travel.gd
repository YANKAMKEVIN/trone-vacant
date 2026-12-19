extends GutTest
var _flags: Dictionary
var _cap: int


func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {}
	_cap = Engine.max_fps
	Engine.max_fps = 60


func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap


func _duel() -> BattleDirector:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "frapper_lance"
	return d


func test_burst_lifts_both_feet_and_lands_before_the_offensive_clock() -> void:
	var d := _duel()
	await wait_process_frames(4)
	var f := d.stage.figure("kame")
	var feet := BattleFootwork.of(f)
	var from := f.position
	var to := from + Vector3.RIGHT * 2.3
	feet.begin_burst(to - from, d._height("kame"))
	var initial: Array[Vector3] = [feet.target(0), feet.target(1)]
	var maximum_error := 0.0
	for i in 61:
		var k := float(i) / 60.0
		BattleBurstTravel._move(k, f, feet, from, to, d._height("kame") / 1.7)
		await wait_process_frames(2)
		for side in 2:
			maximum_error = maxf(maximum_error, feet.last_feet[side].distance_to(feet.target(side)))
			if k > 0.3 and k < 0.6:
				assert_gt(feet.target(side).y, initial[side].y + 0.04, "les deux appuis quittent le sol")
			if k >= 0.8:
				assert_almost_eq(feet.target(side), initial[side] + to - from, Vector3.ONE * 0.001)
	assert_lt(maximum_error, 0.025, "appuis mesurés sur le vrai squelette")
	assert_almost_eq(f.position, to, Vector3.ONE * 0.001)
	feet.release(1.0)
	await feet.wait_idle()
	assert_false(feet.active)


func test_approach_is_brief_and_retreat_returns_exactly_home_at_both_speeds() -> void:
	var d := _duel()
	var f := d.stage.figure("kame")
	var home := f.transform
	for rate in [1.0, 2.0]:
		d.speed = rate
		d._motion_gesture = "soi"  # le directeur est réutilisé après un changement de posture
		var start := Time.get_ticks_msec()
		await BattleApproach.close(d, "kame", "garde_essomba#1", "estoc")
		var elapsed := float(Time.get_ticks_msec() - start) / 1000.0
		assert_eq(f.get_meta("trajet_combat"), "bond_approche")
		assert_lt(elapsed, 1.1 / rate + 0.1, "pas de long trajet marché avant chaque frappe")
		assert_gt(f.position.distance_to(home.origin), 1.0)
		assert_eq(f.position.y, home.origin.y)
		d._motion_gesture = "estoc"
		start = Time.get_ticks_msec()
		assert_true(BattleMotionTravel.retreat(d, "kame"))
		await BattleApproach.wait_return(d, "kame")
		elapsed = float(Time.get_ticks_msec() - start) / 1000.0
		assert_lt(elapsed, 1.2 / rate + 0.1, "retrait bref après récupération intacte du clip")
		assert_eq(f.get_meta("trajet_combat"), "bond_retrait")
		assert_almost_eq(f.position, home.origin, Vector3.ONE * 0.0001)
		assert_false(BattleFootwork.of(f).active)


func test_groups_rooted_figures_and_low_targets_keep_their_travel() -> void:
	var d := _duel()
	assert_true(BattleBurstTravel.applies(d, "kame"))
	d.stage.figure("kame").set_meta("immobile", true)
	assert_false(BattleBurstTravel.applies(d, "kame"))
	d.stage.figure("kame").set_meta("immobile", false)
	var guard := d.battle.find("garde_essomba#1")
	d.battle.fighters.append(Combatant.from_profile("autre", d.battle.catalog.fighters.garde_essomba,
		Combatant.ENEMY, 0))
	assert_false(BattleBurstTravel.applies(d, "kame"))
	d.battle.fighters.pop_back()
	AuthoredCombat3D.body(d.stage.figure("kame")).player.set_meta("originaux_autorises", false)
	assert_false(BattleBurstTravel.applies(d, "kame"), "cible basse : animation de repli conservée")
	d._motion_id = "frapper_garde"
	assert_true(BattleBurstTravel.applies(d, guard.uid))


func test_adult_and_guard_use_bursts_and_return_home_at_both_speeds() -> void:
	HeroNames.flags={"chapitre1.fini":true}
	var d:=_duel()
	await BattleApproach.warmed(d.stage)
	for uid in ["kame","garde_essomba#1"]:
		var f:=d.stage.figure(uid)
		var home:=f.transform
		d._motion_id="frapper_lance" if uid=="kame" else "frapper_garde"
		assert_true(BattleBurstTravel.applies(d,uid))
		for rate in [1.0,2.0]:
			d.speed=rate
			await BattleApproach.close(d,uid,"garde_essomba#1" if uid=="kame" else "kame","estoc")
			assert_eq(f.get_meta("trajet_combat"),"bond_approche")
			assert_gt(f.position.distance_to(home.origin),1.0)
			assert_true(BattleMotionTravel.retreat(d,uid))
			await BattleApproach.wait_return(d,uid)
			assert_eq(f.get_meta("trajet_combat"),"bond_retrait")
			assert_almost_eq(f.position,home.origin,Vector3.ONE*.0001)
			assert_false(BattleFootwork.of(f).active)
