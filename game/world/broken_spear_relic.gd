extends Node3D
## Relique originale : fût rompu dressé et fer détaché, sur la même pierre.
## Construction immédiate : PropPlacer mesure les maillages avant l'entrée dans l'arbre.


func _init() -> void:
	var materials := {"bois": _material("583923", 0.0, 0.92),
		"acier": _material("707a70", 0.68, 0.52), "laiton": _material("a88744", 0.6, 0.62)}
	var shaft := ArmamentGeometry.new()
	shaft.tube([Vector3.ZERO, Vector3(0, 1.0, 0), Vector3(0.01, 1.1, 0)] as Array[Vector3],
		[0.035, 0.032, 0.004] as Array[float], "bois", 9)
	# Trois échardes dépassent à des hauteurs inégales, sans bouchon lisse de cylindre.
	for i in 3:
		var offset := Vector3(cos(i * TAU / 3) * 0.02, 0.98, sin(i * TAU / 3) * 0.02)
		shaft.tube([offset, offset + Vector3(0.01, 0.07 + i * 0.025, 0)] as Array[Vector3],
			[0.012, 0.001] as Array[float], "bois", 5)
	shaft.band(0.24, 0.038, 0.035)
	_add("Fut_rompu", shaft.finish(materials), Vector3(-0.15, 0.12, 0), -0.1)
	var head := ArmamentGeometry.new()
	head.tube([Vector3.ZERO, Vector3(0, 0.30, 0)] as Array[Vector3],
		[0.005, 0.032] as Array[float], "bois", 9)
	head.band(0.28, 0.038, 0.05)
	head.blade(0.34, 0.082, 0.0, 0.31)
	_add("Fer_detache", head.finish(materials), Vector3(0.13, 0.19, 0.12), -1.32)
	var stone := MeshInstance3D.new()
	stone.name = "Roche"
	stone.mesh = KitShapes.rock(Vector3.ONE, 512)
	stone.scale = Vector3(1.25, 0.27, 0.8)
	stone.position.y = 0.09
	stone.material_override = _material("736b54", 0.0, 0.96)
	add_child(stone)


func _add(label: String, mesh: Mesh, at: Vector3, tilt: float) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = at
	node.rotation.z = tilt
	add_child(node)


func _material(hex: String, metal: float, rough: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(hex)
	material.metallic = metal
	material.roughness = rough
	return material
