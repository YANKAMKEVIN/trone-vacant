extends GutTest
## Deux mains sur le vrai manche, enfant et adulte, pendant tout l'estoc et le balayage.


func test_both_hands_stay_on_the_shaft_through_the_entire_stroke() -> void:
	for id in ["kame", "kame_adulte"]:
		var body: Node3D = KameModel.new() if id == "kame" else CharacterModel.create(id, {})
		add_child_autofree(body)
		var sk := body.get("skeleton") as Skeleton3D
		var player := body.get("player") as AnimationPlayer
		# Ce contrat décrit le repli procédural, avec sa propre orientation de prise.
		# Les clips Blender sont contrôlés sur le vrai manche dans test_authored_spear.
		player.set_meta("originaux_autorises", false)
		for technique in ["frapper_lance", "balayage"]:
			var usage := BattleMotions.usage(technique, "lance", "estoc")
			var spec := BattleMotions.recipe(usage)
			var name := CombatMotionLibrary.prepare(usage, player, sk)
			assert_true(name.begins_with("combat/"), "le repli reste couvert pour " + id)
			var clip := player.get_animation(name)
			var right := sk.find_bone("mixamorig_RightHand")
			var left := sk.find_bone("mixamorig_LeftHand")
			var separation := float(spec.prise_lance.ecart) * CombatClips.hips_height(sk) / 0.95
			for sample in 61:
				var t := clip.length * float(sample) / 60
				var pose := CombatArmPose.sample(clip, sk, t)
				var axis := pose[right].basis.x.normalized()
				var held := pose[left].origin - pose[right].origin
				assert_lt(held.cross(axis).length(), 0.045,
					id + " / " + technique + " : la main avant reste sur le manche")
				assert_almost_eq(held.dot(axis), separation, 0.045,
					id + " / " + technique + " : écart des prises stable")
			var contact := CombatArmPose.sample(clip, sk, BattleMotions.impact(usage))
			if technique == "frapper_lance":
				assert_gt(contact[right].basis.x.normalized().dot(Vector3.BACK), 0.98,
					"la pointe de l'estoc vise devant le corps")


func test_spear_markers_and_other_weapons_are_preserved() -> void:
	assert_almost_eq(BattleMotions.impact(BattleMotions.usage(
		"frapper_lance", "lance", "estoc")), 0.6, 0.00001)
	assert_almost_eq(BattleMotions.impact(BattleMotions.usage(
		"balayage", "lance", "melee")), 0.67, 0.00001)
	assert_false(BattleMotions.recipe(BattleMotions.usage(
		"balayage", "masse", "melee")).has("prise_lance"))
	var usage := BattleMotions.usage("frapper_lance", "lance", "estoc")
	assert_eq(BattleMotions.recipe(usage + ":retour").profil, "garde_lance")
	assert_ne(BattleMotions.clip_name(usage), BattleMotions.clip_name(usage + ":retour"))


func test_two_handed_spear_replaces_the_dodge_on_retreat_and_is_prepared_early() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	var plan := d.plan_of({"uid": "kame", "technique": "frapper_lance"})
	BattleMotionWarm.action(d, plan, "kame")
	var usage := BattleMotions.usage("frapper_lance", "lance", "estoc") + ":retour"
	var body := stage.figure("kame").get_child(0) as KameModel
	assert_true(body.player.has_animation("combat/" + BattleMotions.clip_name(usage)))
	d._motion_id = "frapper_lance"
	d._gesture("kame", "estoc", "garde_essomba#1")
	await d._wait_contact("kame")
	var f := stage.figure("kame")
	var hand := body.skeleton.find_bone("mixamorig_RightHand")
	var pose := CombatArmPose.sample(body.player.get_animation(
		"combat/" + BattleMotions.clip_name(usage.trim_suffix(":retour"))), body.skeleton, 0.6)
	var axis := (body.skeleton.global_basis * pose[hand].basis.x).normalized()
	var toward := (stage.figure("garde_essomba#1").position - f.position).normalized()
	assert_gt(axis.dot(toward), 0.98, "la pointe est dirigée vers la cible dans l'arène")
	assert_true(BattleMotionTravel.retreat(d, "kame"))
	assert_eq(String(body.player.get_meta("mouvement_actif")), BattleMotions.clip_name(usage))


func test_a_shield_does_not_occupy_the_support_hand_during_a_two_handed_stroke() -> void:
	var catalog := BattleCatalog.shared()
	var actor := Combatant.from_profile("porte_bouclier", catalog.fighters.porte_bouclier,
		Combatant.ENEMY, 0)
	var f := BattleFigure.make(actor, catalog.fighters.porte_bouclier)
	add_child_autofree(f)
	BattleEquipment.equip(f, "lance", "porte_bouclier")
	assert_eq(String(f.get_meta("arme_secondaire")), "bouclier")
	BattleEquipment.update(f, BattleMotions.usage("frapper_lance", "lance", "estoc"))
	assert_eq(String(f.get_meta("arme_secondaire")), "")
	assert_eq((f.get_meta("prises_combat") as Array).size(), 1)
	BattleEquipment.update(f, BattleMotions.usage("coup_de_bouclier", "lance", "melee"))
	assert_eq(String(f.get_meta("arme_secondaire")), "bouclier")
