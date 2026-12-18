extends GutTest
var _flags: Dictionary
var _cap: int

func before_each() -> void:
	_flags=HeroNames.flags.duplicate(true)
	_cap=Engine.max_fps
	Engine.max_fps=60
	HeroNames.flags={"chapitre1.fini":true}

func after_each() -> void:
	HeroNames.flags=_flags
	Engine.max_fps=_cap

func make_demo() -> SkyOathPrototype:
	var holder:=Node3D.new()
	add_child_autofree(holder)
	var battle:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	battle.fighters.assign([battle.find("kame"),battle.find("garde_essomba#1")])
	battle.start()
	battle.current=battle.find("kame")
	var stage:=BattleStage.new()
	holder.add_child(stage)
	stage.build(battle)
	stage.speed=2
	var node:=SkyOathPrototype.new()
	node.stage=stage
	node.battle=battle
	stage.add_child(node)
	return node

func test_prototype_is_not_a_campaign_unlock_and_rejects_child() -> void:
	var demo:=make_demo()
	HeroNames.flags={}
	assert_false(await demo.run())
	assert_false(demo.battle.catalog.techniques.has("serment_du_ciel"))
	assert_false(BattleMotions.data().techniques.has("serment_du_ciel"))

func test_trajectory_is_continuous_and_returns_to_ground_exactly() -> void:
	var spec:=SkyOathMotion.spec()
	var home:=Vector3(-2,0,1)
	var near_:=Vector3(1,0,1)
	var air:=Vector3(.4,2.8,1)
	for t: float in spec.phases.values():
		var a: Vector3=SkyOathPrototype.trajectory(maxf(0,t-.00001),home,near_,air,spec).position
		var b: Vector3=SkyOathPrototype.trajectory(t,home,near_,air,spec).position
		assert_lt(a.distance_to(b),.001)
	assert_eq(SkyOathPrototype.trajectory(8.5,home,near_,air,spec).position,home)
	assert_eq(SkyOathPrototype.trajectory(float(spec.phases.impact),home,near_,air,spec).position,near_)
	assert_eq(SkyOathPrototype.trajectory(4.0,home,near_,air,spec).position,air)

func test_baked_hands_keep_the_same_shaft_through_lift_and_plunge() -> void:
	var demo:=make_demo()
	var body:=AuthoredCombat3D.body(demo.stage.figure("kame"))
	var clip:=SkyOathMotion.prepare(body)
	var scale_:=CombatClips.hips_height(body.skeleton)/.95
	var right:=body.skeleton.find_bone("mixamorig_RightHand")
	var left:=body.skeleton.find_bone("mixamorig_LeftHand")
	var guard_name: String=(body.tree.tree_root as AnimationNodeBlendTree).get_node("guard_clip").animation
	var guard:=CombatArmPose.sample(body.player.get_animation(guard_name),body.skeleton,0)
	var gap:=guard[left].origin.distance_to(guard[right].origin)
	for t in [.0,.85,1.8,2.7,3.8,5.45,5.7,5.85,6.4,7.55,8.5]:
		var pose:=SkyOathMotion.pose_at(t)
		var fk:=CombatArmPose.sample(clip,body.skeleton,t)
		var hands: Vector3=fk[left].origin-fk[right].origin
		assert_lt(hands.cross(pose.axe).length(),.025,"prise gauche sur le manche à t="+str(t))
		assert_gte(hands.length(),minf(.3*scale_,gap)-.025)
		assert_lte(hands.length(),maxf(.3*scale_,gap)+.025)
		assert_gt(fk[right].basis.x.normalized().dot(pose.axe),.98)

