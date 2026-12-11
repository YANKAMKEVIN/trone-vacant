extends GutTest
## Semis de décor (section `semis`) et cascades (section `cascades`) : le même semis à chaque
## chargement, rien dans les cercles interdits, un seul appel de dessin par modèle.

const SPEC := {"id": "essai", "modele": "res://assets/decor/chapitre3/fougere_semis.glb",
	"centre": [0.0, 0.0], "taille": [10.0, 10.0], "nombre": 30, "hauteur": [0.8, 1.2],
	"graine": 7, "eviter": [[0.0, 0.0, 3.0]]}


func test_scatter_is_the_same_every_time() -> void:
	assert_eq(SceneryScatter.points(SPEC), SceneryScatter.points(SPEC))


func test_scatter_keeps_out_of_forbidden_circles_and_inside_its_area() -> void:
	var points := SceneryScatter.points(SPEC)
	assert_eq(points.size(), 30)
	for p in points:
		assert_true(Vector2(p.x, p.y).length() >= 3.0, "hors du cercle : %s" % p)
		assert_true(absf(p.x) <= 5.0 and absf(p.y) <= 5.0, "dans le rectangle : %s" % p)
		assert_between(p.w, 0.8, 1.2)


func test_scatter_is_one_multimesh_per_model_hidden_at_low_tier() -> void:
	var layout := RoomLayout.load_place("bassin_source")
	var root := Node3D.new()
	add_child_autofree(root)
	var node := SceneryScatter.build(layout, root)
	assert_eq(node.get_child_count(), layout.data.get("semis", []).size())
	for child in node.get_children():
		assert_true(child is MultiMeshInstance3D, child.name)
		assert_gt((child as MultiMeshInstance3D).multimesh.instance_count, 0, child.name)
		assert_true(child.is_in_group(TrailDressing.DENSE_GROUP), child.name)


func test_waterfall_has_a_sheet_and_mist() -> void:
	var fall := Waterfalls.place({"id": "c", "haut": [0.0, 6.0, 0.0], "largeur": 2.0,
		"hauteur": 6.0, "bruine": 10})
	add_child_autofree(fall)
	assert_not_null(fall.get_node("Eau"))
	assert_eq((fall.get_node("Bruine") as CPUParticles3D).amount, 10)
	assert_almost_eq((fall.get_node("Eau") as MeshInstance3D).position.y, -3.0, 0.001)
