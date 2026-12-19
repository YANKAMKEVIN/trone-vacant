extends GutTest
## Architecture réelle, budget statique et accès du chapitre : pas un fond peint.


func _court() -> Node3D:
	var parent := Node3D.new()
	add_child_autofree(parent)
	return RoomBuilder.build(RoomLayout.load_place("cour_armes"), parent)


func test_court_builds_real_architecture_and_reuses_registered_materials() -> void:
	var room := _court()
	var court := room.get_node("CourEkondo") as Node3D
	assert_not_null(court)
	assert_true(court.has_node("Porte/terre"))
	assert_true(court.has_node("Galerie/chaume"))
	assert_true(court.has_node("Dallage/DallesJointoyees"))
	assert_true(court.has_node("Enceinte/energie"))
	var pavement := court.get_node("Dallage/DallesJointoyees") as MeshInstance3D
	assert_gt(pavement.mesh.get_faces().size(), 1000)
	assert_true((pavement.material_override as StandardMaterial3D).normal_enabled)
	assert_false(RoomLayout.load_place("cour_armes").data.has("lumiere_cuite"),
		"L'ancienne cuisson ne doit pas éclairer la nouvelle géométrie")
	var faces := pavement.mesh.get_faces()
	var last := faces.size() - 3
	assert_lt((faces[last + 1] - faces[last]).cross(faces[last + 2] - faces[last]).y,
		0.0, "Face horaire vue du dessus : les dalles ne doivent pas être éliminées au rendu")


func test_east_exit_and_central_duel_keep_their_clearance() -> void:
	var room := _court()
	var architecture := room.get_node("CourEkondo") as Node3D
	for node in architecture.find_children("*", "CollisionShape3D", true, false):
		var collision := node as CollisionShape3D
		var shape := collision.shape as BoxShape3D
		var local_box := AABB(-shape.size / 2.0, shape.size)
		for sample in [Vector3(9.6, 1, 0), Vector3(9.6, 1, 0.9),
				Vector3(0, 1, -1), Vector3(-2.1, 1, 1.2), Vector3(2.1, 1, 1.4)]:
			assert_false(local_box.has_point(collision.to_local(room.to_global(sample))),
				"Passage ou aire du duel bloqué par " + str(collision.get_parent().name))
	var props := RoomLayout.load_place("cour_armes").data.props as Array
	assert_false(props.any(func(p: Dictionary) -> bool: return str(p.id).begins_with("frappe_")),
		"Les poteaux qui coupaient les lignes de vue sont retirés")


func test_architecture_is_batched_and_fits_medium_geometry_budget() -> void:
	var room := _court()
	var geometry := SceneStats.collect(room)
	print("COUR EKONDO statistiques statiques : ", geometry)
	# Réserve explicite pour les personnages, le ciel et les ombres, pas une mesure de FPS.
	assert_lt(int(geometry.draw_calls), 160)
	assert_lt(int(geometry.triangles), 220000)
	var architecture := room.get_node("CourEkondo")
	assert_lt(architecture.find_children("*", "MeshInstance3D", true, false).size(), 48)


func test_authored_materials_have_relief_and_details_stay_off_the_duel() -> void:
	var room := _court()
	var court := room.get_node("CourEkondo")
	for path: String in ["Porte/terre", "Dallage/DallesJointoyees", "FerruresPorte/bronze"]:
		var material := (court.get_node(path) as MeshInstance3D).material_override as StandardMaterial3D
		assert_true(material.normal_enabled, path)
		assert_not_null(material.roughness_texture, path)
		assert_true(material.albedo_texture.resource_path.begins_with("res://assets/decor/ekondo/"))
	assert_true(court.has_node("AssemblagesGalerie/lampe"))
	assert_true(court.has_node("FerruresPorte/Tenture-1"))
	assert_true(court.has_node("PoteriesEtAppuis/ceramique"))
	var probe := court.get_node("RefletsBronze") as ReflectionProbe
	assert_eq(probe.update_mode, ReflectionProbe.UPDATE_ONCE)
	assert_eq(probe.ambient_mode, ReflectionProbe.AMBIENT_ENVIRONMENT,
		"La sonde ne doit pas noircir les plantes et surfaces mates à l'ombre")
	assert_true(probe.is_in_group(RoomReflections.GROUP), "Respect du niveau graphique")


