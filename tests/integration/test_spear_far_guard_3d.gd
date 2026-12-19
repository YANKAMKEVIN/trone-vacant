extends GutTest
class RecordedScene extends BattleScene:
	var impacts: Array[Dictionary] = []
	func show_impact(events: Array[Dictionary], animate_hits: bool = true) -> void:
		impacts.assign(events)
		super.show_impact(events, animate_hits)

var _flags: Dictionary
var _cap: int

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}
	_cap = Engine.max_fps
	Engine.max_fps = 120

func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap

func make_director(count: int) -> BattleDirector:
	var b := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := b.find("kame")
	b.fighters.assign([hero])
	hero.techniques.append("garde_lointaine")
	hero.energy = 100
	for i in count:
		var guard := Combatant.from_profile("garde_essomba", b.catalog.fighters.garde_essomba, Combatant.ENEMY, i)
		guard.uid = "garde_essomba#%d" % (i + 1)
		guard.row = "avant" if i < 2 else "arriere"
		guard.max_hp = 900
		guard.hp = 900
		b.fighters.append(guard)
	b.start()
	b.current = hero
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(b)
	return BattleDirector.new(stage, b)

func test_one_front_reaches_real_targets_with_one_cost_and_the_existing_initiative_delay() -> void:
	for count in [1, 4]:
		for speed in [1.0, 2.0]:
			var d := make_director(count)
			d.stage.speed = speed
			var hero_home := d.stage.figure("kame").position
			var targets: Array[String] = []
			var before: Dictionary = {}
			for enemy in d.battle.side_of(Combatant.ENEMY):
				targets.append(enemy.uid)
				before[enemy.uid] = [enemy.ready_at, enemy.row, d.stage.figure(enemy.uid).position]
			var action := BattleAction.make("technique", "kame", "garde_lointaine", targets)
			var plan := d.plan_of(BattleDefense.preview(d.battle, action))
			assert_eq(plan.geste, "incantation")
			assert_eq(plan.trajet, "front_royal")
			var maximum := [0, 0]
			var drift := [0.0]
			var visited: Array[String] = []
			var sample := func() -> void:
				drift[0] = maxf(drift[0], d.stage.figure("kame").position.distance_to(hero_home))
				var fronts := d.fx.get_children().filter(func(n: Node) -> bool: return n is FxSpearFront)
				maximum[0] = maxi(maximum[0], fronts.size())
				for front: FxSpearFront in fronts:
					maximum[1] = maxi(maximum[1], front.targets.size())
					for uid in targets:
						if front.targets.has(d._chest(uid)) and not uid in visited: visited.append(uid)
			var resolutions := [0]
			var contacts := [0]
			var events: Array[Dictionary] = []
			var hit := func(_a: String, _t: Array, _k: int, _at: int) -> void: contacts[0] += 1
			d.stage.get_tree().process_frame.connect(sample)
			d.impact_reached.connect(hit)
			await d.play(BattleDefense.preview(d.battle, action), [] as Array[Dictionary], func() -> void:
				resolutions[0] += 1
				events.assign(d.battle.perform(action)))
			d.stage.get_tree().process_frame.disconnect(sample)
			d.impact_reached.disconnect(hit)
			assert_eq(resolutions[0], 1)
			assert_eq(contacts[0], 1)
			assert_eq(maximum, [1, count], "un seul front partagé par les vraies cibles")
			assert_eq(visited.size(), count)
			assert_eq(d.battle.find("kame").energy, 60)
			assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "recul").size(), count)
			assert_lt(drift[0], .0001)
			for uid in targets:
				var enemy := d.battle.find(uid)
				assert_almost_eq(enemy.ready_at - float(before[uid][0]), d.battle.queue.delay(enemy) * .6, .0001)
				assert_eq(enemy.row, before[uid][1], "le recul canonique retarde le tour, sans changer de rang physique")
				assert_lt(d.stage.figure(uid).position.distance_to(before[uid][2]), .0001)
			assert_false(d.fx.get_children().any(func(n: Node) -> bool: return n is FxSpearFront))