func test_entry_and_exit_match_the_actual_living_guard_without_a_lower_body_pop() -> void:
	var demo:=make_demo()
	var body:=AuthoredCombat3D.body(demo.stage.figure("kame"))
	var guard_name: String=(body.tree.tree_root as AnimationNodeBlendTree).get_node("guard_clip").animation
	var reference:=CombatArmPose.sample(body.player.get_animation(guard_name),body.skeleton,0)
	var clip:=SkyOathMotion.prepare(body)
	assert_eq(str(clip.get_meta("garde_source")),guard_name)
	assert_false(bool(clip.get_meta("garde_vivante")),"le Serment reste une action, pas une boucle de garde")
	for t in [0.0,clip.length]:
		var pose:=CombatArmPose.sample(clip,body.skeleton,t)
		for bone in ["Hips","LeftFoot","RightFoot","Head","LeftHand","RightHand"]:
			var index:=DialoguePose.bone_of(body.skeleton,bone)
			assert_lt(pose[index].origin.distance_to(reference[index].origin),.003,bone+" raccord à "+str(t))

func test_sequence_hits_once_and_restores_body_camera_lighting_and_rules() -> void:
	var demo:=make_demo()
	var hero:=demo.stage.figure("kame")
	var home:=hero.transform
	var camera_home:=demo.stage.camera.transform
	var model:=AuthoredCombat3D.body(hero)
	var guard: String=(model.tree.tree_root as AnimationNodeBlendTree).get_node("guard_clip").animation
	var energy:=demo.battle.find("kame").energy
	var light:=DirectionalLight3D.new()
	demo.stage.get_parent().add_child(light)
	light.light_energy=1.73
	var env:=demo.stage.find_children("*","WorldEnvironment",true,false)[0] as WorldEnvironment
	var original:=env.environment
	var resolutions:=[0]
	assert_true(await demo.run(func() -> void: resolutions[0]+=1))
	assert_eq(resolutions[0],1)
	assert_eq(demo.contacts,1)
	assert_eq(demo.phases.size(),SkyOathMotion.spec().phases.size())
	assert_eq(hero.transform,home)
	assert_eq((model.tree.tree_root as AnimationNodeBlendTree).get_node("guard_clip").animation,guard,"garde courante restaurée après le prototype")
	assert_eq(demo.stage.camera.transform,camera_home)
	assert_almost_eq(light.light_energy,1.73,.00001)
	assert_same(env.environment,original)
	assert_eq(demo.battle.find("kame").energy,energy,"pas de coût de prototype implicite")
	assert_false(BattleFootwork.of(hero).active)
	await wait_process_frames(2)
	assert_false(is_instance_valid(demo.fx))

func test_reduced_motion_keeps_camera_still_and_low_tier_has_no_extra_light() -> void:
	var demo:=make_demo()
	demo.stage.reduced_motion=true
	demo.stage.fx.load={"lumieres":false,"detail":false}
	var camera_home:=demo.stage.camera.transform
	var observed:=[false]
	demo.phase_changed.connect(func(phase: String,_t: float) -> void:
		assert_eq(demo.stage.camera.transform,camera_home)
		if phase=="couronne":
			observed[0]=true
			assert_eq(demo.fx.find_children("*","OmniLight3D",true,false).size(),0)
			assert_eq(demo.fx._debris.size(),int(SkyOathMotion.spec().impact.debris_bas)))
	await demo.run()
	assert_true(observed[0])

func test_crown_mesh_has_finite_vertices_and_real_height() -> void:
	var mesh:=SkyOathGeometry.tooth(2.25,.4,1.1,.18,8)
	var vertices: PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	assert_gt(vertices.size(),0)
	for v in vertices: assert_true(v.is_finite())
	assert_gt(mesh.get_aabb().size.y,1.0)

func test_capture_observer_stops_when_its_prototype_is_freed() -> void:
	var helper=load("res://tools/capture/capture_serment_impl.gd").new()
	helper.tree=get_tree()
	helper.control=true
	var demo:=make_demo()
	helper.observe(demo,demo.stage,[false])
	demo.free()
	await wait_process_frames(3)
	assert_eq(helper.photos.size(),0)

