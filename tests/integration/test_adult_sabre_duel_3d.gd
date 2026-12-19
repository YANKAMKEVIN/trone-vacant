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

func make_director() -> BattleDirector:
	var b := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := b.find("kame")
	var guard := b.find("garde_essomba#1")
	hero.weapon = "sabre"
	hero.energy = 30
	guard.hp = 900
	guard.max_hp = 900
	b.fighters.assign([hero, guard])
	b.start()
	b.current = hero
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(b)
	return BattleDirector.new(stage, b)

func test_crossed_cuts_have_opposite_blade_paths_and_a_live_one_handed_guard() -> void:
	var d := make_director()
	var figure := d.stage.figure("kame")
	var model := AuthoredCombat3D.body(figure)
	var weapon := figure.find_child("Arme_sabre", true, false) as MeshInstance3D
	var right := DialoguePose.bone_of(model.skeleton, "RightHand")
	assert_true(model.living_guard(AdultSabreDuel3D.guard(model)))
	assert_true(AdultSabreDuel3D.matches(d.stage, d.battle))
	for beat in 2:
		var clip := model.player.get_animation(AdultSabreDuel3D.prepare(model, beat))
		var points: Array[Vector3] = []
		for t in [AdultSabreDuel3D.marker(beat) - .04, AdultSabreDuel3D.marker(beat) + .04]:
			var pose := CombatArmPose.sample(clip, model.skeleton, t)
			points.append(model.skeleton.to_global(pose[right] * weapon.transform * Vector3(0, weapon.get_aabb().end.y, 0)))
		var vertical := points[1].y - points[0].y
		assert_lt(vertical, -.02, "taille descendante") if beat == 0 else assert_gt(vertical, .02, "revers montant")
	assert_gt(AdultSabreDuel3D.reach(figure), .4)

func test_warming_both_cuts_does_not_replace_the_live_sabre_guard_with_conversation_idle() -> void:
	var d := make_director()
	var model := AuthoredCombat3D.body(d.stage.figure("kame"))
	var guard := AdultSabreDuel3D.guard(model)
	var action := BattleAction.make("technique", "kame", "frapper_sabre", ["garde_essomba#1"])
	BattleMotionWarm.action(d, d.plan_of(BattleDefense.preview(d.battle, action)), "kame", "", ["garde_essomba#1"])
	var root := model.tree.tree_root as AnimationNodeBlendTree
	assert_true(model.battle_guard)
	assert_eq(String((root.get_node("guard_clip") as AnimationNodeAnimation).animation), guard)
	assert_true(model.living_guard(guard))

func test_late_followup_starts_from_the_actual_previous_pose_instead_of_snapping_to_a_fixed_guard() -> void:
	var d := make_director()
	var model := AuthoredCombat3D.body(d.stage.figure("kame"))
	var first := AdultSabreDuel3D.prepare(model, 0)
	var second := AdultSabreDuel3D.prepare(model, 1)
	for elapsed in [.43, .55, .7]:
		var old := CombatArmPose.sample(model.player.get_animation(first), model.skeleton, elapsed)
		var bridge := AdultSabreDuel3D.bridge(model, second, first, elapsed)
		var current := CombatArmPose.sample(model.player.get_animation(bridge), model.skeleton, 0)
		for part in ["Hips", "Spine2", "RightHand", "LeftHand", "RightFoot", "LeftFoot"]:
			var index := DialoguePose.bone_of(model.skeleton, part)
			assert_lt(current[index].origin.distance_to(old[index].origin), .0001)
			assert_lt(current[index].basis.get_rotation_quaternion().angle_to(old[index].basis.get_rotation_quaternion()), .001)

