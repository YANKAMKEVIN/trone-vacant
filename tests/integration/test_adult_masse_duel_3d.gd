extends GutTest
var _flags: Dictionary

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags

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
	AdultMasseDuel3D.initial(stage, b) # fabrication : l’intégration moteur est vérifiée séparément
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
