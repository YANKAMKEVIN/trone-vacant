extends GutTest
## Les armes sont de vrais maillages portés par les mains du modèle.


func test_every_weapon_is_a_bounded_mesh_and_follows_the_real_hand() -> void:
	for id: String in ArmamentMesh.data().armes:
		var mesh := ArmamentMesh.mesh_for(id)
		assert_not_null(mesh, id)
		var count := 0
		for surface in mesh.get_surface_count():
			count += mesh.surface_get_array_len(surface) / 3
		assert_between(count, 20, 2000, id + " : budget de géométrie")
		assert_lt(mesh.get_aabb().size.length(), 3.0, id)
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var f := stage.figure("kame")
	assert_eq(String(f.get_meta("arme_combat")), "lance")
	var sockets: Array = f.get_meta("prises_combat")
	assert_eq(sockets.size(), 1)
	assert_true(sockets[0] is BoneAttachment3D)
	assert_eq((sockets[0] as BoneAttachment3D).bone_name, "mixamorig_RightHand")
	var point := (sockets[0] as Node3D).global_position
	stage.play_clip("kame", BattleMotions.usage("frapper_lance", "lance", "estoc"))
	await wait_process_frames(20)
	assert_gt((sockets[0] as Node3D).global_position.distance_to(point), 0.01)
	BattleEquipment.equip(f, "dagues")
	assert_eq((f.get_meta("prises_combat") as Array).size(), 2)
	var animal := BattleFigure.make(
		Combatant.from_profile("sanglier_noir", battle.catalog.fighters.sanglier_noir,
			Combatant.ENEMY, 0), battle.catalog.fighters.sanglier_noir)
	add_child_autofree(animal)
	assert_null(BattleEquipment.skeleton_of(animal))
	await wait_process_frames(2)



func test_yande_scout_holds_both_daggers_before_her_first_attack() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "ch8_yande", 1)
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var scout := stage.figure("yande_eclaireuse")
	assert_eq(str(scout.get_meta("arme_combat", "")), "dagues")
	var sockets: Array = scout.get_meta("prises_combat", [])
	assert_eq(sockets.size(), 2, "une vraie dague dans chaque main dès la garde")
	for socket: BoneAttachment3D in sockets:
		assert_true(socket.bone_name.ends_with("Hand"))
		assert_not_null(socket.get_node_or_null("Arme_dagues"))