func test_two_real_offensive_windows_two_contacts_and_one_resolution_at_both_speeds() -> void:
	for speed in [1.0, 2.0]:
		var d := make_director()
		d.stage.speed = speed
		var scene := RecordedScene.new()
		autofree(scene)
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
		var contacts := [0]
		var distances: Array[float] = []
		var placements: Array[Vector3] = []
		var on_contact := func(_a: String, _targets: Array, _beat: int, _at: int) -> void:
			contacts[0] += 1
			placements.append(d.stage.figure("kame").position)
			var sword := d.stage.figure("kame").find_child("Arme_sabre", true, false) as MeshInstance3D
			var target := d.stage.to_global(d._chest("garde_essomba#1"))
			var near := sword.to_global(Vector3(0, .13, 0))
			var far := sword.to_global(Vector3(0, sword.get_aabb().end.y, 0))
			distances.append(target.distance_to(Geometry3D.get_closest_point_to_segment(target, near, far)))
			scene.attack_view.press()
		d.impact_reached.connect(on_contact)
		var painted: Dictionary = {}
		for mesh: MeshInstance3D in d.stage.figure("kame").find_children("*", "MeshInstance3D", true, false):
			if not mesh.name.begins_with("Arme_"): painted[mesh] = mesh.material_overlay
		var erased := [false]
		var observe_paint := func() -> void:
			for mesh: MeshInstance3D in painted:
				if mesh.material_overlay != painted[mesh]: erased[0] = true
		get_tree().process_frame.connect(observe_paint)
		var action := BattleAction.make("technique", "kame", "frapper_sabre", ["garde_essomba#1"])
		assert_true(await AttackTurn.new(scene).play(action))
		d.impact_reached.disconnect(on_contact)
		get_tree().process_frame.disconnect(observe_paint)
		assert_false(erased[0], "les deux vrais timings parfaits ne blanchissent jamais le corps")
		assert_eq(action.timing, "parfait,parfait")
		assert_eq(contacts[0], 2)
		assert_eq(scene.impacts.filter(func(e: Dictionary) -> bool: return e.type == "action").size(), 1)
		assert_eq(scene.impacts.filter(func(e: Dictionary) -> bool: return e.type == "degats").size(), 2)
		assert_eq(d.battle.find("kame").energy, 45)
		assert_almost_eq(d.stage.figure("kame").position, d.stage.home_of("kame").origin, Vector3.ONE * .0001)
		print("SABRE contacts_m=", distances, " placements=", placements)
		assert_lt(placements[0].distance_to(placements[1]), .0001, "pas de seconde approche entre les deux coupes")
		for distance in distances: assert_lt(distance, .25, "la lame doit vraiment atteindre le torse")
		assert_false(scene.attack_view.is_open())

func test_child_lance_masse_and_painted_combat_keep_their_own_presentations() -> void:
	var d := make_director()
	d.battle.find("kame").weapon = "lance"
	assert_false(AdultSabreDuel3D.matches(d.stage, d.battle))
	d.battle.find("kame").weapon = "masse"
	assert_false(AdultSabreDuel3D.matches(d.stage, d.battle))
	d.battle.find("kame").weapon = "sabre"
	var painted := BattleStage2D.new()
	add_child_autofree(painted)
	assert_false(AdultSabreDuel3D.matches(painted, d.battle))
	HeroNames.flags = {}
	var child := make_director()
	assert_false(AdultSabreDuel3D.matches(child.stage, child.battle))

func test_contact_camera_separates_the_two_actual_torsos_and_keeps_both_feet_visible() -> void:
	var d := make_director()
	d._motion_id = "frapper_sabre"
	await BattleApproach.warmed(d.stage)
	await BattleApproach.close(d,"kame","garde_essomba#1","melee")
	var figure := d.stage.figure("kame")
	var model := AuthoredCombat3D.body(figure)
	var guard := d.stage.figure("garde_essomba#1")
	var other := BattleEquipment.skeleton_of(guard)
	var shot := d.cam.frame(d.staging.camera_shot("sabre_croise"),
		d._focus("melee","kame","garde_essomba#1"),figure.position)
	for beat in 2:
		var clip := model.player.get_animation(AdultSabreDuel3D.prepare(model,beat))
		var fk := CombatArmPose.sample(clip,model.skeleton,AdultSabreDuel3D.marker(beat))
		var lead := d.stage.to_local(model.skeleton.to_global(fk[DialoguePose.bone_of(model.skeleton,"Spine2")].origin))
		var target := d.stage.to_local(other.to_global(other.get_bone_global_pose(DialoguePose.bone_of(other,"Spine2")).origin))
		for aspect in [16.0/9.0,2340.0/1080.0]:
			var a := BattleFraming.on_screen(shot,d.stage.camera.fov,aspect,lead)
			var b := BattleFraming.on_screen(shot,d.stage.camera.fov,aspect,target)
			print("SABRE séparation_torses=",absf(a.x-b.x)," aspect=",aspect)
			assert_gt(absf(a.x-b.x),.075,"le dos de Kamé ne masque pas le torse du garde")
			for part in ["LeftFoot","RightFoot","Head"]:
				for point in [d.stage.to_local(model.skeleton.to_global(fk[DialoguePose.bone_of(model.skeleton,part)].origin)),
					d.stage.to_local(other.to_global(other.get_bone_global_pose(DialoguePose.bone_of(other,part)).origin))]:
					var screen := BattleFraming.on_screen(shot,d.stage.camera.fov,aspect,point)
					assert_between(screen.x,.02,.98)
					assert_between(screen.y,.03,.94)