func test_vertical_wheel_spokes_keep_their_length_and_finite_basis() -> void:
	var root := Node3D.new()
	add_child_autofree(root)
	var kit := EkondoMesh.new(root, {"bronze": StandardMaterial3D.new()})
	kit.beam(Vector3.ZERO, Vector3.UP, 0.1, "bronze")
	kit.finish()
	var box := (root.get_node("bronze") as MeshInstance3D).get_aabb()
	assert_almost_eq(box.size.y, 1.0, 0.0001)
	assert_almost_eq(box.size.x, 0.1, 0.0001)
	assert_almost_eq(box.size.z, 0.1, 0.0001)


func test_new_canopies_are_fine_grained_above_the_fighters() -> void:
	var room := _court()
	var garden := room.get_node("CourEkondo/VegetationModelee")
	var trees := garden.get_children().filter(func(n: Node) -> bool: return n.has_node("PetitesFeuilles"))
	var data := DataFile.load_dict("res://data/decor/cour_ekondo.json")
	assert_eq(trees.size(), (data.vegetation.arbres as Array).size())
	for index in trees.size():
		var tree := trees[index] as Node3D
		assert_true(absf(tree.position.x) > 10 or absf(tree.position.z) > 10,
			"troncs à l'extérieur des passages")
		var leaves := tree.get_node("PetitesFeuilles") as MultiMeshInstance3D
		assert_eq(leaves.multimesh.instance_count, 1512)
		var crowns: Array[Vector3] = []
		crowns.assign(tree.get_meta("houppiers"))
		var spec: Dictionary = data.vegetation.arbres[index]
		for transform in EkondoVegetation.leaf_transforms(crowns, float(spec.rayon), data.vegetation, int(spec.graine)):
			assert_gt(transform.origin.y, 3.5, "canopée au-dessus des combattants")
			assert_lt(transform.basis.get_scale().x, 0.5, "petites feuilles, pas de grandes cartes")


func test_folded_door_leaves_preserve_the_clear_opening() -> void:
	var room := _court()
	var court := room.get_node("CourEkondo") as Node3D
	for side: int in [-1, 1]:
		var leaf := court.get_node("FerruresPorte/Vantail%d" % side) as Node3D
		for mesh: MeshInstance3D in leaf.find_children("*", "MeshInstance3D", true, false):
			for corner in 8:
				var point := court.to_local(mesh.to_global(mesh.get_aabb().get_endpoint(corner)))
				assert_gte(side * point.x, 1.2, "passage de 2,4 m libre, vantaux et gravures compris")


func test_courtyard_foliage_uses_pbr_without_nearly_black_vertex_tints() -> void:
	for spec: Dictionary in RoomLayout.load_place("cour_armes").data.semis:
		var source := (load(str(spec.modele)) as PackedScene).instantiate()
		for mesh: MeshInstance3D in source.find_children("*", "MeshInstance3D", true, false):
			for surface in mesh.mesh.get_surface_count():
				var material := mesh.get_active_material(surface) as StandardMaterial3D
				assert_true(material != null and material.normal_enabled, "Feuillage avec relief")
				var colors: Variant = mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_COLOR]
				var dark := 0
				var count := 0
				if colors is PackedColorArray:
					count = colors.size()
					for color: Color in colors:
						if maxf(color.r, maxf(color.g, color.b)) < 0.03:
							dark += 1
				assert_lt(float(dark) / maxi(1, count), 0.2,
					"L'ancienne teinte de sommet ne doit pas noircir les feuilles")
		source.free()


func test_new_masonry_leaves_all_story_and_battle_positions_clear() -> void:
	var room := _court()
	var points := PlaceChecks.passage_points("cour_armes", "res://data/bot/chapitre1.json")
	for slot in PlaceChecks.battle_slots("cour_armes"):
		points.append(slot.point)
	for collider: CollisionShape3D in room.get_node("CourEkondo").find_children(
			"*", "CollisionShape3D", true, false):
		for point in points:
			assert_false(PlaceChecks.overlaps(collider, point, PlaceChecks.FIGHTER_RADIUS),
				"Nouvelle maçonnerie sur un accès/acteur/combattant : " + str(point))


