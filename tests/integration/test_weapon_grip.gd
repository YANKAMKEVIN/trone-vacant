extends GutTest
## Bug du film de fin (27 décembre) : le sabre d'Essomba se lisait tenu main ouverte, les os des doigts
## étant tassés sur deux centimètres et à peine pesés. La main se ferme maintenant sur le manche.


func _figure(id: String) -> Node3D:
	var figure := Node3D.new()
	add_child_autofree(figure)
	figure.set_meta("taille", 1.85)
	figure.add_child(CharacterModel.create(id))
	return figure


func _bone(skeleton: Skeleton3D, bone: String) -> Vector3:
	return skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_" + bone)).origin


func test_phalanges_have_real_lengths() -> void:
	var skeleton := BattleEquipment.skeleton_of(_figure("essomba"))
	for side in ["Left", "Right"]:
		for joint in [1, 2]:
			var bone := skeleton.find_bone("mixamorig_%sHandIndex%d" % [side, joint + 1])
			assert_gt(skeleton.get_bone_rest(bone).origin.length(), 0.024, "%s %d" % [side, joint])


func test_fingers_close_on_the_handle_in_every_clip() -> void:
	var figure := _figure("essomba")
	var body := figure.get_child(0) as CharacterModel
	BattleEquipment.equip(figure, "sabre")
	var skeleton := body.skeleton
	for usage in ["idle", "walk", "talk"]:
		body.play(usage)
		await wait_process_frames(8)
		var socket: Node3D = figure.get_meta("prises_combat")[0]
		var weapon := socket.get_child(0) as Node3D
		await (skeleton as Skeleton3D).skeleton_updated
		var hand := skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_RightHand"))
		var tip_pose := skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_RightHandIndex3"))
		var tip := hand.affine_inverse() * (tip_pose * Vector3(0, 0.03, 0))
		assert_lt(tip.y, 0.03, usage + " : le bout des doigts revient vers la paume")
		assert_gt(tip.z, weapon.position.z, usage + " : le bout des doigts passe devant le manche")

	# Sortir de skeleton_updated avant que GUT ne libère le squelette.
	await wait_process_frames(1)


func test_grip_follows_the_weapon_and_spares_other_bodies() -> void:
	var figure := _figure("essomba")
	var skeleton := BattleEquipment.skeleton_of(figure)
	assert_null(skeleton.get_node_or_null(WeaponGrip.NAME), "main libre sans arme")
	BattleEquipment.equip(figure, "sabre")
	assert_not_null(skeleton.get_node_or_null(WeaponGrip.NAME))
	BattleEquipment.equip(figure, "aucune")
	assert_null(skeleton.get_node_or_null(WeaponGrip.NAME), "main rouverte sans arme")
	var other := _figure("garde_essomba")
	BattleEquipment.equip(other, "sabre")
	assert_null(BattleEquipment.skeleton_of(other).get_node_or_null(WeaponGrip.NAME))
	var shape: Array = ArmamentMesh.data().armes.sabre.position
	assert_almost_eq((other.get_meta("prises_combat")[0].get_child(0) as Node3D).position,
		Vector3(shape[0], shape[1], shape[2]), Vector3.ONE * 0.0001)

	await wait_process_frames(2)  # libération différée de la prise retirée
