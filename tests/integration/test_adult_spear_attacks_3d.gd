extends GutTest
class ContactFx extends BattleFx:
	var emitted: Array[String] = []
	func spawn(kind: String, at: Vector3, color: Color, height: float = 1.6,
			toward: Vector3 = Vector3.ZERO, strength: float = 1.0) -> void:
		emitted.append(kind)
		super.spawn(kind, at, color, height, toward, strength)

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
func make_stage() -> BattleStage:
	var battle:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	battle.fighters.assign([battle.find("kame"),battle.find("garde_essomba#1")])
	battle.start()
	var stage:=BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	AdultSpearDuel3D.initial(stage,battle)
	return stage
func test_all_three_attacks_keep_both_hands_on_one_shaft_through_the_whole_clip() -> void:
	var stage:=make_stage()
	var model:=AuthoredCombat3D.body(stage.figure("kame"))
	var right:=DialoguePose.bone_of(model.skeleton,"RightHand")
	var left:=DialoguePose.bone_of(model.skeleton,"LeftHand")
	for id in ["frapper_lance","percee","balayage"]:
		var name:=AdultSpearAttacks3D.prepare(model,id)
		var clip:=model.player.get_animation(name)
		var max_error:=0.0
		for k in int(ceil(clip.length*60))+1:
			var t:=minf(clip.length,k/60.0)
			var fk:=CombatArmPose.sample(clip,model.skeleton,t)
			max_error=maxf(max_error,(fk[left].origin-fk[right].origin).cross(fk[right].basis.x.normalized()).length())
		print("PRISE ADULTE ",id," ecart_m=",max_error)
		assert_lt(max_error,.012)
		assert_gt(AdultSpearAttacks3D.reach(stage.figure("kame"),id),1.0)
		assert_gt(AdultSpearAttacks3D.tip_at(stage.figure("kame"),id).y,.55)
func test_clock_plays_the_real_skeleton_and_restores_its_original_processing_mode() -> void:
	var stage:=make_stage()
	var figure:=stage.figure("kame")
	var model:=AuthoredCombat3D.body(figure)
	var name:=AdultSpearAttacks3D.prepare(model,"percee")
	model.tree.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var clock:=AdultSpearClock3D.start(figure,model,name,1)
	var before:=model.skeleton.get_bone_global_pose(DialoguePose.bone_of(model.skeleton,"RightHand")).origin
	var excursion:=0.0
	while not clock.done:
		await wait_process_frames(1)
		if not is_instance_valid(clock): break
		excursion=maxf(excursion,before.distance_to(model.skeleton.get_bone_global_pose(DialoguePose.bone_of(model.skeleton,"RightHand")).origin))
	assert_gt(excursion,.15)
	assert_eq(model.tree.callback_mode_process,AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL)
	assert_false(bool(model.tree.get("parameters/combat/active")))
func test_fall_interrupts_the_clock_without_replacing_the_fall_by_a_guard() -> void:
	var stage:=make_stage()
	var figure:=stage.figure("kame")
	var model:=AuthoredCombat3D.body(figure)
	var name:=AdultSpearAttacks3D.prepare(model,"frapper_lance")
	AdultSpearClock3D.start(figure,model,name,1)
	await wait_process_frames(6)
	stage.play_fall("kame")
	await wait_process_frames(3)
	assert_null(figure.get_node_or_null("GesteAdulte"))
	assert_eq(model.tree.callback_mode_process,AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS)
	assert_ne((model.tree.tree_root as AnimationNodeBlendTree).get_node("combat_clip").animation,name)