func test_low_walls_stop_the_player_before_the_invisible_map_boundary() -> void:
	var room := _court()
	await wait_physics_frames(2)
	var space := room.get_world_3d().direct_space_state
	for pair in [[Vector3(8.7, 0.4, 5), Vector3(9.9, 0.4, 5)],
			[Vector3(0, 0.4, 8.7), Vector3(0, 0.4, 9.9)]]:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(pair[0], pair[1]))
		assert_false(hit.is_empty(), "Le vrai mur doit arrêter le corps, pas seulement la limite cachée")
		if not hit.is_empty():
			assert_true(str(hit.collider.name).begins_with("MurFacade")
				or str(hit.collider.name).begins_with("MurLateral"))
	assert_true(space.intersect_ray(PhysicsRayQueryParameters3D.create(
		Vector3(8.7, 1, 0), Vector3(9.9, 1, 0))).is_empty(), "La porte reste traversable")


func test_courtyard_light_can_face_the_gate_without_changing_other_places() -> void:
	var render := SkyProfile.render_data()
	var normal := SkyProfile.build({"moment": "matin", "lumiere": {}}, "haut", render)
	var local := SkyProfile.build({"moment": "matin", "lumiere": {"azimut": 250}}, "haut", render)
	assert_eq((local.soleil_rotation as Vector3).y, 250.0)
	assert_eq((normal.soleil_rotation as Vector3).y, float(render.soleil.azimut.matin),
		"Sans étalonnage local, la direction régionale reste la même")


func test_understory_stays_outside_walkways_and_uses_one_batch() -> void:
	var room := _court()
	var garden := room.get_node("CourEkondo/VegetationModelee")
	var shrubs := garden.get_node("SousBois") as MultiMeshInstance3D
	assert_eq(shrubs.multimesh.instance_count, 720)
	var stems: Array[Node] = garden.find_children("*TigesSousBois*", "MeshInstance3D", true, false)
	assert_eq(stems.size(), 1, "les touffes ont des tiges regroupées, pas de feuillage flottant")
	if not stems.is_empty():
		assert_almost_eq((stems[0] as MeshInstance3D).mesh.get_aabb().position.y, 0.0, 0.01)
	var spec: Dictionary = DataFile.load_dict("res://data/decor/cour_ekondo.json").vegetation.massifs
	for p: Array in spec.positions:
		assert_true(absf(p[0]) > 10 or absf(p[2]) > 10)
		assert_true(absf(p[0]) > 2.4, "axe de la porte dégagé")


func test_court_morning_keeps_readable_cool_shadows_and_warm_key() -> void:
	var place := RoomLayout.load_place("cour_armes")
	var light: Dictionary = place.data.climat.etalonnage.matin
	var profile := SkyProfile.build({"moment": "matin", "lumiere": light}, "haut")
	assert_gt(profile.soleil_energie, 1.4)
	assert_gt(profile.soleil_couleur.r, profile.soleil_couleur.b)
	assert_gt(profile.ambiance.get_luminance(), 0.3)
	assert_lt(profile.brume_basse, 0.03, "la brume ne blanchit pas la cour")


func test_tree_crowns_spread_sideways_and_background_stays_beyond_the_gate() -> void:
	var spec: Dictionary = DataFile.load_dict("res://data/decor/cour_ekondo.json").vegetation
	for form: Array in spec.formes.values():
		var bounds := AABB(Vector3.ZERO, Vector3.ZERO)
		for p: Array in form:
			bounds = bounds.expand(Vector3(p[0], p[1], p[2]))
		assert_gt(bounds.size.x, 1.5, "couronne large plutôt qu'un bouquet vertical")
	for p: Array in spec.boisement.arbres:
		assert_lt(float(p[2]), -24.0, "plan boisé au-delà de l'enceinte")
		assert_gt(absf(float(p[0])), 3.0, "axe de sortie libre")
	var grove := _court().get_node("CourEkondo/VegetationModelee/BoisementLointain")
	assert_eq(grove.find_children("*", "MeshInstance3D", true, false).size(), 3)
	assert_lt(float(spec.boisement.taille_feuille) * 1.35, 0.8,
		"pas de grandes pointes polygonales dans le fond")
	assert_eq(grove.get_node("Feuillage").multimesh.instance_count, 480)


