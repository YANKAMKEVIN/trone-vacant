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
func test_the_sabre_blade_has_an_edge_and_no_facets() -> void:
	# Bug : lame large en facettes blanc plâtre, garde en baguette ; l'acier presque miroir renvoyait la salle.
	var steel: Array = ArmamentMesh.data().palette.acier_sabre
	assert_lt(float(steel[1]), 0.5, "acier : la réflexion ne couvre pas la lame")
	var mesh := ArmamentMesh.mesh_for("sabre")
	var seen := false
	for i in mesh.get_surface_count():
		var material := mesh.surface_get_material(i) as StandardMaterial3D
		if material.albedo_color != Color(String(steel[0])):
			continue
		seen = true
		assert_true(material.vertex_color_use_as_albedo)
		var arrays := mesh.surface_get_arrays(i)
		var tones: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var greens := Array(tones).map(func(tone: Color) -> float: return tone.g)
		assert_gt(float(greens.max()) - float(greens.min()), 0.4, "fil clair, plat sombre")
		# Deux morceaux qui se suivent partagent leur normale au point commun : aucune arête en travers.
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var joints := 0
		for k in range(0, normals.size() - 7, 6):
			if points[k + 2].is_equal_approx(points[k + 7]):
				joints += 1
				assert_almost_eq(normals[k + 2].dot(normals[k + 7]), 1.0, 0.001, "lame lisse")
		assert_gt(joints, 100, "les cinq bandes de la lame")
	assert_true(seen, "le sabre a sa lame d'acier")
