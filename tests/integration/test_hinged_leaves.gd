extends GutTest
## Battants d'une porte peinte d'un seul bloc ([HingedLeaves]) : la porte de l'École s'ouvre quand
## le récit le demande, et reste l'objet d'origine partout ailleurs.

const DOOR := "res://assets/decor/chapitre1/porte_monastere.glb"


func _place(flags: Dictionary) -> Place:
	var state := GameState.new()
	state.place = "sentier_brumes"
	state.flags = flags
	var place := Place.create(state)
	add_child_autofree(place)
	return place


func _triangles(root: Node) -> int:
	var total := 0
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for surface in mesh.mesh.get_surface_count():
			total += (mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return total


func test_the_school_door_opens_when_the_story_asks() -> void:
	var place := _place({"ch1.etape": "montee"})
	var door := place.get_node("Salle/Objets/porte_ecole/Battants") as HingedLeaves
	assert_eq(door.opening, 0.0, "fermée tant que le récit n'a rien posé")
	assert_false((door.get_node("Lueur") as Light3D).visible, "aucune lueur porte fermée")
	place.state.flags["porte_ecole.ouverte"] = true
	await wait_seconds(HingedLeaves.DURATION + 0.6)
	assert_almost_eq(door.opening, 1.0, 0.01, "grande ouverte")
	for side: String in ["GondGauche", "GondDroit"]:
		var leaf := door.get_node(side + "/Battant") as MeshInstance3D
		var box := door.global_transform.affine_inverse() * leaf.global_transform * leaf.get_aabb()
		assert_lt(box.position.z, 0.9, "%s s'ouvre vers l'intérieur" % side)
	assert_true((door.get_node("Lueur") as Light3D).visible, "la lueur de la pièce")
	place.state.flags["ch1.etape"] = "entrainement"
	await wait_seconds(HingedLeaves.DURATION + 0.6)
	assert_almost_eq(door.opening, 0.0, 0.01, "refermée quand l'étape est passée")


func test_the_closed_door_is_the_same_door() -> void:
	var prop := {"id": "porte", "model": DOOR, "height": 3.8, "collider": "none"}
	var whole := PropPlacer.place(prop)
	var cut := PropPlacer.place(prop.merged({"battants": {"si": "porte.ouverte"}}))
	add_child_autofree(whole)
	add_child_autofree(cut)
	var door := HingedLeaves.mount(cut, prop.merged({"battants": {"si": "porte.ouverte"}}), GameState.new())
	assert_eq(_triangles(cut), _triangles(whole), "aucun triangle perdu ni doublé")
	assert_true(PropPlacer.bounds(cut).is_equal_approx(PropPlacer.bounds(whole)), "même encombrement")
	for side: String in ["GondGauche", "GondDroit"]:
		var leaf := door.get_node(side + "/Battant") as MeshInstance3D
		var box := cut.global_transform.affine_inverse() * leaf.global_transform * leaf.get_aabb()
		assert_between(box.size.x, 0.6, 0.85, "un battant entier : %s" % side)
		assert_between(box.size.y, 2.0, 2.3, "un battant entier : %s" % side)


func test_without_the_key_the_model_is_left_alone() -> void:
	var state := GameState.new()
	state.place = "ecole_monts"
	var place := Place.create(state)
	add_child_autofree(place)
	var body := place.get_node("Salle/Objets/porte_refuge")
	assert_null(body.get_node_or_null("Battants"))
