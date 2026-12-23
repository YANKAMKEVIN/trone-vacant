extends GutTest
## Vu par Kevin sur S24 (22 décembre) : les compagnons étaient noirs de dos. Leur texture n'avait été
## peinte que de face ; `tools/assets/dos_peint.py` reporte les couleurs du devant.

const REPAINTED: Array[String] = ["tidiane_adulte", "ela", "boue", "nafi", "kalla", "nanga", "tchami", "ndeye",
	"abena", "chasseur_bouclier", "tchakounte", "ramata", "tano", "eleve_ecole", "coumba", "chasseur_pieges",
	"ahou", "collecteur_clan"]
## Clarté du dos rapportée à celle du devant (médianes) : 0,05 à 0,38 avant réparation.
const LEAST: float = 0.45


func test_backs_are_painted() -> void:
	for id in REPAINTED:
		var scene := load("res://assets/personnages/%s/%s.glb" % [id, id]) as PackedScene
		var model := scene.instantiate()
		var front := PackedFloat32Array()
		var back := PackedFloat32Array()
		for node in model.find_children("*", "MeshInstance3D", true, false):
			_collect((node as MeshInstance3D).mesh, front, back)
		model.free()
		front.sort()
		back.sort()
		if front.is_empty() or back.is_empty():
			fail_test("%s : rien à mesurer" % id)
			continue
		var ratio := back[back.size() / 2] / maxf(front[front.size() / 2], 0.001)
		assert_gt(ratio, LEAST, "%s : dos ÷ devant = %.2f" % [id, ratio])


func _collect(mesh: Mesh, front: PackedFloat32Array, back: PackedFloat32Array) -> void:
	for surface in mesh.get_surface_count():
		var material := mesh.surface_get_material(surface) as BaseMaterial3D
		if material == null or material.albedo_texture == null:
			continue
		var image := material.albedo_texture.get_image()
		if image.is_compressed():
			image.decompress()
		var arrays := mesh.surface_get_arrays(surface)
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		for i in range(0, normals.size(), 5):
			if absf(normals[i].z) < 0.5:
				continue
			var at := Vector2i(int(uvs[i].x * image.get_width()), int(uvs[i].y * image.get_height()))
			var light := image.get_pixelv(at.clamp(Vector2i.ZERO, image.get_size() - Vector2i.ONE)).get_luminance()
			if normals[i].z > 0.0:
				front.append(light)
			else:
				back.append(light)
