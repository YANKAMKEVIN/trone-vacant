extends GutTest
## Vie des décors peints (retour de Kevin du 14/12 : « les décors peuvent sembler plus vivants,
## par exemple l'eau de la fontaine »). Données valides, eau et flammes construites, lueur toujours allumée.


func _ambiance_places() -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.open(AmbienceData2D.ROOT).get_files():
		if f.ends_with(".json"):
			out.append(f.get_basename())
	return out


## Peinture d'une ambiance : celle du lieu, ou son fond de combat (« <lieu>_combat »).
func _painting(id: String) -> Texture2D:
	var layout := MapLayout2D.load_place(id.trim_suffix("_combat"))
	assert_false(layout.id.is_empty(), "lieu 2D connu : %s" % id)
	if id.ends_with("_combat"):
		return load(str(layout.data.fond_combat.image)) as Texture2D
	return load(str(layout.layers[0].image)) as Texture2D


func _build(id: String, data: Dictionary = {}, tier: String = "") -> Ambience2D:
	var before: String = Graphics.tier
	if tier != "":
		Graphics.tier = tier
	var node := Ambience2D.new()
	add_child_autofree(node)
	node.build(data if not data.is_empty() else AmbienceData2D.load_place(id), _painting(id), Vector2.ONE)
	Graphics.tier = before
	return node


func test_every_ambience_matches_its_painting() -> void:
	var places := _ambiance_places()
	assert_gt(places.size(), 1, "des ambiances")
	for id in places:
		assert_eq(AmbienceData2D.problems(AmbienceData2D.load_place(id), _painting(id).get_size()), [] as Array[String],
			"ambiance saine : %s" % id)


## Règle de Kevin du 14/12 : « rendre l'environnement vivant » partout ; un lieu neuf reçoit sa vie.
func test_every_painted_place_and_fight_is_alive() -> void:
	var alive := _ambiance_places()
	for id in DirAccess.get_directories_at("res://assets/deux_d/lieux"):
		assert_has(alive, id, "lieu vivant : %s" % id)
		if MapLayout2D.load_place(id).data.has("fond_combat"):
			assert_has(alive, id + "_combat", "fond de combat vivant : %s" % id)


## « les brumes aussi doivent être vivantes, la nuée » (Kevin, 14/12).
func test_clouds_mist_cloth_and_fireflies_are_built() -> void:
	var monts := _build("ecole_monts")
	var sea := monts.get_node("Nuee_mer") as Polygon2D
	assert_gt(float((sea.material as ShaderMaterial).get_shader_parameter("tolerance")), 0.0, "seule la nuée bouge")
	assert_not_null(monts.get_node_or_null("Brume_mer"))
	assert_eq(monts.find_children("Souffle*", "Polygon2D", true, false).size(), 3, "bannière et sapins")
	var swarm := _build("foret_fleuve").get_node("Lucioles_gauche") as CPUParticles2D
	assert_gt(swarm.amount, 0)


func test_low_tier_keeps_fires_and_drops_the_costly_air() -> void:
	var node := _build("sentier_brumes", {}, "bas")
	assert_null(node.get_node_or_null("Nuee_ravin_gauche"))
	assert_null(node.get_node_or_null("Brume_chemin"))
	assert_eq(node.find_children("Feu_*", "Polygon2D", true, false).size(), 2)


func test_fight_backdrop_carries_its_ambience_at_the_cover_scale() -> void:
	var rect := TextureRect.new()
	rect.texture = _painting("jardins_fleuve_combat")
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.size = Vector2(1000, 1000)
	add_child_autofree(rect)
	var node := Ambience2D.attach_backdrop(rect, "jardins_fleuve")
	assert_not_null(node.get_node_or_null("Eau_bassin"), "le bassin du combat ondule")
	var image := rect.texture.get_size()
	assert_almost_eq(node.position.x, (1000.0 - image.x * 1000.0 / image.y) * 0.5, 0.1, "calé comme l'image")
	assert_null(Ambience2D.attach_backdrop(rect, "lieu_sans_ambiance"))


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


func test_bad_clouds_and_cloth_are_refused() -> void:
	var bad := {"nuees": [{"id": "x", "polygone": [[0, 0], [10, 0]]}, {"id": "z", "couleur": "fff", "polygone": [[0, 0], [10, 0], [0, 9000]]}],
		"souffles": [{"zone": [0, 0, 10]}], "lucioles": [{"id": "l", "zone": [2000, 0, 100, 10]}]}
	assert_eq(AmbienceData2D.problems(bad, Vector2(2048, 1529)).size(), 4)


## QA du 16/12 : « plis » à 3 ou 7 (pris pour un nombre de plis) couvrait le camp de l'Aube et les
## teinturiers de grandes taches noires et blanches.
func test_a_cloth_fold_strong_enough_to_burn_the_painting_is_refused() -> void:
	var bad := {"souffles": [{"zone": [0, 0, 10, 10], "plis": 6}]}
	assert_eq(AmbienceData2D.problems(bad, Vector2(2048, 1529)).size(), 1)
