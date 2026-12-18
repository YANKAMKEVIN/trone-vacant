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
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := battle.find("kame")
	battle.fighters.assign([hero])
	hero.techniques.append("cercle_de_lance") # banc seul, aucun déblocage de campagne
	hero.energy = 100
	for i in count:
		var guard := Combatant.from_profile("garde_essomba",
			battle.catalog.fighters.garde_essomba, Combatant.ENEMY, i)
		guard.uid = "garde_essomba#%d" % (i + 1)
		guard.row = "avant" if i < 2 else "arriere"
		guard.max_hp = 900
		guard.hp = 900
		battle.fighters.append(guard)
	battle.start()
	battle.current = hero
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return BattleDirector.new(stage, battle)

func test_circle_has_its_own_preparation_and_crescent_and_keeps_real_targets_and_cost() -> void:
	for count in [1, 4]:
		for speed in [1.0, 2.0]:
			var d := make_director(count)
			d.stage.speed = speed
			var original := d.battle.catalog.technique("cercle_de_lance").duplicate(true)
			var figure := d.stage.figure("kame")
			var home := figure.position
			var targets: Array[String] = []
			var points: Array[Vector3] = []
			for enemy in d.battle.side_of(Combatant.ENEMY):
				targets.append(enemy.uid)
				points.append(d._chest(enemy.uid))
			var action := BattleAction.make("technique", "kame", "cercle_de_lance", targets)
			var plan := d.plan_of(BattleDefense.preview(d.battle, action))
			assert_eq(plan.geste, "incantation")
			assert_eq(plan.trajet, "arc_ancestral")
			var visited: Array[int] = []
			var drift := [0.0]
			var max_arcs := [0]
			var sample := func() -> void:
				drift[0] = maxf(drift[0], figure.position.distance_to(home))
				var arcs := d.fx.get_children().filter(func(n: Node) -> bool: return n is FxSpearArc)
				max_arcs[0] = maxi(max_arcs[0], arcs.size())
				for arc: FxSpearArc in arcs:
					for i in points.size():
						if arc.target.distance_to(points[i]) < .001 and not i in visited: visited.append(i)
			var contacts := [0]
			var hit := func(_a: String, _t: Array, _k: int, _at: int) -> void: contacts[0] += 1
			var resolutions := [0]
			var events: Array[Dictionary] = []
			d.stage.get_tree().process_frame.connect(sample)
			d.impact_reached.connect(hit)
			await d.play(BattleDefense.preview(d.battle, action), [] as Array[Dictionary], func() -> void:
				resolutions[0] += 1
				events.assign(d.battle.perform(action)))
			d.stage.get_tree().process_frame.disconnect(sample)
			d.impact_reached.disconnect(hit)
			assert_eq(resolutions[0], 1)
			assert_eq(contacts[0], 1)
			assert_eq(d.battle.find("kame").energy, 60)
			assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "degats").size(), count)
			assert_eq(visited.size(), count, "un trajet vers chaque vraie cible")
			assert_eq(max_arcs[0], count)
			assert_lt(drift[0], .0001)
			assert_eq(d.battle.catalog.technique("cercle_de_lance"), original)
			assert_false(d.fx.get_children().any(func(n: Node) -> bool: return n is FxSpearArc))

func test_vertical_preparation_keeps_both_grips_and_all_bodies_in_the_group_frame() -> void:
	var d := make_director(4)
	d._motion_id = "cercle_de_lance"
	var model := AuthoredCombat3D.body(d.stage.figure("kame"))
	var tree := model.tree.tree_root as AnimationNodeBlendTree
	assert_eq(String((tree.get_node("guard_clip") as AnimationNodeAnimation).animation),
		"duel_adulte/garde", "garde vivante aussi en groupe")
	SpearProjection3D.warm(d, "kame", d._motion_id)
	var clip := model.player.get_animation("duel_adulte/cercle_de_lance")
	var right := DialoguePose.bone_of(model.skeleton, "RightHand")
	var left := DialoguePose.bone_of(model.skeleton, "LeftHand")
	var max_error := 0.0
	var max_at := 0.0
	for i in int(ceil(clip.length * 120)) + 1:
		var fk := CombatArmPose.sample(clip, model.skeleton, minf(i / 120.0, clip.length))
		var error := (fk[left].origin - fk[right].origin).cross(fk[right].basis.x.normalized()).length()
		if error > max_error:
			max_error = error
			max_at = i / 120.0
	print("PRISE CERCLE ADULTE ecart_m=", max_error, " t=", max_at)
	assert_lt(max_error, .012)
	var targets: Array[String] = []
	for enemy in d.battle.side_of(Combatant.ENEMY): targets.append(enemy.uid)
	var focus := SpearProjection3D.focus(d, "kame", targets, Vector3.ZERO)
	var enemies: Array = []
	for uid in targets: enemies.append(d.stage._body(uid))
	var spear := d.stage.figure("kame").find_child("Arme_lance", true, false) as MeshInstance3D
	for aspect in [16.0 / 9.0, 2340.0 / 1080.0]:
		d.cam.home = BattleFraming.base(d.stage._body("kame"), [], enemies, d.stage.camera_spec(), aspect)
		var frame := d.cam.frame(d.staging.camera_shot("projection_cercle"), focus, d._feet("kame"))
		for c in d.battle.fighters:
			for at: Vector3 in [d._feet(c.uid), d._chest(c.uid), d._feet(c.uid) + Vector3.UP * d._height(c.uid)]:
				var screen := BattleFraming.on_screen(frame, d.stage.camera.fov, aspect, at)
				assert_between(screen.x, .02, .98)
				assert_between(screen.y, .03, .94)
		for t in [.0, .35, .65, .9, 1.5, 1.85]:
			var fk := CombatArmPose.sample(clip, model.skeleton, t)
			var tip := d.stage.to_local(model.skeleton.to_global(fk[right] * spear.transform * Vector3(0, spear.get_aabb().end.y, 0)))
			var screen := BattleFraming.on_screen(frame, d.stage.camera.fov, aspect, tip)
			assert_between(screen.x, .02, .98)
			assert_between(screen.y, .03, .94, "le fer vertical reste dans le cadre")

