extends GutTest
var _flags: Dictionary
var _cap: int

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	_cap = Engine.max_fps
	Engine.max_fps = 120
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap

func make_director() -> BattleDirector:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := battle.find("kame")
	var guard := battle.find("garde_essomba#1")
	battle.fighters.assign([hero, guard])
	hero.techniques.append("trait_du_pere") # ouvre seulement le témoin ; aucun déblocage de production
	hero.energy = 100
	guard.hp = 900
	guard.max_hp = 900
	battle.start()
	battle.current = hero
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return BattleDirector.new(stage, battle)

func test_only_adult_spear_gets_the_projection_without_mutating_the_catalogue() -> void:
	var d := make_director()
	var tech := d.battle.catalog.technique("trait_du_pere").duplicate(true)
	var plan := d.plan_of({"uid": "kame", "technique": "trait_du_pere"})
	assert_eq(plan.geste, "incantation")
	assert_eq(plan.trajet, "trait_ancestral")
	assert_eq(d.battle.catalog.technique("trait_du_pere"), tech)
	assert_false(SpearProjection3D.applies(d, "kame", "percee"))
	var original_stage := d.stage
	d.stage = BattleStage2D.new()
	add_child_autofree(d.stage)
	assert_false(SpearProjection3D.applies(d, "kame", "trait_du_pere"), "2D inchangée")
	d.stage = original_stage
	d.battle.find("kame").weapon = "sabre"
	assert_false(SpearProjection3D.applies(d, "kame", "trait_du_pere"))
	d.battle.find("kame").weapon = "lance"
	AuthoredCombat3D.body(d.stage.figure("kame")).player.set_meta("figure_originale", "kame")
	assert_false(SpearProjection3D.applies(d, "kame", "trait_du_pere"))

func test_actual_action_projects_from_the_spear_without_approach_and_resolves_once() -> void:
	var d := make_director()
	var f := d.stage.figure("kame")
	var from := f.position
	for speed in [1.0, 2.0]:
		d.stage.speed = speed
		d.battle.current = d.battle.find("kame")
		d.battle.find("kame").energy = 100
		var action := BattleAction.make("technique", "kame", "trait_du_pere", ["garde_essomba#1"])
		var hits := [0]
		var shown := [0]
		var drift := [0.0]
		var samples := [0]
		var impact_frames := [0]
		var charge_frames := [0]
		var charge_power := [0.0]
		var sample := func() -> void:
			drift[0] = maxf(drift[0], f.position.distance_to(from))
			var charge := f.get_node_or_null("ConcentrationLance") as SpearProjectionCharge3D
			if charge != null and not charge.is_queued_for_deletion():
				charge_frames[0] += 1
				assert_lte(charge.clock.elapsed, SpearProjection3D.marker() + .04)
				if not charge.shapes.is_empty():
					charge_power[0] = maxf(charge_power[0], (charge.shapes[0].material_override as StandardMaterial3D).albedo_color.a)
			if d.fx.get_node_or_null("ChocAncestral") != null: impact_frames[0] += 1
			var visual := d.fx.get_node_or_null("TraitAncestral") as FxSpearProjection
			if visual != null and not visual._shapes.is_empty():
				if samples[0] == 0:
					assert_lt(visual.source.distance_to(SpearProjection3D.tip(d, "kame")), 0.06,
						"émission depuis le fer, pas depuis le centre du corps")
				samples[0] += 1
				assert_lt(visual.source.distance_to(SpearProjection3D.tip(d, "kame")), 0.6,
					"source au vrai fer pendant le bref trajet")
		var hit := func(_a: String, _targets: Array, _beat: int, _at: int) -> void: hits[0] += 1
		d.stage.get_tree().process_frame.connect(sample)
		d.impact_reached.connect(hit)
		await d.play(BattleDefense.preview(d.battle, action), [] as Array[Dictionary], func() -> void:
			shown[0] += 1
			var events := d.battle.perform(action)
			assert_eq(events[0].type, "action"))
		d.stage.get_tree().process_frame.disconnect(sample)
		d.impact_reached.disconnect(hit)
		assert_eq(hits[0], 1)
		assert_eq(shown[0], 1)
		assert_eq(d.battle.find("kame").energy, 65)
		assert_lt(drift[0], 0.0001, "aucune traversée ni glissement du porteur")
		assert_gt(samples[0], 0, "vrai projectile joué")
		assert_gt(impact_frames[0], 2, "choc propre joué au vrai contact")
		assert_gt(charge_frames[0], 2, "concentration réellement visible avant émission")
		assert_gt(charge_power[0], .5, "montée lumineuse pilotée par le geste")
		assert_null(f.get_node_or_null("ConcentrationLance"), "aucun résidu de charge après récupération")
		assert_false(BattleFootwork.of(f).active)
		await wait_process_frames(2)
		assert_null(d.fx.get_node_or_null("TraitAncestral"))