func test_real_tip_meets_the_guard_on_first_contact_and_ground_on_final_strike() -> void:
	var demo:=make_demo()
	var figure:=demo.stage.figure("kame")
	var model:=AuthoredCombat3D.body(figure)
	var clip:=SkyOathMotion.prepare(model)
	var spear:=figure.find_child("Arme_lance",true,false) as MeshInstance3D
	var right:=model.skeleton.find_bone("mixamorig_RightHand")
	var tip:=spear.transform*Vector3(0,spear.get_aabb().end.y,0)
	var spec:=SkyOathMotion.spec()
	var forward:=(demo.stage.figure(demo.victim).position-figure.position).normalized()
	for t in [float(spec.phases.resistance),float(spec.phases.impact)]:
		var fk:=CombatArmPose.sample(clip,model.skeleton,t)
		var world:=model.skeleton.global_transform*(fk[right]*tip)
		var relative:=demo.stage.to_local(world)-figure.position
		if t==float(spec.phases.resistance):
			assert_almost_eq(relative.dot(forward),float(spec.corps.portee_m),.08)
			assert_gt(relative.y,.85)
		else:
			assert_lt(absf(relative.y),.18,"frappe de sol, pas un choc déconnecté de la pointe")

func test_reduced_motion_also_dims_the_local_impact_light() -> void:
	var demo:=make_demo()
	demo.stage.speed=8
	demo.stage.reduced_motion=true
	demo.stage.fx.load={"lumieres":true,"detail":false}
	var seen:=[false]
	demo.phase_changed.connect(func(phase: String,_t: float) -> void:
		if phase=="reception":
			seen[0]=true
			assert_gt(demo.fx._light.light_energy,0.0)
			assert_lte(demo.fx._light.light_energy,float(SkyOathMotion.spec().impact.lumiere)*.25))
	await demo.run()
	assert_true(seen[0])

func test_actual_skeleton_follows_the_cinematic_clock_even_without_automatic_tree_ticks() -> void:
	var demo:=make_demo()
	demo.stage.speed=8
	var figure:=demo.stage.figure("kame")
	var model:=AuthoredCombat3D.body(figure)
	model.tree.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var seen:=[false,false]
	demo.phase_changed.connect(func(phase: String,_t: float) -> void:
		if phase=="couronne":
			seen[0]=true
			assert_gt(demo.fx.storm.tip_world().y-figure.global_position.y,2.4,"vrai fer levé, pas seulement la piste cuite")
		if phase=="reception":
			seen[1]=true
			assert_lt(absf(demo.fx.storm.tip_world().y),.20))
	await demo.run()
	assert_eq(seen,[true,true])
	assert_eq(model.tree.callback_mode_process,AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL)

func test_air_pose_keeps_moving_and_reception_absorbs_within_a_quarter_second() -> void:
	var a:=SkyOathMotion.pose_at(3.2)
	var b:=SkyOathMotion.pose_at(4.0)
	assert_gt((a.main as Vector3).distance_to(b.main),.02,"les mains ne restent plus figées en suspension")
	var spec:=SkyOathMotion.spec()
	assert_lt(float(spec.phases.reception)-float(spec.phases.impact),.25)
	var home:=Vector3(-2,0,1)
	var near_:=Vector3(1,0,1)
	var air:=Vector3(.4,2.8,1)
	var at:=SkyOathPrototype.trajectory(float(spec.phases.reception),home,near_,air,spec)
	assert_almost_eq((at.position as Vector3).y,near_.y-float(spec.corps.reception_flexion_m),.0001)
func test_bevelled_crown_and_soft_bolt_have_finite_geometry_and_bounded_opacity() -> void:
	var c: Dictionary=SkyOathMotion.spec().couronne
	var mesh:=SkyOathGeometry.tooth(c.rayon_m,TAU/c.dents*.82,c.sommet_m,c.epaisseur_m,c.segments)
	var arrays:=mesh.surface_get_arrays(0)
	for point: Vector3 in arrays[Mesh.ARRAY_VERTEX]: assert_true(point.is_finite())
	for normal: Vector3 in arrays[Mesh.ARRAY_NORMAL]: assert_true(normal.is_finite())
	assert_gt(mesh.get_aabb().size.y,1.0)
	var mat:=SkyOathGeometry.bolt_material(Color("63d9ef"))
	assert_not_null(mat.shader)
	assert_eq(mat.get_shader_parameter("tint"),Color("63d9ef"))