func test_production_approach_places_the_real_tip_at_the_guard_without_root_slide() -> void:
	var stage:=make_stage()
	var battle:=stage.get_meta("duel_adulte_battle") as Battle
	var d:=BattleDirector.new(stage,battle)
	var figure:=stage.figure("kame")
	for id in ["frapper_lance","percee","balayage"]:
		d._motion_id=id
		BattleMotionWarm.action(d,{"technique":id,"geste":"estoc"},"kame","",["garde_essomba#1"])
		await BattleApproach.warmed(stage)
		await BattleApproach.close(d,"kame","garde_essomba#1","estoc")
		var from:=figure.position
		var marker:=d._gesture("kame","estoc","garde_essomba#1")
		assert_eq(marker,AdultSpearAttacks3D.marker(id))
		await d._wait_contact("kame",marker)
		await wait_process_frames(1)
		var spear:=figure.find_child("Arme_lance",true,false) as MeshInstance3D
		var tip:=stage.to_local(spear.to_global(Vector3(0,spear.get_aabb().end.y,0)))
		var target:=stage.figure("garde_essomba#1").position+Vector3.UP*d._height("garde_essomba#1")*.6
		print("POINTE ADULTE ",id," ecart_m=",tip.distance_to(target)," tip=",tip," target=",target)
		assert_lt(tip.distance_to(target),.35,"vraie pointe au torse au marqueur")
		assert_almost_eq(figure.position,from,Vector3.ONE*.0001,"racine fixe pendant le geste")
		var clock:=figure.get_node_or_null("GesteAdulte") as AdultSpearClock3D
		if clock!=null and not clock.done: await clock.finished
		BattleMotionTravel.retreat(d,"kame")
		await BattleApproach.wait_return(d,"kame")

func test_attack_cameras_differ_without_changing_the_defense_or_reduced_motion() -> void:
	var stage := make_stage()
	var battle := stage.get_meta("duel_adulte_battle") as Battle
	var d := BattleDirector.new(stage, battle)
	var shots: Array[String] = []
	var frames: Array[Transform3D] = []
	for id in ["frapper_lance", "percee", "balayage"]:
		d._motion_id = id
		var original := d.plan_of({"uid": "kame", "technique": id})
		var plan := AuthoredDuel3D.plan(d, original, "kame")
		shots.append(str(plan.camera))
		var shot := d.staging.camera_shot(str(plan.camera))
		assert_false(shot.is_empty())
		frames.append(d.cam.frame(shot, Vector3.ZERO, Vector3.LEFT))
		assert_eq(original, d.plan_of({"uid": "kame", "technique": id}), "catalogue intact")
	assert_ne(shots[0], shots[1])
	assert_ne(shots[1], shots[2])
	assert_gt(frames[0].origin.distance_to(frames[1].origin), .2)
	assert_gt(frames[1].origin.distance_to(frames[2].origin), .2)
	d.cam.reduced_motion = true
	var before := stage.camera.transform
	d.cam.aim(shots[1], Vector3.ZERO, Vector3.LEFT)
	await wait_process_frames(2)
	assert_eq(stage.camera.transform, before, "mouvements réduits : caméra stable")
	assert_eq(d.cam.shot, "large")
	var defense := AdultSpearDuel3D.defense_frame(stage, battle, "kame")
	d.cam.turn_to(defense)
	assert_eq(stage.camera.transform, before)

func test_physical_contacts_keep_their_shapes_without_wide_stars_or_magic_ground_rings() -> void:
	var stage := make_stage()
	var battle := stage.get_meta("duel_adulte_battle") as Battle
	var d := BattleDirector.new(stage, battle)
	var fx := ContactFx.new()
	fx.camera = stage.camera
	stage.add_child(fx)
	d.fx = fx
	for id in ["frapper_lance", "percee", "balayage"]:
		d._motion_id = id
		var original := d.plan_of({"uid": "kame", "technique": id})
		d._motion_gesture = str(original.geste)
		var plan := AuthoredDuel3D.plan(d, original, "kame")
		fx.emitted.clear()
		BattleContact.reach(0, d, plan, "kame", ["garde_essomba#1"])
		assert_has(fx.emitted, "contact_lance")
		assert_false(fx.emitted.has("eclat"), "pas de gerbe qui masque les corps")
		assert_false(fx.emitted.has("onde"), "coup physique sans onde magique")
		if id == "percee": assert_has(fx.emitted, "estoc")
		if id == "balayage":
			assert_has(fx.emitted, "trainee")
			assert_has(fx.emitted, "poussiere")
		assert_eq(original, d.plan_of({"uid": "kame", "technique": id}), "plan partagé intact")
	var old_stage := d.stage
	d.stage = BattleStage2D.new()
	add_child_autofree(d.stage)
	d._motion_id = "balayage"
	var original := d.plan_of({"uid": "kame", "technique": "balayage"})
	assert_eq(AuthoredDuel3D.plan(d, original, "kame"), original, "2D inchangée")
	d.stage = old_stage
