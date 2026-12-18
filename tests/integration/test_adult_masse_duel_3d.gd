extends GutTest
class RecordedScene extends BattleScene:
	var impacts: Array[Dictionary] = []
	func show_impact(events: Array[Dictionary], animate_hits: bool = true) -> void:
		impacts.assign(events)
		super.show_impact(events, animate_hits)

var _cap: int
var _flags: Dictionary

func before_each() -> void:
	_cap = Engine.max_fps
	Engine.max_fps = 120
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap

func make_director() -> BattleDirector:
	var b := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := b.find("kame")
	var guard := b.find("garde_essomba#1")
	hero.weapon = "masse"
	hero.energy = 100
	guard.hp = 900
	guard.max_hp = 900
	b.fighters.assign([hero, guard])
	b.start()
	b.current = hero
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(b)
	return BattleDirector.new(stage, b)

func test_real_mass_shaft_keeps_both_grips_during_guard_and_all_three_gestures() -> void:
	var d := make_director()
	var f := d.stage.figure("kame")
	var model := AuthoredCombat3D.body(f)
	var mesh := f.find_child("Arme_masse", true, false) as MeshInstance3D
	var right := DialoguePose.bone_of(model.skeleton, "RightHand")
	var left := DialoguePose.bone_of(model.skeleton, "LeftHand")
	var clips: Array[String] = [AdultMasseDuel3D.guard(model)]
	for id in AdultMasseDuel3D.IDS: clips.append(AdultMasseDuel3D.prepare(model, id))
	assert_true(model.living_guard(clips[0]))
	for name in clips:
		var clip := model.player.get_animation(name)
		var worst := 0.0
		var when := 0.0
		for frame in int(ceil(clip.length * 120)) + 1:
			var t := minf(clip.length, frame / 120.0)
			var pose := CombatArmPose.sample(clip, model.skeleton, t)
			var actual := pose[right] * mesh.transform
			var axis := actual.basis.y.normalized()
			var error := (pose[left].origin - actual.origin).cross(axis).length()
			if error > worst:
				worst = error
				when = t
		print("MASSE prise_m=",worst," clip=",name," t=",when)
		assert_lt(worst,.012,"les deux mains restent sur le vrai manche")

func test_actual_mass_head_meets_the_torso_and_the_pendulum_differs_from_the_downward_strikes() -> void:
	var d := make_director()
	var f := d.stage.figure("kame")
	var model := AuthoredCombat3D.body(f)
	var mesh := f.find_child("Arme_masse", true, false) as MeshInstance3D
	var hand := DialoguePose.bone_of(model.skeleton, "RightHand")
	var goal := d._feet("garde_essomba#1")
	var origin := f.position
	var direction := (goal-origin).normalized()
	f.rotation.y = atan2(-direction.x,-direction.z)
	for id in AdultMasseDuel3D.IDS:
		f.position = goal-direction*AdultMasseDuel3D.reach(f,id)
		var clip := model.player.get_animation(AdultMasseDuel3D.prepare(model,id))
		var at := AdultMasseDuel3D.marker(id)
		var pose := CombatArmPose.sample(clip,model.skeleton,at)
		var head := model.skeleton.to_global(pose[hand]*mesh.transform*AdultMasseDuel3D.head_local())
		var distance := head.distance_to(d.stage.to_global(d._chest("garde_essomba#1")))
		print("MASSE contact_m=",distance," id=",id," centre=",head)
		assert_lt(distance,.25,"la vraie tête de masse atteint le torse")
		var enemy:=GuardLivingDuel3D.body(d.stage.figure("garde_essomba#1"))
		var actual:=enemy.skeleton.to_global(enemy.skeleton.get_bone_global_pose(DialoguePose.bone_of(enemy.skeleton,"Spine2")).origin)
		print("MASSE torse réel_m=",head.distance_to(actual)," torse=",actual)
		assert_lt(head.distance_to(actual),.25,"contact sur le vrai buste redressé, pas sa hauteur nominale")
		var before := CombatArmPose.sample(clip,model.skeleton,at-.06)
		var after := CombatArmPose.sample(clip,model.skeleton,at+.06)
		var movement: Vector3 = (after[hand]*mesh.transform*AdultMasseDuel3D.head_local()) \
			-(before[hand]*mesh.transform*AdultMasseDuel3D.head_local())
		if id == "coup_de_tambour": assert_gt(absf(movement.x),.08,"arc pendulaire latéral")
		else: assert_lt(movement.y,-.06,"écrasement descendant")
	f.position = origin

