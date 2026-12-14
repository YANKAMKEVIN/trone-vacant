extends GutTest
## Régressions sur les prises réelles : volée haute, visée précise et lâcher de corde.


func test_volleys_aim_above_direct_shots_without_changing_their_markers() -> void:
	var body := CharacterModel.create("chasseur_archer")
	add_child_autofree(body)
	var markers := {"volee": 0.67, "volee_fleuve": 0.67, "volee_du_col": 0.67,
		"volee_chasse": 0.896, "tir_precis": 0.67, "fleche": 0.8}
	for id: String in markers:
		var usage := BattleMotions.usage(id, "", "tir")
		assert_almost_eq(BattleMotions.impact(usage), float(markers[id]), 0.00001, id)
		var spec := BattleMotions.recipe(usage)
		assert_eq(spec.arme_visuelle, "arc", id)
		assert_eq(spec.trajet, "fleche", id + " : aucune pierre à la place d'une flèche")
		var name := CombatMotionLibrary.prepare(usage, body.player, body.skeleton)
		var pose := CombatArmPose.sample(body.player.get_animation(name), body.skeleton,
			BattleMotions.impact(usage))
		var left := pose[body.skeleton.find_bone("mixamorig_LeftHand")]
		var right := pose[body.skeleton.find_bone("mixamorig_RightHand")]
		var axis := (left.origin - right.origin).normalized()
		assert_gt(axis.z, 0.5, id + " : la flèche pointe devant le corps")
		if id.begins_with("volee"):
			assert_gt(axis.y, 0.3, id + " : volée haute")
		else:
			assert_lt(absf(axis.y), 0.12, id + " : tir tendu")

		var hand := body.skeleton.find_bone("mixamorig_LeftHand")
		var last := left.origin
		for sample in 11:
			var t := BattleMotions.impact(usage) + float(sample) * 0.003
			var next := CombatArmPose.sample(body.player.get_animation(name), body.skeleton, t)
			assert_lt(last.distance_to(next[hand].origin), 0.025,
				id + " : pas de retournement du bras entre deux clés")
			last = next[hand].origin


func test_release_hand_follows_through_while_the_bow_hand_stays_in_place() -> void:
	var body := CharacterModel.create("chasseur_archer")
	add_child_autofree(body)
	var usage := BattleMotions.usage("fleche", "", "tir")
	var name := CombatMotionLibrary.prepare(usage, body.player, body.skeleton)
	var clip := body.player.get_animation(name)
	var at := BattleMotions.impact(usage)
	var before := CombatArmPose.sample(clip, body.skeleton, at)
	var after := CombatArmPose.sample(clip, body.skeleton, at + 0.1)
	var right := body.skeleton.find_bone("mixamorig_RightHand")
	var left := body.skeleton.find_bone("mixamorig_LeftHand")
	assert_gt(before[right].origin.distance_to(after[right].origin), 0.06,
		"la main de corde accompagne le lâcher")
	assert_lt(before[left].origin.distance_to(after[left].origin), 0.035,
		"la main d'arc reste sur la visée")


func test_precise_shot_equips_a_bow_and_releases_the_nocked_arrow() -> void:
	var catalog := BattleCatalog.shared()
	var actor := Combatant.from_profile("tchami", catalog.fighters.tchami, Combatant.ENEMY, 0)
	var figure := BattleFigure.make(actor, catalog.fighters.tchami)
	add_child_autofree(figure)
	BattleEquipment.equip(figure, "", "tchami")
	BattleEquipment.update(figure, BattleMotions.usage("tir_precis", "", "tir"))
	assert_eq(String(figure.get_meta("arme_combat")), "arc")
	var cord := figure.get_meta("corde_combat") as BowCord
	cord._process(0.01)
	assert_true(cord._arrow.visible, "flèche encochée pendant la visée")
	BattleEquipment.release(figure, "fleche")
	cord._process(0.06)
	assert_false(cord._arrow.visible, "pas de seconde flèche tenue pendant le vol")


