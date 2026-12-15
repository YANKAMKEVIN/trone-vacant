extends GutTest
## Pièces modelées des Monts (tools/blender/montagne.py) : dimensions, coût et pose.

const DIR := "res://assets/decor/montagne/%s.glb"
## Pièce : [hauteur en mètres, triangles au plus].
const PIECES := {
	"palissade_pieux": [1.6, 600],
	"stele_runes": [2.27, 500], "cercle_entrainement": [0.1, 4200], "poteau_frappe": [1.8, 2100],
}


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


func test_the_weapons_yard_has_its_ring() -> void:
	var models: Array = RoomLayout.load_place("cour_armes").data.props.map(
		func(p: Dictionary) -> String: return str(p.model).get_file().get_basename())
	assert_has(models, "cercle_entrainement")
	assert_gt(models.count("poteau_frappe"), 4, "poteaux autour du cercle")