func test_projection_reactions_work_in_a_group_and_a_terminal_fall_discards_the_pending_profile() -> void:
	var d := make_director(4)
	d._motion_id = "cercle_de_lance"
	d._motion_gesture = "incantation"
	var targets: Array[String] = []
	var homes: Array[Vector3] = []
	for c in d.battle.side_of(Combatant.ENEMY):
		targets.append(c.uid)
		homes.append(d.stage.figure(c.uid).position)
	BattleContact.mark(d, "kame", targets, 0)
	for uid in targets:
		d.stage.play_hit(uid, false, "kame")
		assert_false(d.stage.figure(uid).has_meta("reaction_duel_adulte"))
		assert_not_null(d.stage.figure(uid).get_node_or_null("ReculAdulte"))
	await wait_process_frames(100)
	for i in targets.size():
		assert_almost_eq(d.stage.figure(targets[i]).position, homes[i], Vector3.ONE * .0001)
	BattleContact.mark(d, "kame", targets, 0)
	d.stage.play_fall(targets[0])
	assert_false(d.stage.figure(targets[0]).has_meta("reaction_duel_adulte"), "profil périmé jeté avec la chute")

func test_crescent_stays_face_on_and_lightweight_in_reduced_low_mode_and_excludes_other_models() -> void:
	var d := make_director(1)
	d.fx.load = {"detail": false, "lumieres": false}
	d.fx.reduced_motion = true
	FxSpearArc.emit(d.fx, SpearProjection3D.tip(d, "kame"), d._chest("garde_essomba#1"), Color.WHITE, .25)
	var arc := d.fx.get_node("CroissantAncestral") as FxSpearArc
	assert_eq(arc.shapes.size(), 1)
	arc.advance(.5)
	var eye := (d.fx.to_local(d.stage.camera.global_position) - arc.position).normalized()
	assert_gt(absf(arc.basis.z.normalized().dot(eye)), .99, "croissant de face, jamais sur sa tranche")
	var material := arc.shapes[0].material_override as StandardMaterial3D
	assert_lte(material.albedo_color.a, .301)
	assert_not_null(material.albedo_texture, "même trait peint que les autres effets d'Ekondo")
	await wait_seconds(.35)
	assert_false(d.fx.get_children().any(func(n: Node) -> bool: return n is FxSpearArc))
	var original := d.stage
	d.stage = BattleStage2D.new()
	add_child_autofree(d.stage)
	assert_false(SpearProjection3D.applies(d, "kame", "cercle_de_lance"))

	d.stage = original
	d.battle.find("kame").weapon = "sabre"
	assert_false(SpearProjection3D.applies(d, "kame", "cercle_de_lance"))
	d.battle.find("kame").weapon = "lance"
	AuthoredCombat3D.body(d.stage.figure("kame")).player.set_meta("figure_originale", "kame")
	assert_false(SpearProjection3D.applies(d, "kame", "cercle_de_lance"))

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
		var action := BattleAction.make("technique", "kame", "cercle_de_lance", targets)
		var before := reports.size()
		assert_true(await AttackTurn.new(scene).play(action))
		assert_eq(action.timing, "parfait")
		assert_eq(reports.size(), before + 1)
		assert_eq(scene.impacts.filter(func(e: Dictionary) -> bool: return e.type == "action").size(), 1)
		assert_eq(scene.impacts.filter(func(e: Dictionary) -> bool: return e.type == "degats").size(), 4)
		assert_false(scene.attack_view.is_open())
		assert_almost_eq(d.stage.figure("kame").position, d.stage.home_of("kame").origin, Vector3.ONE * .0001)
