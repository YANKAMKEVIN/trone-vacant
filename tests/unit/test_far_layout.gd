extends GutTest
## Le lointain (voie C, lot C1) : relief commun à la région, anneaux qui ne coupent jamais le
## praticable, repère qui garde sa direction d'un lieu à l'autre, bâtiments vus de loin cachés
## dans leur propre lieu, mer de nuages sous tout.

const PLACES: Array[String] = ["sentier_brumes", "ecole_monts", "cour_armes", "cercle_rois", "foret_brumes"]

var region: Dictionary


func before_each() -> void:
	region = FarLayout.region_data("monts_voiles")


func _far(id: String) -> Dictionary:
	return FarLayout.for_place(RoomLayout.load_place(id).data)


func test_every_outdoor_place_of_chapter_one_has_a_distance() -> void:
	assert_false(region.is_empty(), "données du lointain des Monts")
	for id in PLACES:
		assert_false(_far(id).is_empty(), "%s a son lointain" % id)
	assert_true(_far("refuge_maitres").is_empty(), "un intérieur n'en a pas")


func test_relief_is_the_same_every_time() -> void:
	var p := Vector2(123.4, -321.0)
	assert_eq(FarLayout.relief(region, p), FarLayout.relief(region, p))
	assert_eq(FarLayout.ring_profile(_far("ecole_monts"), region.anneaux[1]),
		FarLayout.ring_profile(_far("ecole_monts"), region.anneaux[1]))


func test_folded_mountains_keep_the_ridge_and_stay_outside_the_playable_ground() -> void:
	var far := _far("sentier_brumes")
	var scenery := FarScenery.new()
	add_child_autofree(scenery)
	for ring: Dictionary in region.anneaux:
		if float(ring.get("plis", 0.0)) <= 0.0: continue
		var profile := FarLayout.ring_profile(far, ring)
		var ridge := scenery._folded_ridge(ring, profile, Color("283446"), -62.0)
		var vertices: PackedVector3Array = ridge.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var outside := true
		var finite := true
		var nearest := INF
		var farthest := 0.0
		for p in vertices:
			var radius := Vector2(p.x, p.z).length()
			outside = outside and radius > float(far.rayon_lieu)
			finite = finite and p.is_finite()
			nearest = minf(nearest, radius)
			farthest = maxf(farthest, radius)
		assert_true(outside, "le relief ne peut pas recouvrir le sentier")
		assert_true(finite)
		assert_gt(farthest - nearest, 5.0, "les flancs ont une profondeur réelle")
		assert_eq(vertices[0], profile[0], "le sommet conserve son repère régional")
		assert_eq(ridge.mesh.get_surface_count(), 1, "un seul dessin par crête")


func test_region_and_place_coordinates_are_inverse() -> void:
	var far := _far("sentier_brumes")
	far.cap = 0.7
	var local := Vector2(12.0, -30.0)
	assert_almost_eq(FarLayout.to_local(far, FarLayout.to_region(far, local)), local, Vector2(0.001, 0.001))


## Aucun anneau ni arbre ne pousse sur le praticable : tout est au-delà de la demi-diagonale.
func test_rings_never_cut_the_playable_ground() -> void:
	for id in PLACES:
		var far := _far(id)
		var size: Dictionary = RoomLayout.load_place(id).data.size
		var half := Vector2(float(size.width), float(size.depth)) * 0.5
		for ring: Dictionary in region.anneaux:
			for p in FarLayout.ring_profile(far, ring):
				assert_true(absf(p.x) > half.x or absf(p.z) > half.y, "%s, %s : %s" % [id, ring.id, p])
			for t in FarLayout.forest_trees(far, ring):
				assert_true(Vector2(t.x, t.z).length() > half.length(), "%s : arbre en %s" % [id, t])


## Les rangs lointains montent au-dessus des proches, dans la bande que voit la caméra de jeu
## (entre l'horizon et une quinzaine de degrés) : le lointain se lit sans lever les yeux. Au-delà
## du dernier anneau, le panorama peint prend le relais (pics enneigés au-dessus des crêtes).
func test_far_ranges_sit_in_the_band_the_game_camera_sees() -> void:
	for id in PLACES:
		var far := _far(id)
		var tops: Array[float] = []
		for ring: Dictionary in region.anneaux:
			var best := -90.0
			for p in FarLayout.ring_profile(far, ring):
				best = maxf(best, rad_to_deg(atan2(p.y, Vector2(p.x, p.z).length())))
			tops.append(best)
		assert_gt(tops[-1], 2.0, "%s : les sommets dépassent l'horizon (%s)" % [id, tops])
		assert_lt(tops[-1], 17.0, "%s : les sommets restent dans le cadre (%s)" % [id, tops])


func test_samples_follow_the_step_within_bounds() -> void:
	var far := _far("ecole_monts")
	for ring: Dictionary in region.anneaux:
		var n := FarLayout.ring_samples(far, ring)
		assert_between(n, FarLayout.SAMPLES_MIN, FarLayout.SAMPLES_MAX)
		if String(ring.nature) == "foret":
			assert_eq(FarLayout.forest_trees(far, ring).size(), n * int(ring.get("rangs", 1)))
		else:
			assert_eq(FarLayout.forest_trees(far, ring).size(), 0)


func test_veil_grows_with_distance_within_bounds() -> void:
	var near := FarLayout.veil(region, 10.0)
	var far := FarLayout.veil(region, 5000.0)
	assert_almost_eq(near, float(region.voile.min), 0.001)
	assert_almost_eq(far, float(region.voile.max), 0.001)
	assert_lt(FarLayout.veil(region, 200.0), FarLayout.veil(region, 600.0))