func test_transverse_push_keeps_both_hands_on_the_shaft_through_every_intermediate_pose() -> void:
	var d := make_director(4)
	d._motion_id = "garde_lointaine"
	SpearProjection3D.warm(d, "kame", d._motion_id)
	var model := AuthoredCombat3D.body(d.stage.figure("kame"))
	var clip := model.player.get_animation("duel_adulte/garde_lointaine")
	var tracks := CombatArmPose._tracks(clip)
	var right := DialoguePose.bone_of(model.skeleton, "RightHand")
	var left := DialoguePose.bone_of(model.skeleton, "LeftHand")
	var gap := float(AdultSpearClips3D.data().ecart_mains) * CombatClips.hips_height(model.skeleton) / .95
	var worst := 0.0
	for frame in int(ceil(clip.length * 120)) + 1:
		var t := minf(clip.length, frame / 120.0)
		var pose := CombatArmPose.poses(clip, model.skeleton, tracks, t)
		var axis: Vector3 = AdultSpearClips3D.pose_at(SpearProjection3D.data(d._motion_id).geste, t).axe
		worst = maxf(worst, (pose[left].origin - pose[right].origin - axis * gap).length())
	print("GARDE LOINTAINE prise_max_m=", worst)
	assert_lt(worst, .012)
	assert_almost_eq(clip.length, 1.7, .001)
	assert_almost_eq(SpearProjection3D.marker(d._motion_id), .82, .001)

	var targets: Array[String] = []
	var enemies: Array = []
	for enemy in d.battle.side_of(Combatant.ENEMY):
		targets.append(enemy.uid)
		enemies.append(d.stage._body(enemy.uid))
	var focus := SpearProjection3D.focus(d, "kame", targets, Vector3.ZERO)
	for aspect in [16.0 / 9.0, 2340.0 / 1080.0]:
		d.cam.home = BattleFraming.base(d.stage._body("kame"), [], enemies, d.stage.camera_spec(), aspect)
		var frame := d.cam.frame(d.staging.camera_shot("projection_garde"), focus, d._feet("kame"))
		for c in d.battle.fighters:
			for at: Vector3 in [d._feet(c.uid), d._chest(c.uid), d._feet(c.uid) + Vector3.UP * d._height(c.uid)]:
				var uv := BattleFraming.on_screen(frame, d.stage.camera.fov, aspect, at)
				assert_between(uv.x, .02, .98)
				assert_between(uv.y, .03, .94)

func test_reduced_low_front_keeps_actual_endpoints_and_cleans_up_without_extra_lights() -> void:
	var d := make_director(1)
	d.fx.reduced_motion = true
	d.fx.load = {"detail": false, "lumieres": false, "particules": .3}
	var source := Vector3(1, 1, 1)
	var target := Vector3(0, 1, -3)
	FxSpearFront.emit(d.fx, source, target, .3)
	await get_tree().process_frame
	var node := d.fx.get_node("FrontRoyal") as FxSpearFront
	assert_eq(node.shapes.size(), 1)
	assert_eq(node.endpoints(0)[0], source)
	assert_eq(node.endpoints(1)[0], target)
	node.advance(.5)
	assert_lte((node.shapes[0].material_override as StandardMaterial3D).albedo_color.a, .300001)
	assert_false(node.get_children().any(func(n: Node) -> bool: return n is Light3D))
	await wait_seconds(.4)
	assert_null(d.fx.get_node_or_null("FrontRoyal"))