func test_local_mist_calibration_keeps_weather_rules_and_other_places_unchanged() -> void:
	var conditions := {"moment": "matin", "meteo": ["brume_froide"], "lumiere": {}}
	var normal := SkyProfile.build(conditions, "haut")
	conditions.lumiere = {"brume_intensite": 0.22}
	var local := SkyProfile.build(conditions, "haut")
	assert_almost_eq(local.effets[0].opacite, normal.effets[0].opacite * 0.22, 0.00001)
	assert_lt(local.brouillard_densite, normal.brouillard_densite)
	assert_true(local.brouillard_essentiel)
	assert_eq(local.soleil_energie, normal.soleil_energie)
	assert_eq(conditions.meteo, ["brume_froide"], "la météo de jeu n'est pas changée")
	assert_eq(SkyProfile.build({"moment": "matin", "meteo": ["brume_froide"], "lumiere": {}},
		"haut"), normal, "pas de mutation du catalogue régional")


func test_distant_woodland_and_ridges_do_not_cast_shadows_on_the_duel() -> void:
	var grove := _court().get_node("CourEkondo/VegetationModelee/BoisementLointain")
	for mesh: GeometryInstance3D in grove.get_children():
		assert_eq(mesh.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var ridges := grove.get_node("ReliefsBoises") as MeshInstance3D
	assert_eq(int(ridges.mesh.get_faces().size() / 3), 1152)
	var material := ridges.material_override as StandardMaterial3D
	assert_true(material.vertex_color_is_srgb, "couleurs du relief sans aplat pastel délavé")
	assert_not_null(material.albedo_texture, "herbe des Monts réemployée")
	var faces := ridges.mesh.get_faces()
	for i in range(0, faces.size(), 3):
		assert_lt((faces[i + 1] - faces[i]).cross(faces[i + 2] - faces[i]).y, 0.0,
			"faces horaires vers le ciel, pas de relief éclairé sur son envers")
	assert_eq((ridges.material_override as StandardMaterial3D).shading_mode,
		BaseMaterial3D.SHADING_MODE_PER_PIXEL, "le relief reçoit la lumière du jour et de la nuit")
	var spec: Dictionary = DataFile.load_dict("res://data/decor/cour_ekondo.json").vegetation.boisement
	var previous := 0.0
	for layer: Dictionary in spec.reliefs:
		assert_gt(float(layer.distance), previous)
		assert_lt(rad_to_deg(atan((float(layer.hauteur) + float(layer.amplitude)) / float(layer.distance))),
			9.0, "reliefs sous les sommets, pas un mur devant le panorama")
		previous = float(layer.distance)
		for i in EkondoBackdrop.SECTIONS + 1:
			var ridge := EkondoBackdrop.point(layer, i, 1)
			assert_true(ridge.is_finite())
			assert_lt(ridge.z, -30.0, "relief hors de la zone jouable")
			assert_lt(EkondoBackdrop.point(layer, i, 0).y, 0.0, "pieds sous le sol")


func test_west_canopy_shadow_is_offset_from_the_centre_of_the_duel() -> void:
	var room := _court()
	var tree := room.get_node("CourEkondo/VegetationModelee/arbre_ombre_cour") as Node3D
	for visual: GeometryInstance3D in tree.get_children():
		assert_eq(visual.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"l'arbre hors champ ne doit pas recouvrir le duel d'une ombre uniforme")
	var light: Dictionary = RoomLayout.load_place("cour_armes").data.climat.etalonnage.matin
	var rotation := Vector3(-float(light.elevation), float(light.azimut), 0) * PI / 180
	var ray := -Basis.from_euler(rotation).z
	var top := tree.to_global(Vector3(0, 6, 0))
	var shadow := top + ray * (-top.y / ray.y)
	assert_gt(Vector2(shadow.x, shadow.z).length(), 6.0,
		"centre de l'ombre du contrechamp décalé du centre du terrain ; revue native requise")


func test_distant_terrain_has_rounded_slopes_and_lit_cutout_layers() -> void:
	var spec: Dictionary = DataFile.load_dict("res://data/decor/cour_ekondo.json").vegetation.boisement
	for layer: Dictionary in spec.reliefs:
		var foot := EkondoBackdrop.point(layer, 24, 0)
		var shoulder := EkondoBackdrop.point(layer, 24, 1)
		var crest := EkondoBackdrop.point(layer, 24, 2)
		assert_gt(shoulder.y, foot.y)
		assert_gt(crest.y, shoulder.y)
		var slope := EkondoBackdrop.normal(layer, 24, 1).dot(Vector3.UP)
		assert_lt(slope, 0.999)
		assert_gt(slope, cos(deg_to_rad(35.0)))
	var grove := _court().get_node("CourEkondo/VegetationModelee/BoisementLointain")
	var node := grove.get_node("MassifPeint") as MeshInstance3D
	assert_eq((node.get_meta("couches") as Array).size(), (spec.massif_peint.couches as Array).size())
	assert_eq(node.mesh.get_surface_count(), 1, "un seul lot pour les strates")
	var material := node.material_override as StandardMaterial3D
	assert_eq(material.transparency, BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR)
	assert_eq(material.shading_mode, BaseMaterial3D.SHADING_MODE_PER_PIXEL)
	assert_eq(node.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var colors: PackedColorArray = node.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_true(Array(colors).any(func(c: Color) -> bool: return c.a == 0.0), "raccords atténués")
	assert_true(Array(colors).any(func(c: Color) -> bool: return c.a == 1.0))
	var faces := node.mesh.get_faces()
	for p: Vector3 in faces:
		assert_lt(p.z, -30.0, "tous les panneaux sont hors du praticable")
	for i in range(0, faces.size(), 3):
		assert_lt((faces[i + 1] - faces[i]).cross(faces[i + 2] - faces[i]).z, 0.0,
			"face tournée vers la cour")
	var texture := material.albedo_texture.get_image()
	assert_lte(texture.get_width(), 2048)
	assert_true(texture.get_format() == Image.FORMAT_RGBA8 or texture.is_compressed())


func test_wall_contact_is_soft_and_keeps_the_duel_and_gate_clear() -> void:
	var node := _court().get_node("CourEkondo/PiedsMurets")
	assert_eq(node.find_children("*", "CollisionShape3D", true, false).size(), 0)
	for mesh: GeometryInstance3D in node.get_children():
		assert_eq(mesh.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var soil := node.get_node("TerreContact") as MeshInstance3D
	assert_eq((soil.material_override as StandardMaterial3D).transparency, BaseMaterial3D.TRANSPARENCY_ALPHA)
	for p: Vector3 in soil.mesh.get_faces():
		assert_true(p.is_finite())
		assert_gt(maxf(absf(p.x), absf(p.z)), 8.5, "raccord hors du duel")
		assert_false(absf(p.x) < 2.4 and absf(p.z + 9.6) < 1, "axe de la porte libre")
	var colors: PackedColorArray = soil.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_true(Array(colors).any(func(c: Color) -> bool: return c.a == 0))
	var weeds := node.get_node("Pousses") as MultiMeshInstance3D
	assert_eq(weeds.multimesh.instance_count, 110)
	for foot: Vector3 in weeds.get_meta("pieds"):
		assert_gt(maxf(absf(foot.x), absf(foot.z)), 8.5)


func test_near_tree_uses_bark_relief_and_alpha_sprigs() -> void:
	var garden := _court().get_node("CourEkondo/VegetationModelee")
	var tree := garden.get_node("arbre_modele_0")
	var bark := (tree.get_node("ecorce") as MeshInstance3D).material_override as StandardMaterial3D
	assert_true(bark.normal_enabled)
	assert_not_null(bark.normal_texture)
	var leaves := (tree.get_node("PetitesFeuilles") as MultiMeshInstance3D).material_override as ShaderMaterial
	assert_not_null(leaves.get_shader_parameter("feuillage"))