## Le repère est au même point de la région : vu de chaque lieu, sa direction suit la place du lieu.
func test_landmark_keeps_its_place_in_the_region() -> void:
	var centre := Vector2(float(region.repere.centre[0]), float(region.repere.centre[1]))
	for id in PLACES:
		var far := _far(id)
		var mark := FarLayout.landmark(far)
		assert_almost_eq(FarLayout.to_region(far, mark.local), centre, Vector2(0.01, 0.01), id)
		assert_gt(float(mark.distance), 400.0, "%s : le repère est au loin" % id)
		var angle := rad_to_deg(atan2(float(mark.sommet_y), float(mark.distance)))
		assert_between(angle, 3.0, 14.0, "%s : le repère se voit sans lever les yeux" % id)


## L'École se voit du Sentier et de la Forêt, pas depuis ses propres cours.
func test_school_is_seen_from_afar_only() -> void:
	var seen := {}
	for id in PLACES:
		seen[id] = FarLayout.distant_buildings(_far(id)).any(func(g: Dictionary) -> bool: return g.id == "ecole")
	assert_true(seen.sentier_brumes, "du Sentier, on voit l'École")
	assert_true(seen.foret_brumes, "de la Forêt aussi")
	assert_false(seen.ecole_monts, "pas dans l'École")
	assert_false(seen.cour_armes, "ni dans la cour d'armes")
	assert_false(seen.cercle_rois, "ni au Cercle des rois")


## La mer de nuages s'étend au-delà de tous les anneaux et passe sous leurs pieds : sous
## l'horizon, la vue ne tombe jamais dans le vide.
func test_cloud_sea_closes_every_view_below_the_horizon() -> void:
	for id in PLACES:
		var far := _far(id)
		var sea_y := FarLayout.cloud_sea_y(far)
		assert_lt(sea_y, -20.0, "%s : la mer est sous le lieu" % id)
		for ring: Dictionary in region.anneaux:
			assert_lt(FarLayout.ring_radius(far, ring), float(region.mer_nuages.rayon), "%s, %s" % [id, ring.id])
			assert_lt(FarLayout.ring_radius(far, ring), float(region.mer_nuages.rayon)
				* (1.0 - float(region.mer_nuages.get("fondu_bord", 0.0))),
				"les pieds du relief restent couverts par la partie opaque : " + id)


## Chapitre 2 : de la Passe basse, l'École petite dans la brume au nord ; à la Forge du sommet, on
## est sur le repère, qui ne se dessine pas de loin ; les Crêtes sont le plus haut des trois.
func test_chapter_two_places_sit_in_the_region() -> void:
	var passe := _far("passe_basse")
	var school := FarLayout.distant_buildings(passe).filter(func(g: Dictionary) -> bool: return g.id == "ecole")
	assert_eq(school.size(), 1, "de la Passe, on voit l'École")
	assert_lt((school[0].local as Vector2).y, 0.0, "au nord")
	assert_true(FarLayout.landmark(_far("forge_sommet")).is_empty(), "pas de pic lointain à la Forge")
	assert_false(FarLayout.landmark(_far("cretes")).is_empty())
	assert_gt(float(_far("cretes").altitude), float(_far("forge_sommet").altitude))
	assert_gt(float(_far("forge_sommet").altitude), float(passe.altitude))
	assert_gt(float(passe.altitude), FarLayout.cloud_sea_y({"region": region, "altitude": 0.0}) + 10.0,
		"la Passe reste au-dessus de la mer de nuages")


## Le panorama peint des Monts : trois morceaux qui existent, chacun dans le budget d'une image.
func test_painted_panorama_is_complete() -> void:
	var paths: Array = (region.panorama as Dictionary).get("textures", [])
	assert_eq(paths.size(), FarScenery.PANORAMA_PARTS.size())
	for path: String in paths:
		assert_true(ResourceLoader.exists(path), path)


func test_layered_pines_have_depth_without_exceeding_the_distant_forest_budget() -> void:
	var ring: Dictionary = region.anneaux[0]
	for id in PLACES:
		var far := _far(id)
		var scenery := FarScenery.new()
		scenery.far = far
		add_child_autofree(scenery)
		var mesh := scenery._ring_mesh(ring)
		var vertices: PackedVector3Array = mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		assert_eq(mesh.mesh.get_surface_count(), 1, "un dessin pour tout l'anneau : " + id)
		assert_lt(vertices.size() / 3, 35000, "budget de la forêt lointaine : " + id)
		var start := FarLayout.ring_profile(far, ring).size() * 12
		var normal := (vertices[start] - vertices[start + 1]).cross(vertices[start + 2] - vertices[start + 1])
		assert_gt(absf(normal.dot(vertices[start + 5] - vertices[start + 1])), 0.01,
			"les branches ne sont plus un panneau plat : " + id)
		var finite := true
		var outside := true
		for point in vertices:
			finite = finite and point.is_finite()
			outside = outside and Vector2(point.x, point.z).length() > float(far.rayon_lieu)
		assert_true(finite)
		assert_true(outside, "les couronnes ne recouvrent jamais le terrain jouable : " + id)


func test_the_forest_edge_is_irregular_repeatable_and_keeps_its_safety_margin() -> void:
	var far := _far("foret_brumes")
	var ring: Dictionary = region.anneaux[0]
	var profile := FarLayout.ring_profile(far, ring)
	assert_eq(profile, FarLayout.ring_profile(far, ring), "la lisière ne change pas à chaque chargement")
	var closest := INF
	var farthest := 0.0
	for point in profile:
		var radius := Vector2(point.x, point.z).length()
		closest = minf(closest, radius)
		farthest = maxf(farthest, radius)
	assert_gt(farthest - closest, 5.0, "la forêt ne forme plus un cercle parfait")
	assert_gt(closest, float(far.rayon_lieu) + 25.0, "marge conservée devant la lisière")
