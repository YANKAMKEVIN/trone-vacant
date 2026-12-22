class_name SceneStats
extends RefCounted
## Estimation statique du coût d'une scène, comparée au budget ([PerfBudget]) dans les tests :
## appels de dessin (une surface visible = un appel, plus une passe par lumière qui projette
## une ombre sur les objets qui en projettent), triangles, lumières à ombre.
## La mesure réelle se fait sur téléphone ([PerfProbe]).


## [param eye] (Vector3) : ne compter que ce qui est à portée de vue depuis ce point (distances
## d'affichage des nœuds), comme le téléphone dans une région continue. Sans lui, tout compte.
static func collect(root: Node, eye: Variant = null) -> Dictionary:
	var surfaces := 0
	var casters := 0
	var triangles := 0
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var instance := node as MeshInstance3D
		if instance.mesh == null or not _shown(instance) or not in_reach(instance, eye):
			continue
		var count := instance.mesh.get_surface_count()
		surfaces += count
		if instance.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			casters += count
		for surface in count:
			triangles += _surface_triangles(instance.mesh, surface)
	# Semis (hautes herbes, touffes) : un appel par semis, les triangles de chaque exemplaire.
	for node in root.find_children("*", "MultiMeshInstance3D", true, false):
		var multi := (node as MultiMeshInstance3D).multimesh
		if multi == null or multi.mesh == null or not _shown(node as Node3D) \
				or not in_reach(node as GeometryInstance3D, eye):
			continue
		surfaces += multi.mesh.get_surface_count()
		for surface in multi.mesh.get_surface_count():
			triangles += multi.instance_count * _surface_triangles(multi.mesh, surface)
	# Particules (météo, feux) : un appel par passe, deux triangles par quad et par particule.
	for node in root.find_children("*", "GPUParticles3D", true, false):
		var particles := node as GPUParticles3D
		if not particles.visible or particles.draw_pass_1 == null:
			continue
		surfaces += 1
		triangles += particles.amount * _surface_triangles(particles.draw_pass_1, 0)
	for node in root.find_children("*", "CPUParticles3D", true, false):
		var cpu := node as CPUParticles3D
		if not _shown(cpu) or cpu.mesh == null:
			continue
		surfaces += 1
		triangles += cpu.amount * _surface_triangles(cpu.mesh, 0)
	var shadow_lights := 0
	for node in root.find_children("*", "Light3D", true, false):
		if (node as Light3D).shadow_enabled and (node as Light3D).visible:
			shadow_lights += 1
	return {
		"draw_calls": surfaces + casters * shadow_lights,
		"triangles": triangles,
		"shadow_lights": shadow_lights,
	}


## À portée d'affichage depuis [param eye] (null : toujours).
static func in_reach(node: GeometryInstance3D, eye: Variant) -> bool:
	if not eye is Vector3:
		return true
	var away := node.global_position.distance_to(eye)
	return away >= node.visibility_range_begin \
		and (node.visibility_range_end <= 0.0 or away <= node.visibility_range_end)


## Visible, parents compris (le décor dense masqué au niveau bas ne compte pas).
static func _shown(node: Node3D) -> bool:
	return node.is_visible_in_tree() if node.is_inside_tree() else node.visible


static func _surface_triangles(mesh: Mesh, surface: int) -> int:
	var arrays := mesh.surface_get_arrays(surface)
	var indices: Variant = arrays[Mesh.ARRAY_INDEX]
	if indices is PackedInt32Array and not (indices as PackedInt32Array).is_empty():
		return (indices as PackedInt32Array).size() / 3
	var vertices: Variant = arrays[Mesh.ARRAY_VERTEX]
	return (vertices as PackedVector3Array).size() / 3 if vertices is PackedVector3Array else 0
