extends GutTest
## Nuées en combat (lot A12) : un essaim animé par le shader, en une passe de rendu, à la place
## de la capsule ; réglages dans `data/battle/nuees.json`.


func test_unknown_swarm_has_no_body() -> void:
	assert_null(SwarmBody.create("personne"))
	assert_false(SwarmBody.has("_doc"), "la note n'est pas une nuée")


func test_every_swarm_builds_with_its_count() -> void:
	for id: String in DataFile.load_dict(SwarmBody.PATH):
		if id.begins_with("_"):
			continue
		var body := SwarmBody.create(id)
		add_child_autofree(body)
		assert_eq(body.count(), int(body.entry.nombre), id + " : nombre d'insectes")
		assert_eq(body.find_children("*", "MultiMeshInstance3D", true, false).size(), 1,
				id + " : une seule passe de rendu")
		var box := body.cloud.custom_aabb
		assert_gt(box.size.x, float(body.entry.rayon) * 2.0, id + " : boîte de rendu à la mesure du vol")
		assert_gt(box.end.y, float(body.entry.hauteur[1]), id + " : jusqu'au haut de la nuée")


func test_swarm_fighters_get_a_swarm_not_a_capsule() -> void:
	var fighters := DataFile.load_dict("res://data/battle/combattants.json")
	for key in ["nuee_moustiques", "fourmis_rouges"]:
		var profile: Dictionary = fighters[key]
		var fig := BattleStage.make_figure(Combatant.from_profile(key, profile, Combatant.ENEMY, 0), profile)
		add_child_autofree(fig)
		assert_eq(fig.find_children("*", "SwarmBody", true, false).size(), 1, key + " : nuée")
		assert_eq(fig.find_children("*", "MeshInstance3D", true, false).size(), 0, key + " : sans capsule")


func test_insects_are_light_and_wings_are_marked() -> void:
	for kind in ["moustique", "fourmi"]:
		var mesh := SwarmMeshes.insect(kind)
		var arrays := mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		assert_lt(verts.size() / 3, 120, kind + " : moins de 120 triangles par insecte")
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var legs := 0
		var wings := 0
		for c in colors:
			legs += 1 if c.g > 0.5 else 0
			wings += 1 if c.r > 0.5 else 0
		assert_gt(legs, 0, kind + " : pattes marquées")
		if kind == "moustique":
			assert_gt(wings, 0, "moustique : ailes marquées")


func test_hit_lights_the_swarm_then_it_fades() -> void:
	var body := SwarmBody.create("nuee_moustiques")
	add_child_autofree(body)
	body.flash(0.05)
	assert_eq(float(body.material.get_shader_parameter("flash")), 1.0, "allumée")
	await wait_seconds(0.15)
	assert_eq(float(body.material.get_shader_parameter("flash")), 0.0, "éteinte")
