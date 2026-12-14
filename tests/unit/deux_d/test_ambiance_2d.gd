extends GutTest
## Vie des décors peints (retour de Kevin du 14/12 : « les décors peuvent sembler plus vivants,
## par exemple l'eau de la fontaine »). Données valides, eau et flammes construites, lueur toujours allumée.


func _ambiance_places() -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.open(AmbienceData2D.ROOT).get_files():
		if f.ends_with(".json"):
			out.append(f.get_basename())
	return out


func test_every_ambience_matches_its_painting() -> void:
	var places := _ambiance_places()
	assert_gt(places.size(), 1, "des ambiances")
	for id in places:
		var layout := MapLayout2D.load_place(id)
		assert_false(layout.id.is_empty(), "lieu 2D connu : %s" % id)
		var painting := load(str(layout.layers[0].image)) as Texture2D
		assert_eq(AmbienceData2D.problems(AmbienceData2D.load_place(id), painting.get_size()), [] as Array[String],
			"ambiance saine : %s" % id)


func test_water_and_flames_are_built() -> void:
	var layout := MapLayout2D.load_place("jardins_fleuve")
	var painting := load(str(layout.layers[0].image)) as Texture2D
	var node := Ambience2D.new()
	add_child_autofree(node)
	node.build(AmbienceData2D.load_place("jardins_fleuve"), painting, layout.size / painting.get_size())
	assert_not_null(node.get_node_or_null("Eau_bassin"), "le bassin ondule")
	assert_not_null(node.get_node_or_null("Eau_fleuve"), "le fleuve dans l'arche aussi")
	assert_eq(node.find_children("Lueur_*", "Sprite2D", true, false).size(), 2, "deux torches")
	var pool := node.get_node("Eau_bassin") as Polygon2D
	assert_true(pool.material is ShaderMaterial)
	assert_eq(pool.uv.size(), pool.polygon.size())


func test_flame_glow_breathes_but_never_goes_out() -> void:
	var low := 1.0
	var high := 0.0
	for i in range(400):
		var f := AmbienceData2D.flicker(i * 0.05, 1.3)
		low = minf(low, f)
		high = maxf(high, f)
	assert_gte(low, 0.7)
	assert_lte(high, 1.0)
	assert_gt(high - low, 0.1, "elle vacille vraiment")


func test_place_without_ambience_has_none() -> void:
	assert_true(AmbienceData2D.load_place("lieu_sans_ambiance").is_empty())


## Essai validé par Kevin le 14/12 (« c'est beaucoup mieux ») : la fontaine des portes coule.
func test_fountain_falls_fires_dance_and_mist_drifts() -> void:
	var layout := MapLayout2D.load_place("portes_veilleuses")
	var painting := load(str(layout.layers[0].image)) as Texture2D
	var node := Ambience2D.new()
	add_child_autofree(node)
	node.build(AmbienceData2D.load_place("portes_veilleuses"), painting, layout.size / painting.get_size())
	var fall := node.get_node_or_null("Cascade_chute") as Polygon2D
	assert_not_null(fall, "la cascade")
	assert_ne((fall.material as ShaderMaterial).get_shader_parameter("pool"), null, "son bassin est réglé")
	assert_eq(node.find_children("Feu_*", "Polygon2D", true, false).size(), 2, "deux vasques")
	assert_not_null(node.get_node_or_null("Brume_esplanade"), "la brume")


func test_fall_outside_the_painting_is_refused() -> void:
	var bad := {"cascades": [{"id": "x", "haut": [0, 1], "bas": [1, 2, 3], "bassin": [0, 0, 1, 1]}],
		"brumes": [{"id": "y", "zone": [0, 0, 9000, 10]}]}
	assert_eq(AmbienceData2D.problems(bad, Vector2(2048, 1529)).size(), 2)
