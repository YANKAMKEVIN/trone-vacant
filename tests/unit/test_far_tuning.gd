extends GutTest
## Réglages du lointain et du ciel propres à un lieu (Crêtes, Sentier, Forêt des brumes) : ils ne touchent ni la
## région partagée ni les autres lieux.

const TUNED: Array[String] = ["cretes", "foret_brumes", "passe_basse", "sentier_brumes"]
## Lieux de plain-pied (sans arête) qui dominent aussi la mer de nuages en bancs.
const FLAT_ABOVE_CLOUDS: Array[String] = ["cercle_rois", "ecole_monts"]
const PINE := "res://data/decor/pin_monts.json"


func test_own_settings_leave_the_shared_region_alone() -> void:
	var region := FarLayout.region_data("monts_voiles")
	var before := region.duplicate(true)
	var own := FarLayout.tuned(region, {"mer_nuages": {"altitude": 5.0}, "repere": {"forme": "massif"}, "pied_brume": 3.0,
		"pics": [{}], "anneaux": {"pins": {"absent": true}}, "reperes_lieux": {"ecole": {"eperon": {"forme": "massif"}}}})
	assert_eq(float(own.mer_nuages.altitude), 5.0)
	assert_eq(float(own.mer_nuages.rayon), float(before.mer_nuages.rayon), "le reste est gardé")
	assert_eq(str(own.repere.forme), "massif")
	assert_true(bool(own.anneaux[0].absent))
	assert_eq(str(own.reperes_lieux[0].eperon.forme), "massif")
	assert_eq(region, before, "région partagée inchangée")


func test_new_options_are_asked_for_by_a_few_places_only() -> void:
	var found: Array[String] = []
	for file in DirAccess.get_files_at("res://data/lieux"):
		if file.ends_with(".json"):
			var data := DataFile.load_dict("res://data/lieux/" + file)
			var own: Dictionary = (data.get("lointain", {}) as Dictionary).get("reglages", {})
			var ridge := (data.get("trace", {}) as Dictionary).has("arete")
			var banks := (own.get("mer_nuages", {}) as Dictionary).has("bancs")
			assert_eq(ridge or file.get_basename() in FLAT_ABOVE_CLOUDS, banks, file)
			if ridge:
				found.append(file.get_basename())
	found.sort()
	assert_eq(found, TUNED)
	var shared := FarLayout.region_data("monts_voiles")
	assert_false((shared.mer_nuages as Dictionary).has("bancs"))
	assert_false((shared.repere as Dictionary).has("forme"))


func test_mountain_falls_from_its_summit_and_a_mesa_stays_flat() -> void:
	var last := 1.1
	for i in 11:
		var h := MountainMesh.flank(i / 10.0, 0.0)
		assert_lt(h, last)
		last = h
	assert_eq(MountainMesh.flank(0.3, 0.35), 1.0, "plateau")
	assert_almost_eq(MountainMesh.flank(1.0, 0.35), 0.0, 0.001)


func test_mountains_share_one_draw_and_drown_their_foot_in_haze() -> void:
	var peaks: Array[Dictionary] = [{"pied": Vector3.ZERO, "hauteur": 40.0, "rayon": 60.0, "graine": 2},
		{"pied": Vector3(200, 0, 0), "hauteur": 30.0, "rayon": 50.0, "graine": 3}]
	var mesh := MountainMesh.build(peaks, Color(0.5, 0.5, 0.5))
	assert_eq(mesh.get_surface_count(), 1)
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var tones: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	assert_almost_eq(tones[0].a, 0.0, 0.01, "cime nette")
	for i in points.size():
		if points[i].y <= 0.0:
			assert_almost_eq(tones[i].a, 1.0, 0.01, "pied dans la brume")


func test_cloud_sea_faces_the_sky() -> void:
	var mesh := CloudSea.grid(1000.0)
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for i in range(0, index.size(), 3):
		var turn := (points[index[i + 1]] - points[index[i]]).cross(points[index[i + 2]] - points[index[i]])
		if turn.y >= 0.0:
			assert_lt(turn.y, 0.0, "face %d tournée vers le bas" % (i / 3))
			return
	assert_almost_eq(mesh.get_aabb().size.x, 2000.0, 5.0)


## Bug : la lune diffusée par le brouillard blanchissait refuge et pins lointains.
func test_moon_and_scatter_are_place_settings() -> void:
	var plain := SkyProfile.build({"moment": "nuit", "lumiere": {}}, "moyen")
	assert_eq(float(plain.diffusion), 0.15, "comme avant sans réglage")
	assert_eq(plain.astre, {})
	for id: String in ["sentier_brumes", "foret_brumes"]:
		var night: Dictionary = RoomLayout.load_place(id).data.climat.etalonnage.nuit
		assert_lt(float(night.diffusion), 0.05, id)
		assert_between(float(night.astre.deg[0]), 8.0, 24.0, "%s : lune dans le cadre de la caméra de jeu" % id)


