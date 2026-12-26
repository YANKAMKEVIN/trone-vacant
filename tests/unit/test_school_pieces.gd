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


## Les piliers gris à chapeaux verts (`pics_rocheux`) ont quitté le champ : la peinture entière du lointain et la
## mer de nuages les remplacent (lot 3 des décors).
func test_the_school_has_its_high_hall_above_the_painted_range() -> void:
	var data := RoomLayout.load_place("ecole_monts").data
	var models: Array = data.props.map(
		func(p: Dictionary) -> String: return str(p.model).get_file().get_basename())
	assert_does_not_have(models, "grande_salle", "la salle haute est bâtie dans le moteur ([GreatHall])")
	assert_eq(str(DataFile.load_dict(str(data.architecture)).genre), "salle_monts")
	assert_has(models, "rosace_cour")
	assert_does_not_have(models, "pics_rocheux")
	assert_true(bool(data.lointain.reglages.panorama.entier), "lointain peint entier")
	assert_true((data.lointain.reglages.mer_nuages as Dictionary).has("bancs"), "mer de nuages en relief")