func test_shield_bash_uses_the_left_hand_and_keeps_its_face_toward_the_target() -> void:
	var body := CharacterModel.create("garde_essomba")
	add_child_autofree(body)
	for id in ["coup_de_bouclier", "bouclier_peage", "coup_de_bouclier_fort"]:
		var usage := BattleMotions.usage(id, "lance", "melee")
		var spec := BattleMotions.recipe(usage)
		assert_almost_eq(BattleMotions.impact(usage), 0.67, 0.00001)
		assert_eq(spec.arme_secondaire, "bouclier")
		var name := CombatMotionLibrary.prepare(usage, body.player, body.skeleton)
		var clip := body.player.get_animation(name)
		var at := BattleMotions.impact(usage)
		var wind := CombatArmPose.sample(clip, body.skeleton, at * 0.7)
		var hit := CombatArmPose.sample(clip, body.skeleton, at)
		var hand := body.skeleton.find_bone("mixamorig_LeftHand")
		assert_gt(hit[hand].origin.z - wind[hand].origin.z, 0.16,
			"le bouclier part de près du torse puis pousse vers la cible")
		var target := Vector3(0.12, 1.30, 0.42) * CombatClips.hips_height(body.skeleton) / 0.95
		assert_lt(hit[hand].origin.distance_to(target), 0.04, "prise de contact atteinte")
		assert_gt(hit[hand].basis.z.normalized().dot(Vector3.BACK), 0.98,
			"la face du bouclier, pas sa tranche, porte le coup")
		assert_gt(hit[hand].basis.x.normalized().dot(Vector3.UP), 0.98,
			"le grand axe du bouclier reste vertical")


func test_shield_is_added_without_replacing_the_primary_weapon_or_duplicating_sockets() -> void:
	var catalog := BattleCatalog.shared()
	var actor := Combatant.from_profile("garde_forge", catalog.fighters.garde_forge,
		Combatant.ENEMY, 0)
	var figure := BattleFigure.make(actor, catalog.fighters.garde_forge)
	add_child_autofree(figure)
	BattleEquipment.equip(figure, "", "garde_forge")
	var primary := String(figure.get_meta("arme_combat"))
	BattleEquipment.update(figure, BattleMotions.usage("coup_de_bouclier", "", "melee"))
	assert_eq(String(figure.get_meta("arme_combat")), primary)
	assert_eq(String(figure.get_meta("arme_secondaire")), "bouclier")
	var sockets: Array = figure.get_meta("prises_combat")
	assert_eq(sockets.size(), 2)
	assert_eq((sockets[1] as BoneAttachment3D).bone_name, "mixamorig_LeftHand")
	BattleEquipment.update(figure, BattleMotions.usage("coup_de_bouclier", "", "melee"))
	assert_eq(figure.get_meta("prises_combat"), sockets, "aucune reconstruction au second coup")
	BattleEquipment.equip(figure, "bouclier", "garde_forge")
	assert_eq((figure.get_meta("prises_combat") as Array).size(), 1,
		"aucun deuxième bouclier sur la même main")


func test_specific_equipment_is_ready_before_the_action_clock() -> void:
	var catalog := BattleCatalog.shared()
	var battle := Battle.create(catalog, "essai_gardes", 17)
	battle.fighters.append(Combatant.from_profile("tchami", catalog.fighters.tchami,
		Combatant.ENEMY, 0))
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var figure := stage.figure("tchami")
	BattleEquipment.equip(figure, "lance")
	var d := BattleDirector.new(stage, battle)
	BattleMotionWarm.action(d, d.plan_of({"uid": "tchami", "technique": "tir_precis"}), "tchami")
	assert_eq(String(figure.get_meta("arme_combat")), "arc")
	var sockets: Array = figure.get_meta("prises_combat")
	stage.play_clip("tchami", BattleMotions.usage("tir_precis", "", "tir"))
	assert_eq(figure.get_meta("prises_combat"), sockets,
		"aucune création d'arme après le départ de l'horloge")
