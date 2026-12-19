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

func test_sustained_guard_is_not_an_extreme_lunge_or_a_crouched_impact_pose() -> void:
	var d:=make_duel()
	var figure: Node3D=d.stage.figure("kame")
	var body:=AuthoredCombat3D.body(figure)
	var clip:=body.player.get_animation(AdultSpearClips3D.prepare(body))
	var height:=float(figure.get_meta("taille",1.78))
	for time in [0.0,clip.length*.25,clip.length*.5,clip.length]:
		var pose:=CombatArmPose.sample(clip,body.skeleton,time)
		var left:=body.skeleton.to_global(pose[DialoguePose.bone_of(body.skeleton,"LeftFoot")].origin)
		var right:=body.skeleton.to_global(pose[DialoguePose.bone_of(body.skeleton,"RightFoot")].origin)
		var hips:=body.skeleton.to_global(pose[DialoguePose.bone_of(body.skeleton,"Hips")].origin)
		var head:=body.skeleton.to_global(pose[DialoguePose.bone_of(body.skeleton,"Head")].origin)
		assert_lt(left.distance_to(right),height*.45,"base stable sans grand écart permanent")
		assert_gt(hips.y-figure.global_position.y,height*.36,"bassin disponible pour absorber un coup")
		assert_gt(head.y-figure.global_position.y,height*.75,"garde redressée hors de l’impact")

func test_upright_stance_does_not_replace_weapon_fingers_with_relaxed_idle_hands() -> void:
	var d:=make_duel()
	var body:=AuthoredCombat3D.body(d.stage.figure("kame"))
	var source_name:=BattleGuardPose.prepare(str(AdultSpearClips3D.data().source_usage),body.player,body.skeleton)
	var source:=body.player.get_animation(source_name)
	var clip:=body.player.get_animation(AdultSpearClips3D.prepare(body))
	var checked:=0
	var hands: Dictionary={}
	for i in clip.get_track_count():
		var path:=clip.track_get_path(i)
		var bone:=str(path.get_concatenated_subnames())
		if clip.track_get_type(i)!=Animation.TYPE_ROTATION_3D or not "Hand" in bone or bone.ends_with("Hand"): continue
		var original:=source.find_track(path,Animation.TYPE_ROTATION_3D)
		if original<0: continue
		var held:=source.rotation_track_interpolate(original,0)
		for t in [0.0,clip.length*.5,clip.length]:
			assert_gt(absf(held.dot(clip.rotation_track_interpolate(i,t))),.9999,
				"la fermeture existante des doigts reste celle de l'arme : "+bone)
		checked+=1
		hands["Left" if "Left" in bone else "Right"]=true
	assert_gte(checked,6,"contrôler les six pistes de doigts présentes dans ce rig")
	assert_eq(hands.size(),2,"contrôler les deux mains, pas seulement un poignet")