func test_sown_pines_never_stand_on_the_way() -> void:
	for id: String in ["sentier_brumes", "foret_brumes"]:
		var layout := RoomLayout.load_place(id)
		var total := 0
		for line: Dictionary in layout.data.dehors.pins:
			if not line.has("semis"):
				continue
			assert_eq(str(line.modele), PINE)
			for tree in PineGrove.sown(line.semis, layout):
				total += 1
				assert_gt(layout.field().sample(layout.field().f, Vector2(tree.x, tree.z)), 1.5, "%s : pin sur le chemin" % id)
		assert_gt(total, 25, "%s : une forêt" % id)


func test_stele_has_rock_groove_and_glow() -> void:
	var node := PropPlacer.place({"id": "s", "model": "res://data/decor/stele_sommet.json", "position": [0, 0, 0],
		"height": 4.2, "collider": "cylinder"})
	autofree(node)
	var mesh := (node.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D)
	assert_eq(mesh.mesh.get_surface_count(), 3)
	assert_true((mesh.get_active_material(2) as StandardMaterial3D).emission_enabled, "glyphes turquoise")
	assert_almost_eq(PropPlacer.bounds(node).end.y, 4.2, 0.1)


func test_pine_underside_is_lighter_only_when_its_data_asks() -> void:
	var spec := DataFile.load_dict(PINE)
	var plain := spec.duplicate(true)
	plain.nappe.erase("ton_dessous")
	plain.nappe.erase("ton_pied")
	var tones: Array[float] = []
	for one: Dictionary in [plain, spec]:
		var arrays := PineMesh.build(one, str(one.formes.keys()[0]), 0).surface_get_arrays(0)
		var total := 0.0
		for color: Color in arrays[Mesh.ARRAY_COLOR]:
			total += color.g
		tones.append(total / (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).size())
	assert_gt(tones[1], tones[0] + 0.01)


func test_land_shaping_never_moves_the_way() -> void:
	for id: String in ["cretes", "sentier_brumes"]:
		var layout := RoomLayout.load_place(id)
		var field := layout.field()
		var asked: Array = layout.trail.data.reliefs
		layout.trail.data.reliefs = []
		var plain := TrailField.build(layout.trail, Vector2(layout.size.x, layout.size.z))
		layout.trail.data.reliefs = asked
		var changed := 0
		var moved := 0
		for k in field.f.size():
			if field.f[k] <= 0.0:
				moved += int(field.height[k] != plain.height[k] or field.ground[k] != plain.ground[k])
			elif absf(field.ground[k] - plain.ground[k]) > 0.5:
				changed += 1
		assert_eq(moved, 0, "%s : le praticable ne bouge pas" % id)
		assert_eq(field.f, plain.f, "%s : mêmes bords" % id)
		assert_gt(changed, 20, "%s : le relief change dehors" % id)


func test_fine_terrain_keeps_the_grid_under_the_feet() -> void:
	var layout := RoomLayout.load_place("cretes")
	var field := layout.field()
	var points: PackedVector3Array = RidgeGround.fine_mesh(field, 2).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	assert_eq(points.size(), (field.columns * 2 - 1) * (field.rows * 2 - 1))
	var worst := 0.0
	for at in points:
		var flat := Vector2(at.x, at.z)
		if field.sample(field.f, flat) <= 0.0:
			worst = maxf(worst, absf(at.y - field.sample(field.ground, flat)))
	assert_lt(worst, 0.001)


func test_shadow_and_mist_options_default_to_before() -> void:
	assert_eq(float(SkyProfile.build({"moment": "nuit", "lumiere": {}}, "moyen").ombre_opacite), 1.0)
	assert_eq(float(SkyProfile.build({"moment": "nuit", "lumiere": {"ombre_opacite": 0.7}}, "moyen").ombre_opacite), 0.7)
	var spec := {"couleur": "5a73a6", "opacite": 0.4, "nappes": [[0, 0, 0, 10, 4]]}
	for near: Variant in [null, [9, 20]]:
		if near != null:
			spec["pres"] = near
		var mist := PlaceOutside._mist(spec)
		assert_eq((mist.material_override as ShaderMaterial).get_shader_parameter("pres"),
			null if near == null else Vector2(9, 20))
		mist.free()


func test_a_plateau_has_no_horn_above_it() -> void:
	var mesa: Array[Dictionary] = [{"pied": Vector3.ZERO, "hauteur": 40.0, "rayon": 60.0, "plateau": 0.35, "graine": 9}]
	assert_lt(MountainMesh.build(mesa, Color.WHITE).get_aabb().end.y, 40.01)


## Un lieu qui retire l'anneau des crêtes découvre le repère de la région : le cône nu y ferait un
## polygone pâle devant la peinture (cour d'armes, lot 2). Il prend une autre forme.
func test_no_bare_cone_where_the_ridges_are_gone() -> void:
	var seen := 0
	for id: String in ["cour_armes", "cretes", "foret_brumes", "sentier_brumes"]:
		var place: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lieux/%s.json" % id))
		var tuning: Dictionary = place.lointain.reglages
		if not bool((tuning.anneaux.get("cretes", {}) as Dictionary).get("absent", false)):
			continue
		seen += 1
		assert_has(["fumee", "massif"], String((tuning.get("repere", {}) as Dictionary).get("forme", "")), id)
	assert_eq(seen, 4, "les quatre lieux du lot 2 montrent la peinture")
