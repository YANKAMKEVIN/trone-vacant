extends GutTest
## Lumière cuite (LightmapGI) : la salle du trône a sa carte, les chemins cuits retrouvent les
## volumes construits en jeu, les objets peints gardent la lumière ambiante.


## Chaque lieu cuit et chacun de ses éclairages qui a sa propre cuisson : [lieu, éclairage].
func _baked_places() -> Array:
	var result: Array = []
	for file in DirAccess.get_files_at(RoomLayout.DIR):
		if not file.ends_with(".json"):
			continue
		var data := DataFile.load_dict(RoomLayout.DIR + file)
		if not data.has("lumiere_cuite"):
			continue
		result.append([file.get_basename(), ""])
		for lighting: String in data.get("eclairages", {}):
			if data.eclairages[lighting].has("lumiere_cuite"):
				result.append([file.get_basename(), lighting])
	return result


func test_baked_places_are_listed() -> void:
	var names: Array = []
	for entry: Array in _baked_places():
		names.append("%s:%s" % entry)
	for wanted in ["salle_du_trone:", "salle_du_trone:deuil", "antichambre_trone:",
			"appartements_aube:nuit", "couloir_servantes:", "refuge_maitres:", "maison_soins:"]:
		assert_has(names, wanted)


func test_each_lighting_has_its_own_file() -> void:
	var files: Array = []
	for entry: Array in _baked_places():
		var path := BakedLight.file_of(RoomLayout.load_place(entry[0], entry[1]))
		assert_false(path in files, "%s:%s a sa propre cuisson" % entry)
		files.append(path)


func _place(lighting: String = "", place_id: String = "salle_du_trone",
		autofree: bool = true) -> Node3D:
	var layout := RoomLayout.load_place(place_id, lighting)
	var place := Node3D.new()
	place.name = "Lieu"
	if autofree:
		add_child_autofree(place)
	else:
		add_child(place)
	RoomBuilder.build(layout, place)
	RoomLighting.build(layout, place, false)
	return place


func test_every_baked_place_has_its_file() -> void:
	for entry: Array in _baked_places():
		var layout := RoomLayout.load_place(entry[0], entry[1])
		var moments: Array[String] = BakedLight.moments_of(layout)
		for moment in moments:
			var path := BakedLight.file_of(layout, moment)
			assert_false(path.is_empty(), "%s:%s" % entry)
			assert_true(ResourceLoader.exists(path), "%s cuit (tools/cuire_lumiere.sh)" % path)


## Une carte allégée (tools/lumiere/alleger.sh) garde toutes les tranches que ses utilisateurs
## lisent : sinon un volume prendrait la lumière d'une tranche absente.
func test_every_user_reads_an_existing_slice() -> void:
	for entry: Array in _baked_places():
		var layout := RoomLayout.load_place(entry[0], entry[1])
		for moment in BakedLight.moments_of(layout):
			var path := BakedLight.file_of(layout, moment)
			if not ResourceLoader.exists(path):
				continue
			var data := load(path) as LightmapGIData
			var textures: Array = data.get("lightmap_textures")
			assert_eq(textures.size(), 1, path)
			var layers := (textures[0] as TextureLayered).get_layers()
			var users: Array = data.get("user_data")
			for i in range(0, users.size(), 4):
				assert_lt(int(users[i + 2]), layers, "%s : %s" % [path, users[i]])


func test_outdoor_place_has_one_file_per_moment() -> void:
	var layout := RoomLayout.load_place("kelenga")
	assert_true(BakedLight.by_moment(layout))
	assert_eq(BakedLight.file_of(layout, "nuit"), "res://assets/lumiere/kelenga/nuit.lmbake")
	# Sans moment : celui du lieu (le jour à Kelenga).
	assert_eq(BakedLight.file_of(layout), "res://assets/lumiere/kelenga/jour.lmbake")
	assert_false(BakedLight.by_moment(RoomLayout.load_place("salle_du_trone")))


func test_outdoor_baked_places_are_in_the_open() -> void:
	for entry: Array in _baked_places():
		var layout := RoomLayout.load_place(entry[0], entry[1])
		if not BakedLight.by_moment(layout):
			continue
		var conditions := PlaceClimate.conditions(ClimateCatalog.shared(), layout.data.get("climat", {}))
		assert_false(conditions.is_empty() or bool(conditions.interieur),
			"%s : une cuisson par moment suppose le plein air" % entry[0])


func test_traced_terrain_and_paths_have_uv2() -> void:
	var place := _place("", "ekok")
	var terrain := place.find_child("Terrain", true, false) as MeshInstance3D
	assert_not_null(terrain)
	assert_true(BakedLight.has_uv2(terrain.mesh), "le terrain tracé reçoit la carte")
	assert_gt((terrain.mesh as ArrayMesh).lightmap_size_hint.x, 100)
	var paths := place.find_children("Voie_*", "MeshInstance3D", true, false)
	assert_gt(paths.size(), 0)
	for path: MeshInstance3D in paths:
		assert_true(BakedLight.has_uv2(path.mesh), "%s reçoit la carte" % path.name)
	BakedLight.prepare(place)
	assert_eq(terrain.gi_mode, GeometryInstance3D.GI_MODE_STATIC)


