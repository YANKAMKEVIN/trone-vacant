extends GutTest
## Restes de décor du prologue refusés par la revue croisée du 26/12 : chambre noire la nuit, cascade qui flottait,
## cour nue. Chaque défaut a son contrôle.


func _place(id: String, lighting: String = "") -> Node3D:
	var place := Node3D.new()
	place.name = "Lieu"
	add_child_autofree(place)
	RoomBuilder.build(RoomLayout.load_place(id, lighting), place)
	return place


func test_bedroom_night_is_moonlit() -> void:
	var data := RoomLayout.load_place("appartements_aube", "nuit").data
	assert_false(data.has("moon"), "une lune derrière le plafond n'éclaire rien")
	var fill := Color(str(data.ambient.color))
	assert_gt(fill.b, fill.r * 1.4, "ombres bleu-violet")
	assert_gt(fill.get_luminance() * float(data.ambient.energy), 0.8, "le remplissage porte la pièce")
	for shaft: Dictionary in data.light_shafts:
		assert_gt(float(shaft.light), 0.0, "%s éclaire le sol" % shaft.id)
	for torch: Dictionary in data.torches:
		assert_false(bool(torch.get("flame", true)), "aucune flamme ne vole le regard au groupe")


func test_bedroom_furniture_reads_as_wood_and_no_flame_floats() -> void:
	for lighting: String in ["fete", "nuit"]:
		var data := RoomLayout.load_place("appartements_aube", lighting).data
		for torch: Dictionary in data.torches:
			assert_false(bool(torch.get("flame", true)), "%s : flamme sans support" % lighting)
	var bed := _place("appartements_aube", "nuit").get_node("Salle/Objets/lit_nale")
	var mesh := bed.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var paint := mesh.get_active_material(0) as BaseMaterial3D
	assert_gt(paint.albedo_color.r, 2.0, "bois éclairci")
	assert_eq(paint.albedo_color.a, 1.0)


func test_moon_draws_the_bay_flat_on_the_floor() -> void:
	var root := Node3D.new()
	add_child_autofree(root)
	var shafts := LightShafts.build(RoomLayout.load_place("appartements_aube", "nuit").data.light_shafts, root)
	var patch := shafts.get_node("lune_nord/Dessin") as Node3D
	assert_almost_eq(patch.global_position.y, 0.05, 0.001)
	assert_almost_eq(patch.global_basis.y.dot(Vector3.UP), 1.0, 0.001, "à plat malgré l'inclinaison du rayon")
	assert_between(patch.global_position.z, -5.5, -1.0, "entre la baie et le tapis")


func test_moonbeam_comes_from_the_north_bay_and_reaches_nale() -> void:
	var data := RoomLayout.load_place("appartements_aube", "nuit").data
	var shaft: Dictionary = data.light_shafts[0]
	var bay: Dictionary = {}
	for hanging: Dictionary in data.hangings:
		if hanging.id == "baie_nord":
			bay = hanging
	assert_almost_eq(float(shaft.from[0]), float(bay.position[0]), 0.3)
	assert_almost_eq(float(shaft.from[2]), float(bay.position[2]), 0.3)
	# Au-dessus de Nalé (0, -3,75), le rayon passe à hauteur de visage.
	var run := (-3.75 - float(shaft.from[2])) / float(shaft.direction[2])
	var height := float(shaft.from[1]) + run * float(shaft.direction[1])
	assert_between(height, 0.8, 2.0)


## Bug : une seconde lampe flottait au-dessus de celle que chevet.glb porte déjà.
func test_bedside_tables_carry_a_single_lamp() -> void:
	var place := _place("appartements_aube")
	assert_not_null(place.get_node_or_null("Salle/Palais/Poutres"))
	var tables: Array = RoomLayout.load_place("appartements_aube").data.props.filter(
		func(p: Dictionary) -> bool: return str(p.id).begins_with("chevet"))
	assert_eq(tables.size(), 3)
	for mesh: MeshInstance3D in place.get_node("Salle/Palais").find_children("*", "MeshInstance3D", true, false):
		var box := mesh.global_transform * mesh.get_aabb()
		for table: Dictionary in tables:
			var above := AABB(Vector3(table.position[0] - 0.4, float(table.height), table.position[2] - 0.4), Vector3(0.8, 1.2, 0.8))
			assert_false(box.intersects(above), "%s au-dessus de %s" % [mesh.name, table.id])


