extends GutTest
## Mise en scène de l'écran titre : blason au-dessus du titre, jumeaux de dos devant le trône,
## rayon de lune sur le trône (masqué avec les autres rayons) et braises ; données dans
## `data/ui/titre.json`.


func _scene_spec() -> Dictionary:
	return TitleModel.data().get("scene", {})


func test_title_data_describes_the_emblem_and_the_scene() -> void:
	var emblem: Dictionary = TitleModel.data().get("embleme", {})
	assert_true(ResourceLoader.exists(str(emblem.get("texture", ""))), "blason présent")
	var spec := _scene_spec()
	assert_eq((spec.get("jumeaux", []) as Array).size(), 2, "les deux jumeaux")
	assert_false((spec.get("rayon", {}) as Dictionary).is_empty(), "rayon sur le trône")
	assert_gt(int((spec.get("braises", {}) as Dictionary).get("nombre", 0)), 0, "braises")


func test_set_places_the_twins_facing_the_throne() -> void:
	var parent := Node3D.new()
	add_child_autofree(parent)
	var root := TitleSet.build(_scene_spec(), parent)
	for id: String in ["kame", "alma"]:
		var twin := root.get_node_or_null(id) as CharacterModel
		assert_not_null(twin, "%s posé" % id)
		if twin != null:
			assert_lt(twin.position.z, 4.5, "%s devant la caméra d'arrivée" % id)
			assert_gt(twin.position.z, -8.0, "%s avant l'estrade" % id)
			assert_eq(twin.rotation.y, 0.0, "%s de dos, tourné vers le trône" % id)


func test_moon_beam_joins_the_light_shaft_group() -> void:
	var parent := Node3D.new()
	add_child_autofree(parent)
	var root := TitleSet.build(_scene_spec(), parent)
	var beam := root.get_node_or_null("RayonTrone")
	assert_not_null(beam)
	var volume := beam.get_node_or_null("Volume") if beam != null else null
	assert_not_null(volume)
	if volume != null:
		assert_true(volume.is_in_group(LightShafts.VOLUME_GROUP), "masqué aux niveaux sans rayons")
	var embers := root.get_node_or_null("Braises") as CPUParticles3D
	assert_not_null(embers)
	if embers != null:
		assert_eq(embers.amount, int(_scene_spec().braises.nombre))


func test_unknown_character_is_not_faked() -> void:
	assert_null(TitleSet.place_character({"id": "inconnu"}))


func test_empty_scene_adds_nothing() -> void:
	var parent := Node3D.new()
	add_child_autofree(parent)
	var root := TitleSet.build({}, parent)
	assert_eq(root.get_child_count(), 0)


func test_emblem_sits_above_the_title() -> void:
	Settings.open("user://reglages_test_titre.json", preload("res://tests/helpers/memory_file_system.gd").new())
	var title := TitleScreen.create(TitleModel.build(OK, GameState.new(), "Palais d'Ekondo"))
	add_child_autofree(title)
	assert_not_null(title.emblem, "blason affiché")
	if title.emblem != null:
		var block := title.emblem.get_parent()
		assert_eq(title.emblem.get_index(), 0, "le blason ouvre le bloc du titre")
		assert_eq(block.get_child(1).name, "Titre")
	Settings.open(Settings.PATH)
