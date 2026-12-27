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



func test_blades_keep_a_ridge_under_even_light() -> void:
	# Bug : l'acier presque miroir renvoyait la salle du trône, la lame d'Essomba sortait en aplat rose.
	assert_lt(float(ArmamentMesh.data().palette.acier[1]), 0.5, "acier : la réflexion ne couvre pas la lame")
	var mesh := ArmamentMesh.mesh_for("sabre")
	for i in mesh.get_surface_count():
		var material := mesh.surface_get_material(i) as StandardMaterial3D
		if not is_equal_approx(material.metallic, float(ArmamentMesh.data().palette.acier[1])):
			continue
		assert_true(material.vertex_color_use_as_albedo)
		var tones: PackedColorArray = mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]
		var dark := 1.0
		var light := 0.0
		for tone in tones:
			dark = minf(dark, tone.g)
			light = maxf(light, tone.g)
		assert_gt(light - dark, 0.4, "fil clair, dos sombre")
		return
	fail_test("sabre sans acier")
