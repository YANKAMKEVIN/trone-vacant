extends GutTest
## Pièces de l'École des Monts (tools/blender/ecole.py) : dimensions, coût et pose.

const DIR := "res://assets/decor/montagne/%s.glb"
## Pièce : [hauteur en mètres, triangles au plus].
const PIECES := {"grande_salle": [12.0, 9000], "rosace_cour": [0.06, 2700], "pics_rocheux": [24.0, 3800]}


func test_each_piece_keeps_its_size_and_stays_cheap() -> void:
	for id: String in PIECES:
		var model: Node3D = autofree((load(DIR % id) as PackedScene).instantiate())
		assert_almost_eq(PropPlacer.bounds(model).size.y, float(PIECES[id][0]), 0.05, id)
		var triangles := 0
		for instance: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			for surface in instance.mesh.get_surface_count():
				var arrays := instance.mesh.surface_get_arrays(surface)
				triangles += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		assert_between(triangles, 50, int(PIECES[id][1]), "triangles de " + id)


func test_the_school_has_its_high_hall_and_peaks() -> void:
	var models: Array = RoomLayout.load_place("ecole_monts").data.props.map(
		func(p: Dictionary) -> String: return str(p.model).get_file().get_basename())
	assert_has(models, "grande_salle")
	assert_has(models, "rosace_cour")
	assert_gt(models.count("pics_rocheux"), 3, "pics au loin")
