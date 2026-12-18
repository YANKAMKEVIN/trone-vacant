extends GutTest
var _flags: Dictionary

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags

func make_stage() -> BattleStage:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	battle.start()
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return stage

func test_weapon_cue_preserves_body_materials_and_restores_the_original_overlay() -> void:
	var stage := make_stage()
	var figure := stage.figure("garde_essomba#1")
	var spear := figure.find_child("Arme_lance", true, false) as MeshInstance3D
	var original := StandardMaterial3D.new()
	spear.material_overlay = original
	assert_true(BattleWeaponTell3D.show(stage, "garde_essomba#1", 0.15))
	var cue := figure.get_node("LectureArme3D") as BattleWeaponTell3D
	cue._process(0.075)
	assert_gt(cue.overlay.albedo_color.a, 0.4)
	for mesh: MeshInstance3D in figure.find_children("*", "MeshInstance3D", true, false):
		if mesh != spear:
			assert_null(mesh.material_overlay, "corps/vêtements restent lisibles : " + mesh.name)
	await wait_seconds(0.2)
	assert_same(spear.material_overlay, original)
	assert_null(figure.get_node_or_null("LectureArme3D"))

func test_reduced_motion_dims_the_cue_and_a_newer_contact_effect_wins() -> void:
	var stage := make_stage()
	stage.reduced_motion = true
	var figure := stage.figure("garde_essomba#1")
	assert_true(BattleWeaponTell3D.show(stage, "garde_essomba#1", 0.15))
	var cue := figure.get_node("LectureArme3D") as BattleWeaponTell3D
	cue._process(0.075)
	assert_lt(cue.overlay.albedo_color.a, 0.3)
	var contact := StandardMaterial3D.new()
	cue.weapon.material_overlay = contact
	await wait_seconds(0.2)
	assert_same(figure.find_child("Arme_lance", true, false).material_overlay, contact)

func test_2d_and_missing_weapons_keep_their_existing_fallback() -> void:
	var flat := BattleStage2D.new()
	add_child_autofree(flat)
	assert_false(BattleWeaponTell3D.show(flat, "kame", 0.2))
	var stage := make_stage()
	assert_false(BattleWeaponTell3D.show(stage, "absent", 0.2))
	stage.figure("garde_essomba#1").set_meta("arme_combat", "")
	assert_false(BattleWeaponTell3D.show(stage, "garde_essomba#1", 0.2))


func test_success_flare_preserves_human_paint_and_clothes_for_every_kame_weapon() -> void:
	var stage := make_stage()
	var figure := stage.figure("kame")
	for weapon in ["lance", "sabre", "masse"]:
		BattleEquipment.equip(figure, weapon, "kame")
		var previous: Dictionary = {}
		for mesh: MeshInstance3D in figure.find_children("*", "MeshInstance3D", true, false):
			if not mesh.name.begins_with("Arme_"): previous[mesh] = mesh.material_overlay
		stage.flare("kame")
		var cue := figure.get_node_or_null("LectureArme3D") as BattleWeaponTell3D
		assert_not_null(cue)
		if cue != null:
			assert_eq(cue.overlay.transparency, BaseMaterial3D.TRANSPARENCY_ALPHA)
		await wait_process_frames(2)
		for mesh: MeshInstance3D in previous:
			assert_same(mesh.material_overlay, previous[mesh], weapon + " : corps non blanchi")
		await wait_seconds(.3)
		assert_null(figure.get_node_or_null("LectureArme3D"))
	var flat := BattleStage2D.new()
	add_child_autofree(flat)
	assert_false(BattleWeaponTell3D.flare(flat, "kame", .25), "la peinture2D garde son effet existant")


func test_unarmed_human_success_uses_small_particles_without_a_body_overlay() -> void:
	var stage := make_stage()
	var figure := stage.figure("kame")
	figure.set_meta("arme_combat", "")
	var before := stage.fx.get_child_count()
	stage.flare("kame")
	assert_gt(stage.fx.get_child_count(), before)
	for mesh: MeshInstance3D in figure.find_children("*", "MeshInstance3D", true, false):
		assert_null(mesh.material_overlay)
