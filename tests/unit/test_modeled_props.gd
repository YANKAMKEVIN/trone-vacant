extends GutTest
## Objets modelés dans le moteur ([ModeledProp]) : pins des Monts, mannequins, pierre sèche.

const PINE := "res://data/decor/pin_monts.json"
const DUMMY := "res://data/decor/mannequin_corde.json"
const OLD_PINE := "res://assets/decor/chapitre1/pin_tordu.glb"
## Seuls lieux qui demandent les nouveaux pins : chapitres 1 et 2.
const PINE_PLACES := ["cercle_rois", "cour_armes", "cretes", "ecole_monts", "foret_brumes", "forge_sommet",
	"passe_basse", "sentier_brumes"]


func test_new_pine_is_asked_for_by_chapters_1_and_2_only() -> void:
	var found := []
	for file in DirAccess.get_files_at("res://data/lieux"):
		if file.ends_with(".json"):
			var text := FileAccess.get_file_as_string("res://data/lieux/" + file)
			if text.contains(PINE):
				found.append(file.get_basename())
				assert_false(text.contains(OLD_PINE), "un seul pin par lieu : " + file)
	found.sort()
	assert_eq(found, PINE_PLACES)


func test_bark_is_never_stretched_along_or_around_the_trunk() -> void:
	# Bloquant 1 : écorce étirée. Une tuile garde autant de mètres en tour qu'en longueur, à tout rayon.
	var radii := PackedFloat32Array([0.2, 0.15, 0.1, 0.05])
	var buf := ShapeBuffer.new()
	buf.tube(PackedVector3Array([Vector3.ZERO, Vector3.UP, Vector3.UP * 2.0, Vector3.UP * 3.0]), radii, 8, 0.5, Color.WHITE)
	for i in 3:
		var around := (buf.uvs[i * 9 + 8].x - buf.uvs[i * 9].x) / (TAU * (radii[i] + radii[i + 1]) / 2.0)
		var along := absf(buf.uvs[(i + 1) * 9].y - buf.uvs[i * 9].y)
		assert_almost_eq(along / around, 1.0, 0.01, "tuile carrée au segment %d" % i)


func test_every_silhouette_stays_in_budget_and_differs() -> void:
	var spec := DataFile.load_dict(PINE)
	for form: String in spec.formes:
		var sizes := {}
		for variant in int(spec.variantes):
			var mesh := ModeledProp.mesh(PINE, spec, form, variant)
			assert_eq(mesh.get_surface_count(), 1, "un seul appel de dessin")
			assert_between(mesh.get_faces().size() / 3, 1000, 5500, "triangles %s %d" % [form, variant])
			assert_between(mesh.get_aabb().end.y, 5.0, 7.0, "hauteur annoncée")
			sizes[mesh.get_aabb().size] = true
			var light := ModeledProp.mesh(PINE, spec, form, variant, true)
			assert_lt(light.get_faces().size() * 2, mesh.get_faces().size(), "version légère")
		assert_eq(sizes.size(), int(spec.variantes), "silhouettes différentes")


func test_same_name_gives_the_same_tree_and_shares_its_mesh() -> void:
	var spec := DataFile.load_dict(PINE)
	assert_eq(ModeledProp.variant_of(spec, "pin_3"), ModeledProp.variant_of(spec, "pin_3"))
	assert_same(ModeledProp.mesh(PINE, spec, "tordu", 1), ModeledProp.mesh(PINE, spec, "tordu", 1))


func test_placed_pine_has_its_height_with_roots_in_the_ground() -> void:
	var node := PropPlacer.place({"id": "pin_1", "model": PINE, "position": [0, 0, 0], "yaw_deg": 0,
		"height": 7.0, "collider": "cylinder", "collider_scale": 0.2})
	autofree(node)
	var box := PropPlacer.bounds(node)
	assert_almost_eq(box.end.y, 7.0, 0.05)
	assert_lt(box.position.y, 0.0, "racines sous le sol")


func test_dummy_is_human_size() -> void:
	var node := PropPlacer.place({"id": "m", "model": DUMMY, "position": [0, 0, 0], "yaw_deg": 0, "height": 1.9})
	autofree(node)
	assert_almost_eq(PropPlacer.bounds(node).end.y, 1.9, 0.03)


func test_grove_stays_outside_the_place_and_follows_the_slope() -> void:
	var crown := {"ecart": [9, 24], "nombre": 40, "hauteur": [5, 9], "graine": 4, "pente": [[0, 0], [10, -2], [30, -20]],
		"vides": [[90, 20]]}
	var spots := PineGrove.spots({"couronne": crown}, Vector2(10, 10))
	assert_between(spots.size(), 30, 39, "la percée enlève des arbres")
	for spot in spots:
		assert_gt(maxf(absf(spot.x), absf(spot.z)), 10.0, "hors du lieu")
		assert_lt(spot.y, 0.0)
		assert_gt(absf(wrapf(rad_to_deg(atan2(spot.x, -spot.z)) - 90.0, -180.0, 180.0)), 19.9, "percée ouverte")
	assert_eq(spots, PineGrove.spots({"couronne": crown}, Vector2(10, 10)), "les mêmes à chaque visite")


func test_dry_wall_fills_its_length_with_uneven_stones() -> void:
	var wall := DryStone.wall(Vector3(6, 1.15, 0.55), 3, ["b8b0a4", "958d84"])
	var box := wall.get_aabb()
	assert_almost_eq(box.size.x, 6.0, 0.25)
	assert_between(box.end.y, 1.0, 1.4)
	assert_gt(wall.get_faces().size() / 3, 500)


func test_far_tuning_touches_one_place_only() -> void:
	var region := FarLayout.region_data("monts_voiles")
	var before := region.duplicate(true)
	var own := FarLayout.tuned(region, {"voile": {"max": 0.2}, "anneaux": {"cretes": {"fondu": 0.8}}})
	assert_eq(float(own.voile.max), 0.2)
	assert_eq(own.voile.min, region.voile.min)
	assert_eq(own.anneaux.filter(func(r: Dictionary) -> bool: return r.has("fondu")).size(), 1)
	assert_eq(region, before, "la région partagée ne change pas")
	assert_same(FarLayout.tuned(region, {}), region)


func test_wooded_slope_goes_down_from_the_ridge() -> void:
	var ranks := PackedFloat32Array()
	var ridge := PackedVector3Array([Vector3(100, 20, 0), Vector3(0, 20, 100), Vector3(-100, 20, 0), Vector3(0, 20, -100)])
	var trees := FarWoods.trees(ridge, -20.0, {"rangs": 3, "pas": 20.0, "hauteur": [5, 8], "descente": 1.0}, 5, ranks)
	assert_eq(trees.size(), ranks.size())
	assert_gt(trees.size(), 60)
	for i in trees.size():
		assert_between(trees[i].y, -20.0, 20.0)
		assert_between(ranks[i], 0.0, 1.0)
		assert_between(trees[i].w, 5.0, 8.0)
