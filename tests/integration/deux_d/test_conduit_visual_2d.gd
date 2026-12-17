extends GutTest


func test_charge_stays_visible_until_consumed_without_moving_the_support() -> void:
	var b := Battle.create(PracticeCatalog.make("conduit"), "pratique", 33)
	var stage := BattleStage2D.new()
	add_child_autofree(stage)
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	stage.build(b)
	var uid := "pilote_porte_conduit"
	var body := SpearDuel2D.sprite(stage, uid)
	var home := stage.figure(uid).transform
	b.tactics.conduit.phase = "charge"
	ConduitVisual2D.sync(stage, b)
	CombatPoses2D.show(body, "garde")
	assert_eq(str(body.get_meta("pose_peinte")), "charge")
	assert_eq(stage.figure(uid).transform, home)
	assert_eq(body.texture.resource_path, "res://assets/deux_d/figures/porte_conduit_combat.webp")
	b.tactics.conduit.phase = "purge"
	ConduitVisual2D.sync(stage, b)
	CombatPoses2D.show(body, "garde")
	assert_eq(str(body.get_meta("pose_peinte")), "garde")
	assert_eq(stage.figure(uid).transform, home)


func test_both_pilot_attacks_reach_the_same_target_from_fixed_roots() -> void:
	var b := Battle.create(PracticeCatalog.make("conduit"), "pratique", 33)
	var stage := BattleStage2D.new()
	add_child_autofree(stage)
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	stage.build(b)
	var uid := "pilote_porte_conduit"
	for pose in ["pointe_seche", "pression_frappe"]:
		var hand := SpearDuel2D.point(stage, uid, "main", pose).x
		var tip := SpearDuel2D.point(stage, uid, "pointe", pose).x
		var target := SpearDuel2D.point(stage, "kame", "cible").x
		assert_between(target, minf(hand, tip), maxf(hand, tip))
		if pose == "pression_frappe":
			assert_lt(absf(target-tip), 0.35, "la poussée ne traverse pas tout le corps")
