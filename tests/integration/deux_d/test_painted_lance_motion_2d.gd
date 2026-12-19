extends GutTest
## Trois silhouettes au vrai marqueur, contacts sur le dessin, interruption et changement d'arme.

var _cap: int
var _flags: Dictionary


func before_each() -> void:
	_cap = Engine.max_fps
	Engine.max_fps = 60
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {}


func after_each() -> void:
	Engine.max_fps = _cap
	HeroNames.flags = _flags


func _stage() -> BattleStage2D:
	var stage := BattleStage2D.new()
	add_child_autofree(stage)
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	stage.build(battle)
	return stage


func test_three_techniques_keep_their_own_contact_pose_at_both_speeds() -> void:
	var stage := _stage()
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var body := SpearDuel2D.sprite(stage, "kame")
	var home := stage.figure("kame").transform
	var heights: Dictionary = {}
	for rate in [1.0, 2.0]:
		stage.speed = rate
		var d := BattleDirector.new(stage, battle)
		d.cam.reduced_motion = true
		var seen: Array[String] = []
		var callback := func(_a: String, _t: Array, _k: int, _at: int) -> void:
			var pose := str(body.get_meta("frappe_peinte"))
			seen.append(pose)
			var sheet: Dictionary = body.get_meta("planche_combat")
			var drawn: Dictionary = sheet if pose == "frappe" else sheet.poses_complementaires
			assert_eq(body.frame % (body.hframes * CombatPoses2D.lines(drawn)), int(drawn.gestes[pose]), "la pose propre est visible au contact")
			assert_eq(str(body.get_meta("pose_peinte")), pose)
			var a := SpearDuel2D.point(stage, "kame", "main", pose)
			var b := SpearDuel2D.point(stage, "kame", "pointe", pose)
			var x := SpearDuel2D.point(stage, "garde_essomba#1", "cible").x
			assert_between(x, minf(a.x, b.x), maxf(a.x, b.x), "le dessin atteint vraiment le garde")
			heights[pose] = SpearDuel2D.contact(d, "kame", "garde_essomba#1").y
			assert_eq(stage.figure("kame").transform, home, "pied porteur fixe")
		d.impact_reached.connect(callback)
		for id in ["frapper_lance", "percee", "balayage"]:
			await d._action(d.plan_of({"uid": "kame", "technique": id}), "kame",
				["garde_essomba#1"] as Array[String], func() -> void: pass)
			assert_eq(body.frame % 6, 0, "récupération achevée avant le tour suivant")
		assert_eq(seen, ["frappe", "percee", "balayage_frappe"])
	assert_gt(float(heights.percee), float(heights.balayage_frappe) + 0.5,
		"la percée vise haut, le balayage les jambes, même sans effet")


func test_new_poses_keep_support_and_shadow_in_both_orientations() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "kame")
	var shade := stage.figure("kame").get_node("OmbrePortee") as Sprite3D
	var label_height := Painted2D.top_height(body)
	for row in ["droite", "gauche"]:
		CombatPoses2D.wear(body, CombatPoses2D.sheet("kame", "lance"), row)
		for pose in ["percee", "balayage_elan", "balayage_frappe"]:
			CombatPoses2D.show(body, pose)
			var size := body.texture.get_size() / Vector2(body.hframes, body.vframes)
			var foot := SpearReference2D.point(body, "appui", pose)
			assert_almost_eq(foot.x - size.x / 2.0 + body.offset.x, 0.0, 0.001)
			assert_almost_eq(size.y / 2.0 - foot.y + body.offset.y, 0.0, 0.001)
			assert_eq(shade.offset, body.offset)
			assert_eq(shade.frame, body.frame)
			assert_eq(shade.vframes, 2)
			assert_almost_eq(Painted2D.top_height(body), label_height, 0.001, "le nom reste au-dessus de la garde de référence")
		CombatPoses2D.wear(body, CombatPoses2D.sheet("kame", "torche"), row)
		assert_eq(shade.vframes, body.vframes, "changer d'arme resynchronise la grille de l'ombre")
		assert_eq(shade.texture, body.texture)


func test_hit_and_fall_cancel_pending_technique_frames() -> void:
	var stage := _stage()
	var body := SpearDuel2D.sprite(stage, "kame")
	stage.play_clip("kame", BattleMotions.usage("balayage", "lance", "melee"))
	await wait_seconds(0.1)
	stage.play_hit("kame", true)
	await wait_seconds(0.15)
	assert_true(str(body.get_meta("pose_peinte")).begins_with("reception_"), "le coup reçu remplace l'anticipation basse")
	stage.play_fall("kame")
	await wait_seconds(1.0)
	assert_eq(str(body.get_meta("pose_peinte")), "reception_absorbe", "aucun rappel de frappe ou de garde après la chute")


func test_all_three_lance_contacts_keep_the_painting_visible() -> void:
	var stage := _stage()
	var d := BattleDirector.new(stage, Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	for id in ["frapper_lance", "percee", "balayage"]:
		d._motion_id = id
		assert_true(SpearDuel2D.basic(d, "kame"), "pas de flash plein écran pour " + id)


func test_reference_hit_preserves_the_painted_palette() -> void:
	var stage := _stage()
	for uid in ["kame", "garde_essomba#1"]:
		var body := SpearDuel2D.sprite(stage, uid)
		var color := body.modulate
		stage.play_hit(uid, true)
		assert_eq(body.modulate, color, "pas de voile rouge sur le costume et le visage")
		assert_eq(str(body.get_meta("pose_peinte")), "reception_absorbe" if uid == "kame" else "touche")


func test_sweep_holds_through_the_real_contact_and_next_frame_at_thirty_fps() -> void:
	Engine.max_fps = 30
	var stage := _stage()
	stage.speed = 2.0
	var body := SpearDuel2D.sprite(stage, "kame")
	var d := BattleDirector.new(stage, Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	d.cam.reduced_motion = true
	var checked := [false]
	d.impact_reached.connect(func(_a: String, _targets: Array, _k: int, _at: int) -> void:
		assert_eq(str(body.get_meta("pose_peinte")), "balayage_frappe", "la frappe existe au vrai contact")
		await get_tree().process_frame
		assert_eq(str(body.get_meta("pose_peinte")), "balayage_frappe", "elle reste visible au rendu suivant")
		checked[0] = true)
	await d._action(d.plan_of({"uid": "kame", "technique": "balayage"}), "kame",
		["garde_essomba#1"] as Array[String], func() -> void: pass)
	assert_true(checked[0])
	assert_eq(str(body.get_meta("pose_peinte")), "garde", "récupération complète")