func test_actual_offensive_window_judges_one_group_contact_at_both_speeds() -> void:
	var d := make_director(4)
	var scene := RecordedScene.new()
	autofree(scene) # ne pas lancer la boucle de campagne
	scene.battle = d.battle
	scene.stage = d.stage
	scene.director = d
	scene.autoplay = false
	scene.defense_mode = "normale"
	scene.hud = BattleHud.new()
	add_child_autofree(scene.hud)
	scene.hud.setup(d.battle, d.stage)
	scene.attack_view = AttackWindow.new()
	add_child_autofree(scene.attack_view)
	d.impact_reached.connect(func(_a: String, _targets: Array, _beat: int, _at: int) -> void:
		scene.attack_view.press())
	var reports: Array[Dictionary] = []
	scene.attack_view.judged.connect(func(report: Dictionary) -> void: reports.append(report))
	var targets: Array[String] = []
	for enemy in d.battle.side_of(Combatant.ENEMY): targets.append(enemy.uid)
	for speed in [1.0, 2.0]:
		d.stage.speed = speed
		d.battle.current = d.battle.find("kame")
		d.battle.find("kame").energy = 100
		var action := BattleAction.make("technique", "kame", "garde_lointaine", targets)
		var before := reports.size()
		assert_true(await AttackTurn.new(scene).play(action))
		assert_eq(action.timing, "parfait")
		assert_eq(reports.size(), before + 1)
		assert_eq(scene.impacts.filter(func(e: Dictionary) -> bool: return e.type == "action").size(), 1)
		assert_eq(scene.impacts.filter(func(e: Dictionary) -> bool: return e.type == "degats").size(), 4)
		assert_eq(scene.impacts.filter(func(e: Dictionary) -> bool: return e.type == "recul").size(), 4)
		assert_false(scene.attack_view.is_open())
		assert_almost_eq(d.stage.figure("kame").position, d.stage.home_of("kame").origin, Vector3.ONE * .0001)


func test_front_rounds_the_two_ranks_and_keeps_its_painted_geometry_between_frames() -> void:
	var d := make_director(4)
	for enemy in d.battle.side_of(Combatant.ENEMY):
		FxSpearFront.emit(d.fx, Vector3(0,1,0), d._chest(enemy.uid), 1.0)
	await get_tree().process_frame
	var front := d.fx.get_node("FrontRoyal") as FxSpearFront
	front.advance(.5)
	var mesh := front.shapes[0].mesh as ArrayMesh
	var vertices: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	assert_gt(vertices.size(), 32, "un front courbe, pas six sommets en zigzag")
	assert_not_null((front.shapes[0].material_override as StandardMaterial3D).albedo_texture)
	var texture_uv: PackedVector2Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	assert_eq(texture_uv.size(), vertices.size())
	for k in [.25,.75,.9]:
		front.advance(k)
		assert_eq(front.shapes[0].mesh.get_instance_id(), mesh.get_instance_id())
		assert_eq(mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX], vertices, "aucune reconstruction par image")
		for i in front.targets.size(): assert_almost_eq(front.to_global(front.targets[i]-front.source),
			front.endpoints(k)[i], Vector3.ONE*.0001)
	for target in front.targets: assert_true(front.contains(target),"les deux rangs sont dans la vraie zone")
	assert_false(front.contains(front.source-Vector3.UP*10))
	for k in [.25,.75,.9]:
		for target in front.endpoints(k): assert_true(front.contains(target,k))
	var centers: Array[Vector3] = []
	for j in range(0,vertices.size(),2): centers.append((vertices[j]+vertices[j+1])*.5)
	for j in range(1,centers.size()-1):
		var before := (centers[j]-centers[j-1]).normalized()
		var after := (centers[j+1]-centers[j]).normalized()
		assert_gt(before.dot(after),.99,"le front ne se plie pas entre les deux rangs")
	await wait_seconds(1.05)


func test_royal_front_is_still_visible_at_arrival_without_delaying_the_contact() -> void:
	var d := make_director(1)
	for rate in [1.0,2.0]:
		d.fx.speed = rate
		var operation := [false]
		_arrive(d.fx,operation)
		await get_tree().process_frame
		var node := d.fx.get_node("FrontRoyal") as FxSpearFront
		node.advance(1.0)
		assert_gt((node.shapes[0].material_override as StandardMaterial3D).albedo_color.a,.3)
		while not operation[0]: await get_tree().process_frame
		assert_almost_eq(node.progress,1.0,.0001,"fin du trajet au retour de l’émission")
		assert_true(is_instance_valid(node),"le front ne disparaît pas avant le contact")
		assert_eq(String(node.name),"FrontRoyalExtinction")
		await wait_seconds(.2/rate)
		assert_false(is_instance_valid(node),"aucun résidu permanent")

func _arrive(fx: BattleFx,done: Array) -> void:
	await FxSpearFront.emit(fx,Vector3(1,1,1),Vector3(0,1,-3),.3)
	done[0] = true
