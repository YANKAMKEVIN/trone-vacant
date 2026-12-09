class_name ZonePatches
extends RefCounted
## Zones de déplacement visibles au sol, en aplats neutres (banc d'essai, lieux en volumes) :
## une plaque sans collision par zone, de la couleur `couleur` de l'entrée. Les lieux peints
## montreront le vrai sol (herbes, boue, eau) ; la logique ne dépend pas de ces plaques.

const DEFAULT_COLOR: String = "6b6b60"


static func build(entries: Array, parent: Node3D) -> void:
	if entries.is_empty():
		return
	var root := Node3D.new()
	root.name = "Zones"
	parent.add_child(root)
	for i in entries.size():
		var entry: Dictionary = entries[i]
		var centre: Array = entry.get("centre", [0.0, 0.0])
		var mesh: Mesh
		if entry.has("rayon"):
			var disc := CylinderMesh.new()
			disc.top_radius = float(entry.rayon)
			disc.bottom_radius = float(entry.rayon)
			disc.height = 0.02
			disc.radial_segments = 24
			disc.rings = 1
			mesh = disc
		else:
			var size: Array = entry.get("taille", [1.0, 1.0])
			var plate := BoxMesh.new()
			plate.size = Vector3(float(size[0]), 0.02, float(size[1]))
			mesh = plate
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(String(entry.get("couleur", DEFAULT_COLOR)))
		material.roughness = 0.95
		var patch := MeshInstance3D.new()
		patch.name = "Zone%d_%s" % [i, String(entry.get("zone", ""))]
		patch.mesh = mesh
		patch.material_override = material
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		patch.position = Vector3(float(centre[0]), 0.011, float(centre[1]))
		root.add_child(patch)
