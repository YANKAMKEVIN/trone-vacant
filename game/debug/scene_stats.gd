class_name SceneStats
extends RefCounted
## Estimation statique du coût d'une scène, comparée au budget ([PerfBudget]) dans les tests :
## appels de dessin (une surface visible = un appel, plus une passe par lumière qui projette
## une ombre sur les objets qui en projettent), triangles, lumières à ombre.
## La mesure réelle se fait sur téléphone ([PerfProbe]).


static func collect(root: Node) -> Dictionary:
	var surfaces := 0
	var casters := 0
	var triangles := 0
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var instance := node as MeshInstance3D
		if instance.mesh == null or not instance.visible:
			continue
		var count := instance.mesh.get_surface_count()
		surfaces += count
		if instance.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			casters += count
		for surface in count:
			triangles += _surface_triangles(instance.mesh, surface)
	var shadow_lights := 0
	for node in root.find_children("*", "Light3D", true, false):
		if (node as Light3D).shadow_enabled and (node as Light3D).visible:
			shadow_lights += 1
	return {
		"draw_calls": surfaces + casters * shadow_lights,
		"triangles": triangles,
		"shadow_lights": shadow_lights,
	}


static func _surface_triangles(mesh: Mesh, surface: int) -> int:
	var arrays := mesh.surface_get_arrays(surface)
	var indices: Variant = arrays[Mesh.ARRAY_INDEX]
	if indices is PackedInt32Array and not (indices as PackedInt32Array).is_empty():
		return (indices as PackedInt32Array).size() / 3
	var vertices: Variant = arrays[Mesh.ARRAY_VERTEX]
	return (vertices as PackedVector3Array).size() / 3 if vertices is PackedVector3Array else 0
