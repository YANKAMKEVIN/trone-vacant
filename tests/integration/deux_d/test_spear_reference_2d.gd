extends GutTest
## Lance peinte : géométrie du dessin, racine fixe et retour complet avant le tour suivant.

var _flags: Dictionary
var _cap: int


func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {}
	_cap = Engine.max_fps
	Engine.max_fps = 60


func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap


func _stage() -> BattleStage2D:
	var stage := BattleStage2D.new()
	add_child_autofree(stage)
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	stage.build(Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	return stage


func test_each_painted_support_stays_on_the_origin_and_its_shadow() -> void:
	var stage := _stage()
	for uid in ["kame", "garde_essomba#1"]:
		var body := SpearDuel2D.sprite(stage, uid)
		var shade := stage.figure(uid).get_node("OmbrePortee") as Sprite3D
		for pose in CombatPoses2D.POSES:
			CombatPoses2D.show(body, pose)
			var sheet: Dictionary = body.get_meta("planche_combat")
			var drawn := str(sheet.get("repos", pose)) if pose == "garde" else str(pose)
			var foot := SpearReference2D.point(body, "appui", drawn)
			var size := body.texture.get_size() / Vector2(body.hframes, body.vframes)
			var origin := Vector2(foot.x - size.x * 0.5 + body.offset.x,
				size.y * 0.5 - foot.y + body.offset.y)
			assert_lt(origin.length(), 0.01, uid + " : le pied dessiné reste posé")
			assert_eq(shade.offset, body.offset)


func test_guard_thrust_drives_forward_from_his_rear_foot() -> void:
	# Revue native du repeint : ancrer le pied avant comprimait le duel à 0,88 m
	# et la fente reculait le buste. Le pied arrière porte la projection du corps.
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	var hand := SpearReference2D.offset(body, "main", "frappe")
	var tip := SpearReference2D.offset(body, "pointe", "frappe")
	var chest := SpearReference2D.offset(body, "cible", "garde")
	assert_lt(hand.x, chest.x - 0.8, "la main se projette vers Kamé")
	assert_lt(tip.x, -2.0, "la portée inclut la fente depuis le pied arrière")
	var gap := absf(stage.figure("kame").position.x - stage.figure("garde_essomba#1").position.x)
	assert_gt(gap, 1.8, "le rangement du groupe ennemi ne casse pas la portée du duo")
	var limit := RankSpacing2D.side_limit(-1.0, stage.view_half_width(), BattleStage2D.EDGE)
	for uid: String in stage._figures:
		assert_gte(stage.figure(uid).position.x, -limit, "aucun allié repoussé hors écran")
		assert_eq(stage.figure(uid).transform, stage.home_of(uid), "raccord du retour")


func test_the_spear_segment_crosses_the_target_at_the_announced_contact() -> void:
	var stage := _stage()
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var d := BattleDirector.new(stage, battle)
	d.cam.reduced_motion = true
	for pair in [["kame", "garde_essomba#1"], ["garde_essomba#1", "kame"]]:
		var actor := str(pair[0])
		var target := str(pair[1])
		var home := stage.figure(actor).transform
		var seen := [false]
		var on_hit := func(_a: String, _targets: Array, _k: int, _at: int) -> void:
			seen[0] = true
			var body := SpearDuel2D.sprite(stage, actor)
			var sheet: Dictionary = body.get_meta("planche_combat")
			assert_eq(body.frame % (body.hframes * CombatPoses2D.lines(sheet)), int(sheet.gestes.frappe))
			var a := SpearDuel2D.point(stage, actor, "main", "frappe")
			var b := SpearDuel2D.point(stage, actor, "pointe", "frappe")
			var x := SpearDuel2D.point(stage, target, "cible").x
			assert_between(x, minf(a.x, b.x) - 0.05, maxf(a.x, b.x) + 0.05)
			assert_eq(stage.figure(actor).transform, home, "aucune glisse de la racine")
		d.impact_reached.connect(on_hit)
		await d._action(d.plan_of({"uid": actor, "technique": "frapper_lance"}), actor,
			[target] as Array[String], func() -> void: pass)
		d.impact_reached.disconnect(on_hit)
		assert_true(seen[0])
		var after: Dictionary = SpearDuel2D.sprite(stage, actor).get_meta("planche_combat")
		assert_eq(SpearDuel2D.sprite(stage, actor).frame % 6,
			int(after.gestes[str(after.get("repos", "garde"))]), "réarmement fini avant le tour suivant")


func test_being_hit_does_not_start_a_root_shake_or_restore_the_wrong_frame() -> void:
	var stage := _stage()
	var home := stage.figure("kame").transform
	stage.play_hit("kame", true, "garde_essomba#1")
	await wait_process_frames(6)
	assert_eq(stage.figure("kame").transform, home)
	stage.play_fall("kame")
	await wait_process_frames(35)
	var body := SpearDuel2D.sprite(stage, "kame")
	assert_eq(str(body.get_meta("pose_peinte")), "reception_absorbe", "la chute ne revient pas en garde")


func test_a_parry_uses_the_painted_stance_without_pulling_the_foot_away() -> void:
	var stage := _stage()
	var home := stage.figure("kame").transform
	DefenseTurn.animate(stage, "parade", "kame")
	await wait_process_frames(6)
	assert_eq(stage.figure("kame").transform, home)
	assert_eq(SpearDuel2D.sprite(stage, "kame").frame % 6, 3)


func test_actions_leave_the_reference_fighters_and_the_party_card_visible() -> void:
	var stage := _stage()
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.current = battle.find("kame")
	var hud := BattleHud.new()
	add_child_autofree(hud)
	hud.setup(battle, stage)
	hud.ask(battle.current)
	await wait_process_frames(4)
	var panel := hud.actions.get_global_rect()
	assert_eq(hud.actions.anchor_right, 1.0, "le menu ne cherche plus un intervalle au centre")
	assert_gt(panel.position.x, hud.size.x * 0.7, "colonne de droite")
	gut.p("MENU_REFERENCE %s" % panel)
	for c in battle.fighters:
		var uid := c.uid
		var f := stage.figure(uid)
		var foot := stage.camera.unproject_position(f.global_position)
		var head := stage.camera.unproject_position(f.global_position + Vector3.UP * float(f.get_meta("taille")))
		var height := absf(foot.y - head.y)
		var body := Rect2(Vector2(foot.x - height * 0.25, head.y), Vector2(height * 0.5, height))
		gut.p("CORPS_REFERENCE %s %s" % [uid, body])
		assert_false(panel.intersects(body), "les actions ne masquent pas " + uid)
		var painted := SpearDuel2D.sprite(stage, uid)
		var actual := Painted2D.screen_rect(painted, stage.camera)
		assert_false(panel.intersects(actual), "peinture et arme libres pour " + uid)
		assert_gte(actual.position.x, 0.0, "la réserve ne coupe pas " + uid)
	assert_false(panel.intersects(hud._card_column.get_global_rect()), "la carte de l'équipe reste libre")


func test_ordinary_spear_contact_uses_a_small_painted_mix_instead_of_a_white_halo() -> void:
	var stage := _stage()
	var d := BattleDirector.new(stage, Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	d._motion_id = "frapper_lance"
	assert_true(SpearDuel2D.impact(d, "kame", "garde_essomba#1"))
	var spark := d.fx.get_node("ContactPeint") as CPUParticles3D
	assert_lte(spark.amount, 6)
	var mat := (spark.mesh as QuadMesh).material as StandardMaterial3D
	assert_eq(mat.blend_mode, BaseMaterial3D.BLEND_MODE_MIX)
	assert_eq(mat.albedo_texture, FxPainted.texture("particules", "etincelles"))
	d._motion_id = "foudre"
	assert_false(SpearDuel2D.impact(d, "kame", "garde_essomba#1"), "les effets magiques restent propres")


func test_a_blocked_lance_rearms_instead_of_staying_through_the_defender() -> void:
	var stage := _stage()
	var d := BattleDirector.new(stage, Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	d.cam.reduced_motion = true
	var blocked := [false]
	d.impact_gate = func(_actor: String, _targets: Array) -> void:
		DefenseTurn.animate(stage, "parade", "kame")
		blocked[0] = true
		assert_eq(SpearDuel2D.sprite(stage, "garde_essomba#1").frame % 6, 3,
			"le geste de frappe du lancier est remplacé par son réarmement")
		assert_eq(SpearDuel2D.sprite(stage, "kame").frame % 6, 3)
	await d._action(d.plan_of({"uid": "garde_essomba#1", "technique": "frapper_garde"}),
		"garde_essomba#1", ["kame"] as Array[String], func() -> void: pass)
	assert_true(blocked[0])


func test_compact_guard_contacts_reach_without_the_old_long_lunge() -> void:
	var stage := _stage()
	var uid := "garde_essomba#1"
	var body := SpearDuel2D.sprite(stage, uid)
	var old_reach := absf(SpearReference2D.offset(body, "pointe", "frappe").x)
	for pose in ["estoc_compact", "taille_compacte"]:
		CombatPoses2D.show(body, pose)
		var tip := SpearDuel2D.point(stage, uid, "pointe", pose).x
		var hand := SpearDuel2D.point(stage, uid, "main", pose).x
		var chest := SpearDuel2D.point(stage, "kame", "cible").x
		assert_between(chest, minf(tip, hand)-0.02, maxf(tip, hand)+0.02)
		assert_lt(absf(SpearReference2D.offset(body, "pointe", pose).x), old_reach)
		var forward := SpearReference2D.offset(body, "pied_avant", pose)
		assert_lt(absf(forward.x), 1.65, "le pas peint reste compact")
		assert_eq(stage.figure(uid).transform, stage.home_of(uid))
