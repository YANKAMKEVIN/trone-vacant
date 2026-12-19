extends GutTest
var _flags: Dictionary

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {}

func after_each() -> void:
	HeroNames.flags = _flags

func _stage(duel: bool) -> BattleDirector:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	if duel:
		battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return BattleDirector.new(stage, battle)

func test_duel_frames_both_bodies_including_feet_on_landscape_screens() -> void:
	var d := _stage(true)
	var s := AuthoredDuel3D.framing(d.stage, d.battle, d.stage.camera_spec())
	var hero := d.stage._body("kame")
	var enemy := d.stage._body("garde_essomba#1")
	assert_true(s.pieds_dans_cadre)
	for aspect in [16.0 / 9.0, 2340.0 / 1080.0]:
		var frame := BattleFraming.base(hero, [], [enemy], s, aspect)
		assert_true(BattleFraming.fits(frame, s.champ, aspect, hero, [], [enemy], s))
		assert_gt(BattleFraming.screen_height(frame, s.champ, aspect, hero), 0.24)
		for body in [hero, enemy]:
			var feet := BattleFraming.on_screen(frame, s.champ, aspect, body.pieds)
			assert_between(feet.y, float(s.cadre.haut), float(s.cadre.bas))
	d._motion_id = "frapper_garde"
	assert_true(AuthoredDuel3D.guard_basic(d, "garde_essomba#1"))
	var limited := d.stage.camera_spec()
	limited.recul_max = 3.0
	assert_eq(AuthoredDuel3D.framing(d.stage, d.battle, limited).recul_max, 3.0)
	d.stage.figure("garde_essomba#1").set_meta("taille", 0.8)
	assert_eq(AuthoredDuel3D.framing(d.stage, d.battle, limited), limited,
		"les cibles basses conservent leur cadrage")

func test_group_keeps_its_camera_and_only_authored_basic_attack_gets_contact_effect() -> void:
	var d := _stage(false)
	var s := d.stage.camera_spec()
	assert_eq(AuthoredDuel3D.framing(d.stage, d.battle, s), s)
	d._motion_id = "frapper_garde"
	assert_false(AuthoredDuel3D.guard_basic(d, "garde_essomba#1"), "les groupes gardent leur effet")
	d._motion_id = "frapper_lance"
	assert_true(AuthoredDuel3D.basic(d, "kame"))
	var plan := d.plan_of({"uid": "kame", "technique": "frapper_lance"})
	assert_eq(AuthoredDuel3D.plan(d, plan, "kame").camera, "duel_lance")
	assert_eq(plan.camera, "epaule", "ne modifie pas le plan partagé")
	assert_false(AuthoredDuel3D.basic(d, "garde_essomba#1"))
	for id in ["percee", "balayage", "lance_d_orage"]:
		d._motion_id = id
		assert_false(AuthoredDuel3D.basic(d, "kame"), "effets propres conservés pour " + id)
	var contact: Dictionary = FxParticles.BURSTS.contact_lance
	assert_lt(int(contact.n), int(FxParticles.BURSTS.eclat.n))
	assert_lt(float(contact.taille), 0.05, "le contact ne masque pas les mains")


func test_duel_guard_keeps_weapon_ready_after_his_attack_and_never_rises_after_falling() -> void:
	var d := _stage(true)
	var figure := d.stage.figure("garde_essomba#1")
	var model := figure.get_child(0) as CharacterModel
	var exploration := str(model.entry.clips.idle)
	assert_false(model.combat_idle.is_empty(), "garde propre au duel")
	assert_ne(model.combat_idle, exploration)
	await wait_process_frames(6)
	assert_eq(str(model.player.current_animation), model.combat_idle)
	var spear := figure.find_child("Arme_lance", true, false) as MeshInstance3D
	var toward := (d.stage.figure("kame").global_position - figure.global_position).normalized()
	assert_gt(spear.global_basis.y.normalized().dot(toward), 0.8,
		"la pointe menace Kamé, au lieu de rester verticale pendant l'attente")
	for side: String in ["LeftHand", "RightHand"]:
		var hand := model.skeleton.to_global(model.skeleton.get_bone_global_pose(
			DialoguePose.bone_of(model.skeleton, side)).origin)
		var offset := hand - spear.global_position
		var axis := spear.global_basis.y.normalized()
		assert_lt((offset - axis * offset.dot(axis)).length(), 0.09,
			"le centre de chaque main reste près du manche, pas une mesure de doigts")
	assert_eq(str(model.entry.clips.idle), exploration, "les données partagées restent intactes")
	d.stage.speed = 8.0
	var usage := BattleMotions.usage("frapper_garde", "", "estoc")
	d.stage.play_clip("garde_essomba#1", usage)
	for i in 120:
		await wait_process_frames(1)
		if str(model.player.current_animation) == model.combat_idle:
			break
	assert_eq(str(model.player.current_animation), model.combat_idle, "retour à la garde, pas à la conversation")
	d.stage.play_clip("garde_essomba#1", usage)
	d.stage.play_fall("garde_essomba#1")
	await wait_seconds(1.0)
	assert_ne(str(model.player.current_animation), model.combat_idle, "pas de relève après la chute")
	var group := _stage(false)
	var group_model := group.stage.figure("garde_essomba#1").get_child(0) as CharacterModel
	assert_eq(group_model.combat_idle, "", "aucune nouvelle pose imposée aux groupes")