func test_gate_waterfall_starts_on_rock_and_ends_in_its_bowl() -> void:
	var data := RoomLayout.load_place("portes_veilleuses").data
	var spec: Dictionary = data.chutes[0]
	assert_almost_eq(float(spec.faite[1]), float(data.murs.nord), 0.3, "l'eau part du faîte de la falaise")
	assert_gt(float(spec.vasque[1]) - 1.3, 6.5, "la vasque et sa console restent au-dessus de l'arc")
	assert_lt(float(spec.largeur), float(spec.rayon) * 1.6, "l'eau tombe dans la vasque, pas à côté")
	assert_false(data.has("cascades"), "plus de ruban qui s'arrête en l'air")
	var fall := _place("portes_veilleuses").get_node("Salle/Chutes/cascade_portail")
	var sheet := (fall.get_node("Eau") as MeshInstance3D).get_aabb()
	var pool: Node3D = fall.get_node("Nappe")
	assert_lt(sheet.position.y, pool.position.y + 0.02, "le voile touche l'eau de la vasque")
	assert_gt(sheet.end.y, float(spec.faite[1]) - 0.05)
	assert_gt(sheet.size.z, 0.3, "un volume, pas un panneau")
	assert_true(fall.find_children("*", "CollisionShape3D", true, false).is_empty())


func test_gate_cliff_wears_the_same_rock_as_its_neighbours() -> void:
	var place := _place("portes_veilleuses")
	for mesh: MeshInstance3D in place.get_node("Salle/Objets/falaise_blender").find_children("*", "MeshInstance3D", true, false):
		assert_true(mesh.material_override is ShaderMaterial)
	assert_eq(place.get_node("Salle/Dehors/Falaises").get_child_count(), 3)


func test_courtyard_has_galleries_a_cornice_and_a_skyline() -> void:
	var place := _place("grande_cour", "fete")
	for path in ["Ouest", "Est", "NordOuest", "NordEst", "Sud", "Corniche"]:
		assert_not_null(place.get_node_or_null("Salle/Palais/" + path), path)
	for grove in ["palais_lointain", "maisons_hautes", "tours"]:
		assert_not_null(place.get_node_or_null("Salle/Dehors/" + grove), grove)


## Les poteaux arrêtent le joueur : aucun sur un point de passage, un acteur ou un invité.
func test_gallery_posts_leave_the_passages_free() -> void:
	var place := _place("grande_cour", "fete")
	var posts := place.get_node("Salle/Palais").find_children("Poteau*", "StaticBody3D", true, false)
	posts.append_array(place.get_node("Salle/Palais").find_children("@StaticBody3D*", "StaticBody3D", true, false))
	assert_eq(posts.size(), 18, "6 à l'ouest, 6 à l'est, 3 de chaque côté de la porte")
	var points: Array[Vector2] = [Vector2(0, 9)]
	for file in ["grande_cour", "grande_cour.ch14", "grande_cour.ch14_palais"]:
		var data := DataFile.load_dict("res://data/recit/declencheurs/%s.json" % file)
		for entry: Dictionary in (data.get("declencheurs", []) as Array) + (data.get("acteurs", []) as Array):
			points.append(Vector2(entry.position[0], entry.position[1]))
	for guest: Dictionary in DataFile.load_dict(VillageLife.PATH % "grande_cour").habitants:
		points.append(Vector2(guest.position[0], guest.position[1]))
	for post: Node3D in posts:
		for point in points:
			assert_gt(Vector2(post.global_position.x, post.global_position.z).distance_to(point), 0.6, "poteau sur %s" % point)


func test_lanterns_hang_and_shine_at_the_feast_only() -> void:
	for lighting: String in ["fete", "couronnement", "nuit", "siege", "aube"]:
		var gallery := _place("grande_cour", lighting).get_node("Salle/Palais/Ouest")
		var lit := lighting in ["fete", "couronnement"]
		assert_eq(gallery.get_node_or_null("lanterne") != null, lit, "%s : lanternes décrochées hors fête" % lighting)
		var window := (gallery.get_node("fenetre") as MeshInstance3D).material_override as StandardMaterial3D
		assert_eq(window.emission_enabled, lit, lighting)


## La lisse et les solives traversaient les bannières : elles pendent devant toute la charpente.
func test_banners_hang_in_front_of_the_galleries() -> void:
	var place := _place("grande_cour", "fete")
	var west := place.get_node("Salle/Palais/Ouest/bois") as MeshInstance3D
	var front := (west.global_transform * west.get_aabb()).end.x
	var north := place.get_node("Salle/Palais/NordOuest/bois") as MeshInstance3D
	var north_front := (north.global_transform * north.get_aabb()).end.z
	for hanging: Dictionary in RoomLayout.load_place("grande_cour").data.hangings:
		if absf(float(hanging.yaw_deg)) == 90.0:
			assert_lt(absf(float(hanging.position[0])), absf(front), hanging.id)
		else:
			assert_gt(float(hanging.position[2]), north_front, hanging.id)


