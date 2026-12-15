extends GutTest
## Pièces modelées du sanctuaire de la Source (tools/blender/source.py) : dimensions, coût, et
## les parois qui descendent sous le sol (les anciens rochers semblaient flotter).

const DIR := "res://assets/decor/source/%s.glb"
## Pièce : [hauteur en mètres, triangles au plus].
const PIECES := {
	"paroi_moussue": [16.77, 5800], "mur_terrasse": [0.95, 1900], "parterre_fleuri": [0.51, 1800],
	"pilier_glyphes_bleus": [5.05, 1300], "margelle_source": [0.74, 3300], "paroi_lointaine": [16.77, 2500],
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
		assert_between(triangles, 100, int(PIECES[id][1]), "triangles de " + id)


func test_cliffs_reach_below_the_ground() -> void:
	for place: String in ["bassin_source", "cour_novices", "passe_basse"]:
		var cliffs: Array = RoomLayout.load_place(place).data.props.filter(
			func(p: Dictionary) -> bool: return str(p.model).get_file().begins_with("paroi_"))
		assert_gt(cliffs.size(), 2, "parois de " + place)
		for cliff: Dictionary in cliffs:
			assert_lt(float(cliff.position[1]), -2.0, "%s descend sous le sol" % cliff.id)
