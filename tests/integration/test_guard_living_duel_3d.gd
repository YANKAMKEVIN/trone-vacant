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

func make_director(weapon: String="sabre",duel: bool=true) -> BattleDirector:
	var battle:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	battle.find("kame").weapon=weapon
	if duel: battle.fighters.assign([battle.find("kame"),battle.find("garde_essomba#1")])
	battle.start()
	var stage:=BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return BattleDirector.new(stage,battle)

func test_adult_guard_waits_upright_with_both_hands_and_without_pointing_through_kame() -> void:
	var d:=make_director()
	var figure:=d.stage.figure("garde_essomba#1")
	var model:=GuardLivingDuel3D.body(figure)
	var mesh:=figure.find_child("Arme_lance",true,false) as MeshInstance3D
	assert_true(GuardLivingDuel3D.active(figure))
	var clip:=model.player.get_animation(model.combat_idle)
	var right:=DialoguePose.bone_of(model.skeleton,"RightHand")
	var left:=DialoguePose.bone_of(model.skeleton,"LeftHand")
	var head:=DialoguePose.bone_of(model.skeleton,"Head")
	var foot_l:=DialoguePose.bone_of(model.skeleton,"LeftFoot")
	var foot_r:=DialoguePose.bone_of(model.skeleton,"RightFoot")
	var worst:=0.0
	var spread:=0.0
	var height:=INF
	var forward:=-INF
	var toward: Vector3=(d.stage.figure("kame").global_position-figure.global_position).normalized()
	for frame in int(ceil(clip.length*120))+1:
		var fk:=CombatArmPose.sample(clip,model.skeleton,minf(clip.length,frame/120.0))
		var held:=model.skeleton.global_transform*fk[right]*mesh.transform
		var hand:=model.skeleton.to_global(fk[left].origin)
		worst=maxf(worst,(hand-held.origin).cross(held.basis.y.normalized()).length())
		spread=maxf(spread,model.skeleton.to_global(fk[foot_l].origin).distance_to(model.skeleton.to_global(fk[foot_r].origin)))
		height=minf(height,model.skeleton.to_global(fk[head].origin).y-figure.global_position.y)
		var tip:=held*Vector3(0,mesh.get_aabb().end.y,0)
		forward=maxf(forward,(tip-figure.global_position).dot(toward))
	print("GARDE ADULTE prise_m=",worst," pieds_m=",spread," tête_m=",height," pointe_vers_adversaire_m=",forward)
	assert_lt(worst,.012)
	assert_lt(spread,.65)
	assert_gt(height,1.3)
	assert_lt(forward,.55,"la lance d’attente reste hors du torse adverse à portée du sabre")
	assert_true(bool(clip.get_meta("garde_vivante",false)))
	assert_eq(clip.loop_mode,Animation.LOOP_LINEAR)
	assert_almost_eq(CombatArmPose.sample(clip,model.skeleton,0)[head].origin,
		CombatArmPose.sample(clip,model.skeleton,clip.length)[head].origin,Vector3.ONE*.0001)

func test_guard_recovers_his_whole_attack_then_withdraws_and_never_rises_after_falling() -> void:
	var d:=make_director("lance")
	var uid:="garde_essomba#1"
	var figure:=d.stage.figure(uid)
	var model:=GuardLivingDuel3D.body(figure)
	d.stage.speed=2
	var usage:=BattleMotions.usage("frapper_garde","","estoc")
	d.stage.play_clip(uid,usage)
	assert_ne(String(model.player.current_animation),GuardLivingDuel3D.CLIP)
	assert_true(await GuardLivingDuel3D.finish(d,uid))
	assert_eq(String(model.player.current_animation),GuardLivingDuel3D.CLIP)
	d._motion_id="frapper_garde"
	d._motion_gesture="estoc"
	figure.position+=Vector3(.4,0,0)
	assert_true(BattleMotionTravel.retreat(d,uid))
	await BattleApproach.wait_return(d,uid)
	assert_eq(String(model.player.current_animation),GuardLivingDuel3D.CLIP)
	assert_almost_eq(figure.position,d.stage.home_of(uid).origin,Vector3.ONE*.0001)
	d.stage.play_fall(uid)
	await wait_process_frames(20)
	assert_ne(String(model.player.current_animation),GuardLivingDuel3D.CLIP)

func test_all_three_adult_weapons_use_the_guard_but_child_groups_and_2d_do_not() -> void:
	for weapon in ["lance","sabre","masse"]:
		var d:=make_director(weapon)
		assert_true(GuardLivingDuel3D.active(d.stage.figure("garde_essomba#1")))
	var group:=make_director("lance",false)
	assert_false(GuardLivingDuel3D.active(group.stage.figure("garde_essomba#1")))
	HeroNames.flags={}
	var child:=make_director()
	assert_false(GuardLivingDuel3D.active(child.stage.figure("garde_essomba#1")))
	HeroNames.flags={"chapitre1.fini":true}
	var painted:=BattleStage2D.new()
	add_child_autofree(painted)
	painted.build(group.battle)
	assert_false(GuardLivingDuel3D.active(painted.figure("garde_essomba#1")))

func test_sabre_contact_frame_keeps_the_waiting_guards_whole_spear_visible() -> void:
	var d:=make_director()
	d._motion_id="frapper_sabre"
	await BattleApproach.warmed(d.stage)
	await BattleApproach.close(d,"kame","garde_essomba#1","melee")
	var figure:=d.stage.figure("garde_essomba#1")
	var model:=GuardLivingDuel3D.body(figure)
	var mesh:=figure.find_child("Arme_lance",true,false) as MeshInstance3D
	var pose:=CombatArmPose.sample(model.player.get_animation(model.combat_idle),model.skeleton,0)
	var hand:=DialoguePose.bone_of(model.skeleton,"RightHand")
	var frame:=d.cam.frame(d.staging.camera_shot("sabre_croise"),
		d._focus("melee","kame","garde_essomba#1"),d.stage.figure("kame").position)
	for end in [0.0,mesh.get_aabb().end.y]:
		var tip:=d.stage.to_local(model.skeleton.to_global(pose[hand]*mesh.transform*Vector3(0,end,0)))
		for aspect in [16.0/9.0,2340.0/1080.0]:
			var screen:=BattleFraming.on_screen(frame,d.stage.camera.fov,aspect,tip)
			print("GARDE pointe écran=",screen)
			assert_between(screen.x,.02,.98)
			assert_between(screen.y,.02,.94)