func test_mass_presentation_does_not_change_the_canonical_techniques() -> void:
	var d := make_director()
	for id in AdultMasseDuel3D.IDS:
		var original := d.battle.catalog.technique(id).duplicate(true)
		var plan := AdultMasseDuel3D.plan(d,"kame",id,d.staging.plan_for(id,original,"masse"))
		assert_eq(plan.geste,"melee")
		assert_eq(d.battle.catalog.technique(id),original)
	assert_true(AdultMasseDuel3D.matches(d.stage,d.battle))
	d.battle.find("kame").weapon = "sabre"
	assert_false(AdultMasseDuel3D.matches(d.stage,d.battle))
	var painted := BattleStage2D.new()
	add_child_autofree(painted)
	assert_false(AdultMasseDuel3D.matches(painted,d.battle))

func test_real_mass_turn_keeps_costs_contact_recovery_and_burst_at_both_speeds() -> void:
	for speed in [1.0,2.0]:
		for id in AdultMasseDuel3D.IDS:
			var d := make_director()
			d.stage.speed = speed
			d.battle.find("kame").techniques.append(id)
			var scene := RecordedScene.new()
			autofree(scene)
			scene.battle = d.battle
			scene.stage = d.stage
			scene.director = d
			scene.autoplay = false
			scene.defense_mode = "normale"
			scene.hud = BattleHud.new()
			add_child_autofree(scene.hud)
			scene.hud.setup(d.battle,d.stage)
			scene.attack_view = AttackWindow.new()
			add_child_autofree(scene.attack_view)
			var contacts := [0]
			var distances: Array[float] = []
			var torsos: Array[float] = []
			var kinds: Array[String] = []
			var on_contact := func(_actor: String,_targets: Array,_beat: int,_at: int) -> void:
				contacts[0] += 1
				var impacts:=d.fx.get_children().filter(func(n: Node) -> bool: return n is FxMasseImpact)
				kinds.append((impacts.back() as FxMasseImpact).kind if not impacts.is_empty() else "absent")
				var mesh := d.stage.figure("kame").find_child("Arme_masse",true,false) as MeshInstance3D
				distances.append(mesh.to_global(AdultMasseDuel3D.head_local()).distance_to(
					d.stage.to_global(d._chest("garde_essomba#1"))))
				var enemy:=GuardLivingDuel3D.body(d.stage.figure("garde_essomba#1"))
				var torso:=enemy.skeleton.to_global(enemy.skeleton.get_bone_global_pose(DialoguePose.bone_of(enemy.skeleton,"Spine2")).origin)
				torsos.append(mesh.to_global(AdultMasseDuel3D.head_local()).distance_to(torso))
				scene.attack_view.press()
			d.impact_reached.connect(on_contact)
			var saved := DataFile.load_dict(AdultSpearReactions3D.PATH).duplicate(true)
			var action := BattleAction.make("technique","kame",id,["garde_essomba#1"])
			assert_true(await AttackTurn.new(scene).play(action),id)
			d.impact_reached.disconnect(on_contact)
			assert_eq(action.timing,"parfait")
			assert_eq(contacts[0],1)
			assert_eq(kinds,[str(AdultMasseDuel3D.data()[id].plan.impact[0])])
			assert_eq(scene.impacts.filter(func(e: Dictionary) -> bool: return e.type=="action").size(),1)
			assert_eq(scene.impacts.filter(func(e: Dictionary) -> bool: return e.type=="degats").size(),1)
			assert_eq(d.battle.find("kame").energy,100 if id=="frapper_masse" else 70)
			assert_eq(d.stage.figure("kame").get_meta("trajet_combat"),"bond_retrait")
			assert_almost_eq(d.stage.figure("kame").position,d.stage.home_of("kame").origin,Vector3.ONE*.0001)
			assert_almost_eq(d.stage.figure("garde_essomba#1").position,
				d.stage.home_of("garde_essomba#1").origin,Vector3.ONE*.0001)
			assert_eq(DataFile.load_dict(AdultSpearReactions3D.PATH),saved,"aucun profil temporaire dans les données partagées")
			print("MASSE réelle ",id," ×",speed," contact_m=",distances)
			for distance in distances: assert_lt(distance,.25)
			for distance in torsos: assert_lt(distance,.25,"la vraie action rencontre le buste redressé")
			assert_null(d.stage.figure("kame").get_node_or_null("GesteAdulte"),"récupération terminée")