func test_low_tier_keeps_the_griot_within_the_budget() -> void:
	var spec := DataFile.load_dict(VillageLife.PATH % "grande_cour")
	assert_eq(VillageLife.crowd("bas", spec), 1)
	assert_eq(VillageLife.crowd("haut", spec), 16)
	var first: Array = (spec.habitants as Array).filter(func(g: Dictionary) -> bool: return bool(g.get("priorite", false)))
	assert_eq(first.size(), 1)
	assert_eq(str(first[0].id), "griot")


## Le décor masqué au niveau bas gardait un mur invisible.
func test_hidden_props_are_not_solid() -> void:
	var place := _place("grande_cour", "fete")
	var shape := place.get_node("Salle/Objets/plante_no").find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D
	for tier: String in ["bas", "haut"]:
		Graphics.apply(tier)
		Graphics.apply_to_scene(place)
		await get_tree().process_frame
		assert_eq(shape.disabled, tier == "bas", tier)
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func test_feast_guests_stand_for_the_feast_only_and_know_their_gestures() -> void:
	var gestures: Dictionary = DataFile.load_dict(WorkPose.PATH).gestes
	var guests: Array = DataFile.load_dict(VillageLife.PATH % "grande_cour").habitants
	assert_between(guests.size(), 12, VillageLife.crowd("haut"))
	for guest: Dictionary in guests:
		assert_eq(str(guest.si), "eclairage=fete", guest.id)
		assert_has(gestures, guest.geste)


## La chute ne se voyait jamais au cadrage de départ : à l'arrivée, la caméra lève les yeux, puis revient seule.
func test_arrival_at_the_gate_looks_up_to_the_fall_then_settles() -> void:
	var state := GameState.new()
	state.place = "portes_veilleuses"
	state.position = Vector3(0, 0, 6)
	var place := Place.create(state)
	add_child_autofree(place)
	var rig := place.camera_rig
	rig.in_dialogue = false
	var usual := deg_to_rad(float(rig.settings.pitch_deg))
	var fall := _fall_top(rig)
	assert_lt(fall - rig.pitch, deg_to_rad(float(rig.settings.fov_deg)) / 2.0, "le haut de la chute est dans le cadre")
	rig.tilt_by(0.0)
	place.player.global_position += Vector3(0, 0, -3)
	for i in 240:
		rig._physics_process(1.0 / 60.0)
	assert_almost_eq(rig.pitch, usual, 0.01, "retour au cadrage d'exploration")


func test_other_arrivals_keep_the_usual_framing() -> void:
	for at: Vector3 in [Vector3(0, 0, -2), Vector3(3.6, 0, 3.6)]:
		var state := GameState.new()
		state.place = "portes_veilleuses"
		state.position = at
		var place := Place.create(state)
		add_child_autofree(place)
		assert_almost_eq(rad_to_deg(place.camera_rig.pitch), float(place.camera_rig.settings.pitch_deg), 0.1)


## Angle (rad) sous lequel la caméra d'arrivée voit le bord haut de la chute.
func _fall_top(rig: FollowCamera) -> float:
	var lip: Array = RoomLayout.load_place("portes_veilleuses").data.chutes[0].faite
	var back := float(rig.settings.distance)
	var eye := Vector2(6.0 + back * cos(rig.arm_pitch()), 1.0 - back * sin(rig.arm_pitch()))
	return atan2(float(lip[1]) - eye.y, eye.x - float(lip[2]))


func test_bowl_overflow_reaches_the_ground_beside_the_path() -> void:
	var spec: Dictionary = RoomLayout.load_place("portes_veilleuses").data.chutes[0]
	assert_false(spec.has("lisere"))
	var fall := _place("portes_veilleuses").get_node("Salle/Chutes/cascade_portail")
	assert_lt((fall.get_node("Eau") as MeshInstance3D).get_aabb().position.y, 0.1, "le filet va jusqu'aux dalles")
	for spout: Array in spec.filets:
		var away := Vector2(spout[0], spout[1]).distance_to(Vector2(spec.vasque[0], spec.vasque[2]))
		assert_between(away, float(spec.rayon) * 0.9, float(spec.rayon) * 1.15, "il part du bord")
		assert_gt(absf(float(spout[0])), 1.0, "le milieu du chemin reste libre")
