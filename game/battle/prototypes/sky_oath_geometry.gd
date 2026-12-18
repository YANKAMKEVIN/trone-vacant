class_name SkyOathGeometry
extends RefCounted
## Bronze sculpté et gravures géométriques propres au prototype, sans asset externe.

static func tooth(radius: float, arc: float, height: float, thickness: float, segments: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var bevel:=float(SkyOathMotion.spec().couronne.biseau_m)
	for i in segments:
		var a:=lerpf(-arc*.5,arc*.5,float(i)/segments)
		var b:=lerpf(-arc*.5,arc*.5,float(i+1)/segments)
		var pa:=section(radius,thickness,.28+height*pow(sin(PI*float(i)/segments),1.3),bevel)
		var pb:=section(radius,thickness,.28+height*pow(sin(PI*float(i+1)/segments),1.3),bevel)
		for k in pa.size():
			var n: int=(k+1)%pa.size()
			quad(st,polar(pa[k].x,a,pa[k].y),polar(pb[k].x,b,pb[k].y),
				polar(pb[n].x,b,pb[n].y),polar(pa[n].x,a,pa[n].y))
	for side in [-1.0,1.0]:
		var a: float=side*arc*.5
		var profile:=section(radius,thickness,.28,bevel)
		for i in range(1,profile.size()-1):
			var ids: Array=[0,i,i+1] if side>0 else [0,i+1,i]
			for k in ids: st.add_vertex(polar(profile[k].x,a,profile[k].y))
	st.generate_normals()
	return st.commit()

static func section(radius: float,thickness: float,height: float,bevel: float) -> Array[Vector2]:
	return [Vector2(radius,bevel),Vector2(radius,height-bevel),Vector2(radius-bevel,height),
		Vector2(radius-thickness+bevel,height),Vector2(radius-thickness,height-bevel),
		Vector2(radius-thickness,bevel),Vector2(radius-thickness+bevel,0),Vector2(radius-bevel,0)]

static func bolt_material(color: Color) -> ShaderMaterial:
	var mat:=ShaderMaterial.new()
	mat.shader=load("res://game/battle/prototypes/sky_oath_bolt.gdshader")
	mat.set_shader_parameter("tint",color)
	return mat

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
