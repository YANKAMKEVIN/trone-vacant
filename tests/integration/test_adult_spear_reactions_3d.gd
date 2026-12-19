extends GutTest
var _flags: Dictionary
var _cap: int
func before_each() -> void:
	_flags=HeroNames.flags.duplicate(true)
	HeroNames.flags={"chapitre1.fini":true}
	_cap=Engine.max_fps
	Engine.max_fps=120
func after_each() -> void:
	HeroNames.flags=_flags
	Engine.max_fps=_cap
func make_director() -> BattleDirector:
	var battle:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	battle.fighters.assign([battle.find("kame"),battle.find("garde_essomba#1")])
	battle.start()
	var stage:=BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var d:=BattleDirector.new(stage,battle)
	d._motion_gesture="estoc"
	return d
func test_three_real_reactions_have_distinct_torsion_and_support_steps_then_return() -> void:
	var d:=make_director()
	await wait_process_frames(30)  # laisser finir le fondu de création du garde
	var guard:=d.stage.figure("garde_essomba#1")
	var home:=guard.position
	var goals: Array[Vector3]=[]
	var travels: Array[float]=[]
	for id in ["frapper_lance","percee","balayage"]:
		d._motion_id=id
		BattleContact.mark(d,"kame",["garde_essomba#1"],0)
		d.stage.play_hit("garde_essomba#1",false,"kame")
		var rx:=BattleHitReaction.of(guard)
		goals.append(rx._goal)
		var maximum:=0.0
		var hand_error:=0.0
		var sk:=BattleEquipment.skeleton_of(guard)
		for frame in 100:
			await wait_process_frames(1)
			maximum=maxf(maximum,guard.position.distance_to(home))
			var a:=sk.get_bone_global_pose(DialoguePose.bone_of(sk,"RightHand"))
			var b:=sk.get_bone_global_pose(DialoguePose.bone_of(sk,"LeftHand"))
			hand_error=maxf(hand_error,(b.origin-a.origin).cross(a.basis.x.normalized()).length())
		print("REACTION ADULTE ",id," pas=",maximum," prise=",hand_error)
		travels.append(maximum)
		assert_lt(hand_error,.025,"les deux mains suivent le même buste et la même hampe")
		assert_almost_eq(guard.position,home,Vector3.ONE*.0001)
		assert_false(BattleFootwork.of(guard).active)
	assert_lt(travels[0],.001)
	assert_gt(travels[1],.14)
	assert_gt(travels[2],.10)
	assert_gt(goals[0].distance_to(goals[1]),.12)
	assert_gt(goals[1].distance_to(goals[2]),.12)
func test_critical_remains_stronger_and_fall_cancels_the_recovery_without_moving_the_corpse() -> void:
	var d:=make_director()
	d._motion_id="percee"
	var f:=d.stage.figure("garde_essomba#1")
	BattleContact.mark(d,"kame",["garde_essomba#1"],0)
	d.stage.play_hit("garde_essomba#1",true,"kame")
	assert_gte(float(BattleHitReaction.of(f)._spec.flexion_deg),float(ImpactResponse.spec(true).flexion_deg))
	await wait_process_frames(12)
	d.stage.play_fall("garde_essomba#1")
	var at:=f.position
	await wait_process_frames(90)
	assert_eq(f.position,at)
	assert_null(f.get_node_or_null("ReculAdulte"))
	assert_false(BattleFootwork.of(f).active)
func test_scope_does_not_change_other_weapons_or_group_hits() -> void:
	var d:=make_director()
	d._motion_id="percee"
	d.battle.find("kame").weapon="sabre"
	BattleContact.mark(d,"kame",["garde_essomba#1"],0)
	assert_false(d.stage.figure("garde_essomba#1").has_meta("reaction_duel_adulte"))
	d.battle.find("kame").weapon="lance"
	d.battle.fighters.append(Combatant.from_profile("autre",d.battle.catalog.fighters.garde_essomba,Combatant.ENEMY,0))
	BattleContact.mark(d,"kame",["garde_essomba#1"],0)
	assert_false(d.stage.figure("garde_essomba#1").has_meta("reaction_duel_adulte"))


func test_a_later_unrelated_hit_does_not_reuse_the_previous_spear_support_step() -> void:
	var d:=make_director()
	d._motion_id="percee"
	var f:=d.stage.figure("garde_essomba#1")
	BattleContact.mark(d,"kame",["garde_essomba#1"],0)
	d.stage.play_hit("garde_essomba#1",false,"kame")
	assert_false(f.has_meta("reaction_duel_adulte"),"profil consommé au contact, pas au prochain effet périodique")
	await wait_process_frames(100)
	d.stage.play_hit("garde_essomba#1",false)
	assert_null(f.get_node_or_null("ReculAdulte"))
	assert_eq(float(BattleHitReaction.of(f)._spec.flexion_deg),float(ImpactResponse.spec(false).flexion_deg))

func test_ranged_ancestral_impact_has_its_own_support_step_and_is_consumed_once() -> void:
	var d := make_director()
	d._motion_id = "trait_du_pere"
	d._motion_gesture = "incantation"
	var f := d.stage.figure("garde_essomba#1")
	var home := f.position
	BattleContact.mark(d, "kame", ["garde_essomba#1"], 0)
	d.stage.play_hit("garde_essomba#1", false, "kame")
	assert_eq(float(BattleHitReaction.of(f)._spec.flexion_deg), 16.0)
	assert_false(f.has_meta("reaction_duel_adulte"))
	var maximum := 0.0
	for i in 100:
		await wait_process_frames(1)
		maximum = maxf(maximum, f.position.distance_to(home))
	assert_between(maximum, .1, .13)
	assert_almost_eq(f.position, home, Vector3.ONE * .0001)
	d.stage.play_hit("garde_essomba#1", false)
	assert_null(f.get_node_or_null("ReculAdulte"))
