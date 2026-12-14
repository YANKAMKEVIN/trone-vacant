extends GutTest
## Pièces modelées de Kossa et de la digue (tools/blender/pilotis.py) : dimensions, coût, et les
## lieux qui les posent (cases sur l'eau, roseaux semés, clayonnage).

const DIR := "res://assets/decor/marais/%s.glb"
## Pièce : [hauteur en mètres, triangles au plus].
const PIECES := {
	"case_ronde_pilotis": [4.85, 2600], "ponton_planches": [1.05, 1200],
	"sechoir_filets": [1.76, 1000], "banc_bois": [0.93, 400], "clayonnage_digue": [1.15, 1000],
	"arbre_mousse": [5.36, 5500], "roseaux_dores": [1.59, 1100],
}


func test_each_piece_keeps_its_size_and_stays_cheap() -> void:
	for id: String in PIECES:
		var model: Node3D = autofree((load(DIR % id) as PackedScene).instantiate())
		assert_almost_eq(PropPlacer.bounds(model).size.y, float(PIECES[id][0]), 0.05, id)
		var triangles := 0
		var surfaces := 0
		for instance: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			for surface in instance.mesh.get_surface_count():
				surfaces += 1
				var arrays := instance.mesh.surface_get_arrays(surface)
				triangles += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		assert_between(triangles, 100, int(PIECES[id][1]), "triangles de " + id)
		assert_eq(surfaces, 1, "appels de dessin de " + id)


func test_kossa_houses_stand_in_water() -> void:
	var data: Dictionary = RoomLayout.load_place("kossa").data
	var pools: Array = data.nappes.filter(func(n: Dictionary) -> bool:
		return str(n.id).begins_with("mare_"))
	for prop: Dictionary in data.props:
		if not str(prop.id).begins_with("pilotis_"):
			continue
		var wet := pools.any(func(n: Dictionary) -> bool:
			return absf(float(prop.position[0]) - float(n.centre[0])) < float(n.taille[0]) / 2.0 \
				and absf(float(prop.position[2]) - float(n.centre[1])) < float(n.taille[1]) / 2.0)
		assert_true(wet, "%s les pieds dans l'eau" % prop.id)


func test_the_dike_has_golden_reeds_and_wattle() -> void:
	var data: Dictionary = RoomLayout.load_place("digue_kossa").data
	var reeds: Array = data.semis.filter(func(s: Dictionary) -> bool:
		return str(s.modele) == DIR % "roseaux_dores")
	assert_gt(reeds.size(), 0, "roseaux dorés")
	var wattles: Array = data.props.filter(func(p: Dictionary) -> bool:
		return str(p.model) == DIR % "clayonnage_digue")
	assert_gt(wattles.size(), 6, "clayonnage le long de la piste")
