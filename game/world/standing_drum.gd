class_name StandingDrum
extends RefCounted
## Tambour en calice posé devant qui le frappe ([VillageLife], geste « tambouriner »), bâti dans le moteur : caisse,
## pied, peau tendue, cercle et cordes. Un seul maillage, partagé par tous les tambourinaires.

## Devant la personne (m) et hauteur de la peau, sous les mains du geste [D].
const AHEAD: float = 0.52
const SKIN_Y: float = 0.86
const SIDES: int = 14
const CORDS: int = 7
## Profil de la caisse, du sol à la peau : [hauteur, rayon, couleur].
const PROFILE: Array = [[0.0, 0.17, "5a3118"], [0.05, 0.165, "c08a3c"], [0.08, 0.15, "6b3c1e"], [0.34, 0.095, "7a4522"],
	[0.4, 0.1, "c08a3c"], [0.44, 0.115, "8a5028"], [0.64, 0.205, "9a5c30"], [0.78, 0.225, "c08a3c"], [SKIN_Y, 0.215, "e6d3b0"]]


static func build() -> MeshInstance3D:
	var drum := MeshInstance3D.new()
	drum.name = "Tambour"
	drum.position = Vector3(0, 0, -AHEAD)
	drum.mesh = _mesh()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.8
	drum.material_override = paint
	drum.set_layer_mask_value(CharacterModel.CHARACTER_LAYER, true)
	return drum


static func _mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in PROFILE.size() - 1:
		var low: Array = PROFILE[ring]
		var high: Array = PROFILE[ring + 1]
		for i in SIDES:
			var a := _around(i)
			var b := _around(i + 1)
			var slope := Vector3(0, (float(low[1]) - float(high[1])) / (float(high[0]) - float(low[0])), 0)
			var corners := [[a, low], [b, low], [b, high], [a, low], [b, high], [a, high]]
			for corner: Array in corners:
				tool.set_color(Color(str(low[2])))
				tool.set_normal((corner[0] + slope).normalized())
				tool.add_vertex(corner[0] * float(corner[1][1]) + Vector3(0, float(corner[1][0]), 0))
	var top: Array = PROFILE.back()
	for i in SIDES:
		for point: Vector3 in [Vector3.ZERO, _around(i) * float(top[1]), _around(i + 1) * float(top[1])]:
			tool.set_color(Color(str(top[2])))
			tool.set_normal(Vector3.UP)
			tool.add_vertex(point + Vector3(0, SKIN_Y, 0))
	# Cordes en zigzag entre le cercle et la ceinture.
	for i in CORDS * 2:
		var up := i % 2 == 0
		_cord(tool, _on_shell(i, 0.77 if up else 0.47), _on_shell(i + 1, 0.47 if up else 0.77))
	return tool.commit()


static func _around(i: float) -> Vector3:
	return Vector3(cos(i * TAU / SIDES), 0, -sin(i * TAU / SIDES))


static func _on_shell(i: int, y: float) -> Vector3:
	return _around(float(i) * SIDES / (CORDS * 2.0)) * lerpf(0.135, 0.236, inverse_lerp(0.47, 0.77, y)) + Vector3(0, y, 0)


static func _cord(tool: SurfaceTool, a: Vector3, b: Vector3) -> void:
	var out := Vector3(a.x + b.x, 0, a.z + b.z).normalized()
	var side := (b - a).normalized().cross(out) * 0.007
	for point: Vector3 in [a - side, b - side, b + side, a - side, b + side, a + side]:
		tool.set_color(Color("e2cfa6"))
		tool.set_normal(out)
		tool.add_vertex(point)
