class_name EkondoBackdrop
extends RefCounted
## Trois reliefs boisés en vrais volumes, teintés par la distance et la brume du lieu.
## Partagés en un lot opaque sans ombre ; aucun décor devant la caméra du duel.
const SECTIONS := 32


static func build(layers: Array, surface: Dictionary, root: Node3D) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for spec: Dictionary in layers:
		var color := Color(str(spec.couleur))
		for i in SECTIONS:
			for row in 2:
				var a := point(spec, i, row)
				var b := point(spec, i + 1, row)
				var c := point(spec, i + 1, row + 1)
				var d := point(spec, i, row + 1)
				for p: Vector3 in [a, c, b, a, d, c]:
					st.set_normal(Vector3.UP)
					st.set_color(color.lightened(0.06) if p.y > float(spec.base) else color.darkened(0.16))
					st.add_vertex(p)
	var material := SurfaceMaterial.build(surface, "ffffff")
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var node := MeshInstance3D.new()
	node.name = "ReliefsBoises"
	node.mesh = st.commit()
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
	return node


## Profil bosselé, bords refermés au sol : pas de rideau plat vu depuis l'exploration.
static func point(spec: Dictionary, index: int, row: int) -> Vector3:
	var t := float(index) / SECTIONS
	var x := (t - 0.5) * float(spec.largeur)
	var phase := float(spec.phase)
	var relief := sin(t * TAU * 2.0 + phase) * 0.65 + sin(t * TAU * 5.0 + phase * 1.7) * 0.35
	var height := float(spec.hauteur) + relief * float(spec.amplitude)
	var edge := smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.88, 1.0, t))
	var y := lerpf(float(spec.base), height, edge) if row == 1 else float(spec.base)
	return Vector3(x, y, -float(spec.distance) + (1 - row) * float(spec.profondeur) * 0.5)
