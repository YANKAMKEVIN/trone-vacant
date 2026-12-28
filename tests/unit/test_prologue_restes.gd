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


func test_bedroom_lamps_stand_on_their_tables() -> void:
	var lamps: Array = DataFile.load_dict("res://data/decor/chambre_aube.json").lampes
	var tables: Array = RoomLayout.load_place("appartements_aube").data.props.filter(
		func(p: Dictionary) -> bool: return str(p.id).begins_with("chevet"))
	assert_eq(lamps.size(), tables.size())
	for i in lamps.size():
		assert_almost_eq(float(lamps[i][1]), float(tables[i].height), 0.01)
		assert_lt(Vector2(lamps[i][0], lamps[i][2]).distance_to(
			Vector2(tables[i].position[0], tables[i].position[2])), 0.25)
	assert_not_null(_place("appartements_aube").get_node_or_null("Salle/Palais/Poutres"))
