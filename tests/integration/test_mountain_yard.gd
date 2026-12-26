extends GutTest
## Cour d'armes de l'École des Monts ([MountainYard]) : ce que l'image cible demande, et rien sur le
## chemin de Kamé ni sur les places de combat.

const PLACE := "cour_armes"


func _room() -> Node3D:
	var parent := Node3D.new()
	add_child_autofree(parent)
	return RoomBuilder.build(RoomLayout.load_place(PLACE), parent)


func test_yard_is_the_mountain_school_not_the_capital() -> void:
	var room := _room()
	assert_false(room.has_node("CourEkondo"), "ni porte rouge et turquoise, ni jungle peinte")
	for path: String in ["SableRatisse", "Bordure", "MuretNord/Pierres", "Dojo", "Resserre", "Portail", "Accessoires"]:
		assert_true(room.has_node("CourMonts/" + path), path)
	var data := RoomLayout.load_place(PLACE).data
	for id: String in data.surfaces:
		assert_false(str(data.surfaces[id].albedo).contains("/ekondo/"), "matière de la capitale : " + id)
	var dummies := (data.props as Array).filter(
		func(p: Dictionary) -> bool: return str(p.model).ends_with("mannequin_corde.json"))
	assert_eq(dummies.size(), 5, "cinq mannequins de corde")


func test_nothing_solid_on_story_or_battle_positions() -> void:
	var room := _room()
	var points := PlaceChecks.passage_points(PLACE, "res://data/bot/chapitre1.json")
	for slot in PlaceChecks.battle_slots(PLACE):
		points.append(slot.point)
	assert_gt(points.size(), 4)
	var solids := room.find_child("CourMonts", false, false).find_children("*", "CollisionShape3D", true, false)
	solids.append_array(room.get_node("Objets").find_children("*", "CollisionShape3D", true, false))
	assert_gt(solids.size(), 10)
	for collider: CollisionShape3D in solids:
		for point in points:
			assert_false(PlaceChecks.overlaps(collider, point, PlaceChecks.FIGHTER_RADIUS),
				"%s sur le passage %s" % [collider.get_parent().name, point])


func test_wall_stops_the_player_and_the_gate_lets_through() -> void:
	var room := _room()
	await wait_physics_frames(2)
	var space := room.get_world_3d().direct_space_state
	for pair: Array in [[Vector3(8.9, 0.6, 7.5), Vector3(9.9, 0.6, 7.5)], [Vector3(0, 0.6, 8.7), Vector3(0, 0.6, 9.9)],
			[Vector3(0, 0.6, -8.4), Vector3(0, 0.6, -9.9)], [Vector3(-8.7, 0.6, 3), Vector3(-9.9, 0.6, 3)]]:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(pair[0], pair[1]))
		assert_false(hit.is_empty(), "muret plein vers %s" % pair[1])
		if not hit.is_empty():
			assert_true(str(hit.collider.name).begins_with("Muret"), str(hit.collider.name))
	for z: float in [-0.9, 0.0, 0.9]:
		assert_true(space.intersect_ray(PhysicsRayQueryParameters3D.create(
			Vector3(8.7, 1, z), Vector3(9.9, 1, z))).is_empty(), "sortie est libre")


func test_yard_fits_the_medium_budget_with_room_for_the_fighters() -> void:
	var stats := SceneStats.collect(_room())
	print("COUR DES MONTS statistiques statiques : ", stats)
	assert_lt(int(stats.draw_calls), 160)
	assert_lt(int(stats.triangles), 300000)


func test_batched_wood_keeps_light_vertices() -> void:
	# Les cylindres fondus avec des blocs arrondis n'avaient pas de couleur : poteaux tout noirs.
	var wood := _room().get_node("CourMonts/Portail/bois_clair") as MeshInstance3D
	var colors: PackedColorArray = wood.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var dark := Array(colors).filter(func(c: Color) -> bool: return c.get_luminance() < 0.05).size()
	assert_eq(dark, 0, "aucun sommet noir")


func test_sand_is_flat_and_keeps_no_collision() -> void:
	var sand := _room().get_node("CourMonts/SableRatisse") as MeshInstance3D
	assert_eq(sand.find_children("*", "CollisionShape3D", true, false).size(), 0)
	assert_lt(sand.get_aabb().end.y, 0.05, "les pieds ne s'enfoncent pas")


func test_morning_light_is_warm_with_readable_shadows() -> void:
	var light: Dictionary = RoomLayout.load_place(PLACE).data.climat.etalonnage.matin
	var profile := SkyProfile.build({"moment": "matin", "lumiere": light}, "haut")
	assert_gt(profile.soleil_energie, 1.0)
	assert_gt(profile.soleil_couleur.r, profile.soleil_couleur.b)
	assert_gt(profile.ambiance.get_luminance(), 0.3)
	assert_lt(profile.brume_basse, 0.03, "la brume ne blanchit pas la cour")