func test_running_water_takes_nothing_from_the_bake() -> void:
	var place := _place("", "kossa")
	BakedLight.prepare(place)
	var water := place.get_node_or_null("Salle/EauVive")
	assert_not_null(water, "Kossa a son eau vive")
	if water != null:
		for node in water.find_children("*", "GeometryInstance3D", true, false):
			assert_eq((node as GeometryInstance3D).gi_mode, GeometryInstance3D.GI_MODE_DISABLED,
				"%s : l'eau garde ses UV2 pour ses rives" % node.name)


func test_place_without_bake_gets_nothing() -> void:
	var layout := RoomLayout.from_data({"id": "essai", "size": {"width": 4, "depth": 4, "height": 3}})
	var place := Node3D.new()
	add_child_autofree(place)
	assert_null(BakedLight.attach(layout, place))


## Chaque lieu est bâti une fois pour tous ses moments, puis libéré aussitôt : avec la
## soixantaine de lieux en plein air, garder chaque construction jusqu'à la fin du test dépassait
## le plafond de corps physiques de Jolt (10 240).
func test_every_baked_user_is_found_in_the_built_room() -> void:
	for entry: Array in _baked_places():
		var layout := RoomLayout.load_place(entry[0], entry[1])
		var place := _place(entry[1], entry[0], false)
		for moment in BakedLight.moments_of(layout):
			var gi := BakedLight.attach(layout, place, moment)
			assert_not_null(gi)
			if gi == null:
				continue
			_check_users(layout, entry, gi)
			place.remove_child(gi)
			gi.free()
		remove_child(place)
		place.free()


func _check_users(layout: RoomLayout, entry: Array, gi: LightmapGI) -> void:
	var data := gi.light_data
	# Une salle a sol, murs, plafond… ; une route en plein air peut n'avoir que son terrain
	# et ses voies (pierre du serment : 4).
	var least := 1 if BakedLight.by_moment(layout) else 5
	assert_gte(data.get_user_count(), least, "%s:%s" % entry)
	for i in data.get_user_count():
		var node := gi.get_node_or_null(data.get_user_path(i)) as MeshInstance3D
		assert_not_null(node, "chemin cuit retrouvé : %s" % data.get_user_path(i))
		if node != null:
			var built := node.mesh is PrimitiveMesh and (node.mesh as PrimitiveMesh).add_uv2
			assert_true(built or BakedLight.has_uv2(node.mesh),
				"%s a ses UV2" % data.get_user_path(i))
			assert_eq(node.gi_mode, GeometryInstance3D.GI_MODE_STATIC)


func test_props_and_effects_keep_the_ambient_light() -> void:
	var place := _place()
	BakedLight.prepare(place)
	var props := place.get_node("Salle/Objets")
	for node in props.find_children("*", "MeshInstance3D", true, false):
		assert_eq((node as GeometryInstance3D).gi_mode, GeometryInstance3D.GI_MODE_DISABLED)
	for node in place.get_node("Lumieres").find_children("*", "GeometryInstance3D", true, false):
		assert_eq((node as GeometryInstance3D).gi_mode, GeometryInstance3D.GI_MODE_DISABLED)


func test_names_are_the_same_on_every_build() -> void:
	var first := _place()
	BakedLight.prepare(first)
	var second := _place()
	BakedLight.prepare(second)
	var a: Array[String] = []
	var b: Array[String] = []
	for node in first.find_children("*", "MeshInstance3D", true, false):
		a.append(str(first.get_path_to(node)))
	for node in second.find_children("*", "MeshInstance3D", true, false):
		b.append(str(second.get_path_to(node)))
	assert_eq(a, b)


func test_fill_matches_the_climate_glow_of_a_covered_room() -> void:
	# La tour de Mvondo est couverte mais prend son ciel du climat (nuit des Hautes Terres) :
	# la cuisson la rendait chaude et claire avec l'ambiance du fichier (bug du lot 3).
	var layout := RoomLayout.load_place("tour_mvondo")
	var conditions := PlaceClimate.conditions(ClimateCatalog.shared(), layout.data.climat)
	var glow: Color = SkyProfile.build(conditions, "haut").ambiance
	var fill := BakedLight.fill_light(layout)
	assert_eq(fill[0], glow)
	assert_almost_eq(fill[1], 1.5, 0.001)


func test_fill_of_a_closed_room_uses_its_ambient() -> void:
	var fill := BakedLight.fill_light(RoomLayout.load_place("couloir_sans_lune"))
	assert_eq(fill[0], Color("2a3442"))
	assert_almost_eq(fill[1], 1.3 * 1.5, 0.001)
	var forced := BakedLight.fill_light(RoomLayout.load_place("couloir_servantes"))
	assert_eq(forced[0], Color("3d4f88"), "remplissage.couleur l'impose")
	var throne := BakedLight.fill_light(RoomLayout.load_place("salle_du_trone"))
	assert_almost_eq(throne[1], 2.2, 0.01, "réglage du lot 1 gardé")
