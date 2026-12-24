class_name FarPines
extends RefCounted
## Pins lointains : trois couronnes irrégulières en volume, réunies dans l'anneau existant.
## Dix-huit triangles par arbre, sans collision, animation, ombre ni dessin supplémentaire.


static func append(verts: PackedVector3Array, colors: PackedColorArray,
		at: Vector3, height: float, tone: Color, seed: int) -> void:
	var turn := FarLayout._hash(seed, 137) * TAU
	var lean := Vector3(cos(turn), 0, sin(turn)) * height * 0.035
	var crowns := [Vector3(0.08, 0.60, 0.22), Vector3(0.30, 0.83, 0.17), Vector3(0.56, 1.0, 0.105)]
	for layer in crowns.size():
		var crown: Vector3 = crowns[layer]
		var apex := at + Vector3.UP * height * crown.y + lean * crown.y
		for i in 6:
			var a := _branch(at, height, crown, lean, turn, i, seed + layer * 31)
			var b := _branch(at, height, crown, lean, turn, (i + 1) % 6, seed + layer * 31)
			var shade := tone.darkened(0.08 + 0.20 * (0.5 + 0.5 * cos(turn + (i + 0.5) * TAU / 6.0)))
			verts.append_array([a, apex, b])
			colors.append_array([shade.darkened(0.10), shade, shade.darkened(0.10)])


static func _branch(at: Vector3, height: float, crown: Vector3, lean: Vector3,
		turn: float, i: int, seed: int) -> Vector3:
	var angle := turn + float(i) * TAU / 6.0
	var radius := height * crown.z * (0.80 + 0.28 * FarLayout._hash(seed + i, 149))
	var y := height * (crown.x + FarLayout._hash(seed + i, 151) * 0.035)
	return at + Vector3(cos(angle) * radius, y, sin(angle) * radius) + lean * crown.x
