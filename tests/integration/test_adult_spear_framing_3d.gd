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
	return BattleDirector.new(stage,battle)
func test_adult_base_frame_preserves_both_bodies_and_feet_in_landscape() -> void:
	var d:=make_director()
	var s:=AuthoredDuel3D.framing(d.stage,d.battle,d.stage.camera_spec())
	var hero:=d.stage._body("kame")
	var guard:=d.stage._body("garde_essomba#1")
	for aspect in [16.0/9.0,2340.0/1080.0]:
		var frame:=BattleFraming.base(hero,[],[guard],s,aspect)
		assert_true(BattleFraming.fits(frame,s.champ,aspect,hero,[],[guard],s))
		for body in [hero,guard]:
			var feet:=BattleFraming.on_screen(frame,s.champ,aspect,body.pieds)
			assert_between(feet.y,float(s.cadre.haut),float(s.cadre.bas))
func test_three_contact_plans_preserve_feet_and_the_real_spear_tip() -> void:
	var d:=make_director()
	for id in ["frapper_lance","percee","balayage"]:
		d._motion_id=id
		var plan:=AuthoredDuel3D.plan(d,d.plan_of({"uid":"kame","technique":id}),"kame")
		assert_eq(plan.camera,str(AdultSpearAttacks3D.data()[id].camera))
		await BattleApproach.warmed(d.stage)
		await BattleApproach.close(d,"kame","garde_essomba#1","estoc")
		var actor:=d.stage.figure("kame")
		var tip:=actor.position+actor.basis*AdultSpearAttacks3D.tip_at(actor,id)
		var points: Array[Vector3]=[actor.position,d.stage.figure("garde_essomba#1").position,tip,
			actor.position+Vector3.UP*d._height("kame"),d.stage.figure("garde_essomba#1").position+Vector3.UP*d._height("garde_essomba#1")]
		var shot:=d.cam.frame(d.staging.camera_shot(str(plan.camera)),d._focus("estoc","kame","garde_essomba#1"),actor.position)
		for aspect in [16.0/9.0,2340.0/1080.0]:
			for p in points:
				var screen:=BattleFraming.on_screen(shot,d.stage.camera.fov,aspect,p)
				assert_between(screen.x,.02,.98)
				assert_between(screen.y,.02,.95)
		BattleMotionTravel.retreat(d,"kame")
		await BattleApproach.wait_return(d,"kame")
func test_real_action_menu_stays_docked_on_the_right() -> void:
	var d:=make_director()
	var hud:=BattleHud.new()
	add_child_autofree(hud)
	hud.setup(d.battle,d.stage)
	hud.ask(d.battle.find("kame"))
	await wait_process_frames(4)
	assert_gt(hud.actions.position.x,hud.size.x*.5)
	assert_lte(hud.actions.get_global_rect().end.x,hud.get_global_rect().end.x)


func test_defensive_camera_keeps_the_real_rear_foot_and_dodge_step_on_screen() -> void:
	var d:=make_director()
	var f:=d.stage.figure("kame")
	var model:=AuthoredCombat3D.body(f)
	var profiles:=DataFile.load_dict(AdultSpearDefense3D.PATH)
	for kind in ["esquive","parade","encaisser"]:
		var clip:=model.player.get_animation("duel_adulte/"+kind)
		var frame:=AdultSpearDuel3D.defense_frame(d.stage,d.battle,"kame")
		for k in 21:
			var t:=clip.length*k/20.0
			var fk:=CombatArmPose.sample(clip,model.skeleton,t)
			var shift:=f.basis*AdultSpearClips3D.vector(profiles[kind].deplacement)
			for side in ["LeftFoot","RightFoot","Head"]:
				var at: Vector3=model.skeleton.to_global(fk[DialoguePose.bone_of(model.skeleton,side)].origin)
				# Inclure les extrêmes d'appui, pas seulement la racine du personnage.
				var p:=d.stage.to_local(at)+shift
				for aspect in [16.0/9.0,2340.0/1080.0]:
					var screen:=BattleFraming.on_screen(frame,d.stage.camera.fov*float(BattleDefense.partitions().focale.champ),aspect,p)
					assert_between(screen.x,.02,.98)
					assert_between(screen.y,.08,.86,"pied réel gardé au-dessus des plaques et du bord inférieur")