func test_projected_gesture_keeps_both_hands_on_the_shaft_and_low_tier_is_lightweight() -> void:
	var d := make_director()
	var body := AuthoredCombat3D.body(d.stage.figure("kame"))
	SpearProjection3D.warm(d, "kame", "trait_du_pere")
	var clip := body.player.get_animation("duel_adulte/trait_du_pere")
	var right := DialoguePose.bone_of(body.skeleton, "RightHand")
	var left := DialoguePose.bone_of(body.skeleton, "LeftHand")
	var max_error := 0.0
	for i in int(ceil(clip.length * 60)) + 1:
		var fk := CombatArmPose.sample(clip, body.skeleton, minf(i / 60.0, clip.length))
		max_error = maxf(max_error, (fk[left].origin - fk[right].origin).cross(
			fk[right].basis.x.normalized()).length())
	assert_lt(max_error, 0.012, "prise à deux mains sur toute la préparation/récupération")
	var visual := FxSpearProjection.new()
	visual.detail = false
	visual.reduced = true
	add_child_autofree(visual)
	visual.play(Vector3.ZERO, Vector3(0, 0, -5), Color.WHITE, 0.2, 1.0)
	await wait_process_frames(2)
	assert_eq(visual._shapes.size(), 1)
	visual.advance(0.5)
	var core := visual._shapes[0]
	var box := core.mesh.get_aabb()
	assert_gt(box.size.x / box.size.y, 15.0, "silhouette de pointe longue et fine")
	assert_lt(core.to_global(Vector3(box.end.x, 0, 0)).distance_to(Vector3(0, 0, -2.5)),
		0.001, "le vrai fer lumineux suit la tête du trajet")
	var material := visual._shapes[0].material_override as StandardMaterial3D
	assert_almost_eq(material.albedo_color.a,
		float(SpearProjection3D.data().trait.alpha_reduit), 0.001)

func test_charge_stops_on_interrupted_gesture_and_low_reduced_has_no_light() -> void:
	var d := make_director()
	d.fx.load = {"detail": false, "lumieres": true}
	d.stage.reduced_motion = true
	SpearProjection3D.play(d, "kame")
	var f := d.stage.figure("kame")
	var charge := f.get_node("ConcentrationLance") as SpearProjectionCharge3D
	assert_eq(charge.shapes.size(), 1)
	assert_null(charge.light)
	await wait_process_frames(4)
	d.stage.play_fall("kame")
	await wait_process_frames(4)
	assert_null(f.get_node_or_null("ConcentrationLance"), "chute prioritaire, aucune lumière orpheline")

func test_ancestral_contact_scales_and_fades_without_covering_the_target_center() -> void:
	var d := make_director()
	d._motion_id = "trait_du_pere"
	d.fx.load = {"detail": false, "lumieres": true}
	d.fx.reduced_motion = true
	assert_true(SpearProjection3D.contact(d, "kame", "garde_essomba#1"))
	var impact := d.fx.get_node("ChocAncestral") as FxSpearImpact
	assert_eq(impact.shapes.size(), 2)
	assert_null(impact.light)
	for shape in impact.shapes:
		assert_gt(shape.position.length(), .2, "centre du buste dégagé")
		var eye := (d.fx.to_local(d.stage.camera.global_position) - impact.position).normalized()
		assert_gt(absf(shape.basis.z.normalized().dot(eye)), .7,
			"fragment lisible de face depuis la vraie caméra, pas sur sa tranche")
	var first := (impact.shapes[0].material_override as StandardMaterial3D).albedo_color.a
	impact.advance(.5)
	assert_lt((impact.shapes[0].material_override as StandardMaterial3D).albedo_color.a, first)
	await wait_seconds(.5)
	assert_null(d.fx.get_node_or_null("ChocAncestral"))
	d._motion_id = "percee"
	assert_false(SpearProjection3D.contact(d, "kame", "garde_essomba#1"))
