extends GutTest
var _flags: Dictionary
var _cap: int
func before_each() -> void:
	_flags=HeroNames.flags.duplicate(true)
	_cap=Engine.max_fps
	Engine.max_fps=120
	HeroNames.flags={"chapitre1.fini":true}
func after_each() -> void:
	HeroNames.flags=_flags
	Engine.max_fps=_cap
func make_duel() -> Dictionary:
	var battle:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	battle.fighters.assign([battle.find("kame"),battle.find("garde_essomba#1")])
	battle.start()
	var stage:=BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return {"battle":battle,"stage":stage}
func test_scope_excludes_child_other_weapons_and_groups() -> void:
	var d:=make_duel()
	assert_true(AdultSpearDuel3D.matches(d.stage,d.battle))
	d.battle.find("kame").weapon="sabre"
	assert_false(AdultSpearDuel3D.matches(d.stage,d.battle))
	d.battle.find("kame").weapon="lance"
	d.battle.fighters.append(Combatant.from_profile("alma",d.battle.catalog.fighters.alma,Combatant.ALLY,1))
	assert_false(AdultSpearDuel3D.matches(d.stage,d.battle))
	HeroNames.flags={}
	var child:=make_duel()
	assert_false(AdultSpearDuel3D.matches(child.stage,child.battle))
func test_guard_keeps_both_hands_on_one_shaft_and_closes_its_loop() -> void:
	var d:=make_duel()
	var model:=AuthoredCombat3D.body(d.stage.figure("kame"))
	var name:=AdultSpearClips3D.prepare(model)
	var clip:=model.player.get_animation(name)
	var right:=DialoguePose.bone_of(model.skeleton,"RightHand")
	var left:=DialoguePose.bone_of(model.skeleton,"LeftHand")
	for t in [.0,.25,.8,1.6,2.4,3.2]:
		var fk:=CombatArmPose.sample(clip,model.skeleton,t)
		var axis:=fk[right].basis.x.normalized()
		assert_lt((fk[left].origin-fk[right].origin).cross(axis).length(),.001)
	assert_true(bool(clip.get_meta("garde_vivante",false)))
	var a:=CombatArmPose.sample(clip,model.skeleton,0)
	var b:=CombatArmPose.sample(clip,model.skeleton,clip.length)
	for i in a.size():
		assert_lt(a[i].origin.distance_to(b[i].origin),.00001)
		assert_gt(absf(a[i].basis.get_rotation_quaternion().dot(b[i].basis.get_rotation_quaternion())),.9999)
func test_real_guard_breathes_without_drifting_root_or_feet() -> void:
	var d:=make_duel()
	var director:=BattleDirector.new(d.stage,d.battle)
	BattleMotionWarm._prepare(director,"kame","percee","estoc",0)
	var body:=AuthoredCombat3D.body(d.stage.figure("kame"))
	var selected: String=((body.tree.tree_root as AnimationNodeBlendTree).get_node("guard_clip") as AnimationNodeAnimation).animation
	assert_eq(selected,"duel_adulte/garde","garde conservée par la préparation réelle")
	await wait_physics_frames(3)  # mesurer la boucle après établissement de la posture
	var figure: Node3D=d.stage.figure("kame")
	var model:=AuthoredCombat3D.body(figure)
	var head:=DialoguePose.bone_of(model.skeleton,"Head")
	var feet: Array[int]=[DialoguePose.bone_of(model.skeleton,"LeftFoot"),DialoguePose.bone_of(model.skeleton,"RightFoot")]
	var home: Transform3D=figure.transform
	var origin:=model.skeleton.get_bone_global_pose(head).origin
	var foot_origins:=feet.map(func(i: int) -> Vector3: return model.skeleton.get_bone_global_pose(i).origin)
	var excursion:=0.0
	for frame in 220:
		await wait_physics_frames(1)
		excursion=maxf(excursion,model.skeleton.get_bone_global_pose(head).origin.distance_to(origin))
		for side in 2: assert_lt(model.skeleton.get_bone_global_pose(feet[side]).origin.distance_to(foot_origins[side]),.001)
	assert_gt(excursion,.004)
	assert_eq(figure.transform,home)