func test_mass_contact_cameras_keep_real_feet_heads_and_raised_weapon_in_landscape() -> void:
	var d := make_director()
	var figure := d.stage.figure("kame")
	var model := AuthoredCombat3D.body(figure)
	var mesh := figure.find_child("Arme_masse",true,false) as MeshInstance3D
	for id in AdultMasseDuel3D.IDS:
		d._motion_id = id
		var plan := d.plan_of({"uid":"kame","technique":id})
		assert_eq(plan.camera,AdultMasseDuel3D.data()[id].plan.camera)
		await BattleApproach.warmed(d.stage)
		await BattleApproach.close(d,"kame","garde_essomba#1","melee")
		var frame := d.cam.frame(d.staging.camera_shot(plan.camera),
			d._focus("melee","kame","garde_essomba#1"),figure.position)
		var clip := model.player.get_animation(AdultMasseDuel3D.prepare(model,id))
		var contact_pose:=CombatArmPose.sample(clip,model.skeleton,AdultMasseDuel3D.marker(id))
		var torso:=d.stage.to_local(model.skeleton.to_global(contact_pose[DialoguePose.bone_of(model.skeleton,"Spine2")].origin))
		var enemy:=GuardLivingDuel3D.body(d.stage.figure("garde_essomba#1"))
		var other:=d.stage.to_local(enemy.skeleton.to_global(enemy.skeleton.get_bone_global_pose(DialoguePose.bone_of(enemy.skeleton,"Spine2")).origin))
		for aspect in [16.0/9.0,2340.0/1080.0]:
			var a:=BattleFraming.on_screen(frame,d.stage.camera.fov,aspect,torso)
			var b:=BattleFraming.on_screen(frame,d.stage.camera.fov,aspect,other)
			print("MASSE ",id," séparation_torses=",absf(a.x-b.x))
			assert_gt(absf(a.x-b.x),.075,"la cible est dégagée au vrai contact")
		for sample in 21:
			var fk := CombatArmPose.sample(clip,model.skeleton,clip.length*sample/20.0)
			var points: Array[Vector3] = [d.stage.figure("garde_essomba#1").position,
				d.stage.figure("garde_essomba#1").position+Vector3.UP*d._height("garde_essomba#1")]
			for part in ["LeftFoot","RightFoot","Head"]:
				points.append(d.stage.to_local(model.skeleton.to_global(fk[DialoguePose.bone_of(model.skeleton,part)].origin)))
			var hand := DialoguePose.bone_of(model.skeleton,"RightHand")
			points.append(d.stage.to_local(model.skeleton.to_global(fk[hand]*mesh.transform*AdultMasseDuel3D.head_local())))
			for aspect in [16.0/9.0,2340.0/1080.0]:
				for point in points:
					var screen := BattleFraming.on_screen(frame,d.stage.camera.fov,aspect,point)
					assert_between(screen.x,.02,.98,id)
					assert_between(screen.y,.02,.94,id)
		BattleMotionTravel.retreat(d,"kame")
		await BattleApproach.wait_return(d,"kame")


func test_shoulder_chamber_overhead_and_low_pendulum_have_distinct_real_silhouettes() -> void:
	var d:=make_director()
	var figure:=d.stage.figure("kame")
	var model:=AuthoredCombat3D.body(figure)
	var mesh:=figure.find_child("Arme_masse",true,false) as MeshInstance3D
	var points: Array[Vector3]=[]
	var heads: Array[Vector3]=[]
	for row in [["frapper_masse",.55],["fracas",.7],["coup_de_tambour",.52]]:
		var clip:=model.player.get_animation(AdultMasseDuel3D.prepare(model,row[0]))
		var fk:=CombatArmPose.sample(clip,model.skeleton,row[1])
		points.append(figure.to_local(model.skeleton.to_global(fk[DialoguePose.bone_of(model.skeleton,"RightHand")]*mesh.transform*AdultMasseDuel3D.head_local())))
		heads.append(figure.to_local(model.skeleton.to_global(fk[DialoguePose.bone_of(model.skeleton,"Head")].origin)))
	print("MASSE préparations=",points," têtes=",heads)
	assert_gt(absf(points[0].x-heads[0].x),.25,"chambre latérale à l’épaule")
	assert_gt(points[1].y-heads[1].y,.3,"Fracas arme réellement au-dessus de la tête")
	assert_lt(absf(points[1].x-heads[1].x),.2,"Fracas centré au-dessus du corps")
	assert_gt(points[1].y-points[0].y,.25,"préparations qui ne se confondent pas")
	assert_lt(points[2].y-heads[2].y,-.2,"pendule bas avant le Coup de tambour")
