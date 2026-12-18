class_name SkyOathGeometry
extends RefCounted
## Bronze sculpté et gravures géométriques propres au prototype, sans asset externe.

static func tooth(radius: float, arc: float, height: float, thickness: float, segments: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segments:
		var a := lerpf(-arc * 0.5, arc * 0.5, float(i) / segments)
		var b := lerpf(-arc * 0.5, arc * 0.5, float(i + 1) / segments)
		var h0 := 0.32 + height * minf(1.0, (1.0 - absf(float(i) / segments * 2.0 - 1.0)) * 1.8)
		var h1 := 0.32 + height * minf(1.0, (1.0 - absf(float(i + 1) / segments * 2.0 - 1.0)) * 1.8)
		for r in [radius - thickness, radius]:
			quad(st, polar(r,a,0), polar(r,b,0), polar(r,b,h1), polar(r,a,h0))
		quad(st, polar(radius-thickness,a,h0),polar(radius,a,h0),polar(radius,b,h1),polar(radius-thickness,b,h1))
		quad(st, polar(radius-thickness,a,0),polar(radius,a,0),polar(radius,b,0),polar(radius-thickness,b,0))
	for a in [-arc * 0.5,arc * 0.5]:
		quad(st,polar(radius-thickness,a,0),polar(radius,a,0),polar(radius,a,.32),polar(radius-thickness,a,.32))
	st.generate_normals()
	return st.commit()

static func polar(r: float, a: float, y: float) -> Vector3:
	return Vector3(sin(a)*r,y,cos(a)*r)

static func quad(st: SurfaceTool, a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	for p in [a,b,c,a,c,d]: st.add_vertex(p)

static func mesh(parent: Node3D, geometry: Mesh, color: Color, glow: bool = false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = geometry
	var mat := FxParticles.additive(false) if glow else StandardMaterial3D.new()
	mat.albedo_color = color
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if not glow:
		mat.metallic = 0.7
		mat.roughness = 0.3
		mat.emission_enabled = true
		mat.emission = color * 0.22
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node
