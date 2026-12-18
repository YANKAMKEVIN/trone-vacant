class_name FxSpearFront
extends Node3D
## Un front commun, construit sur les destinations réelles : aucun mur opaque ni quatre copies.
var source: Vector3
var targets: Array[Vector3] = []
var progress := 0.0
var spec: Dictionary
var reduced := false
var motion: Tween
var shapes: Array[MeshInstance3D] = []

static func emit(fx: BattleFx, from: Vector3, to: Vector3, seconds: float) -> void:
	var shared := fx.get_node_or_null("FrontRoyal") as FxSpearFront
	if shared != null:
		shared.targets.append(to)
		await shared.motion.finished
		return
	var node := FxSpearFront.new()
	node.name = "FrontRoyal"
	node.source = from
	node.targets.append(to)
	node.spec = SpearProjection3D.data("garde_lointaine").front
	node.reduced = fx.reduced_motion
	fx.add_child(node)
	for i in 2 if fx.load.get("detail", false) else 1:
		var shape := MeshInstance3D.new()
		shape.mesh = ArrayMesh.new()
		var mat := FxParticles.additive(false).duplicate() as StandardMaterial3D
		mat.vertex_color_use_as_albedo = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_color = Color(str(node.spec.couleur if i == 0 else node.spec.secondaire))
		shape.material_override = mat
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(shape)
		node.shapes.append(shape)
	node.motion = node.create_tween()
	node.motion.tween_method(node.advance, 0.0, 1.0, seconds / fx.speed)
	await node.motion.finished
	node.queue_free()

## Les extrémités de chaque destination restent mesurables pendant la propagation.
func endpoints(k: float) -> Array[Vector3]:
	var points: Array[Vector3] = []
	for target in targets: points.append(source.lerp(target, k))
	return points

func advance(k: float) -> void:
	progress = k
	var center := Vector3.ZERO
	for target in targets: center += target
	center /= targets.size()
	var side := Vector3.UP.cross(center - source).normalized()
	if side.length_squared() < .01: side = Vector3.RIGHT
	var points := endpoints(k)
	points.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.dot(side) < b.dot(side))
	var border := side * float(spec.bord_m) * smoothstep(0, .35, k)
	points.push_front(points[0] - border)
	points.append(points[-1] + border)
	for i in shapes.size():
		var mesh := shapes[i].mesh as ArrayMesh
		mesh.clear_surfaces()
		var vertices := PackedVector3Array()
		var colors := PackedColorArray()
		var half := Vector3.UP * float(spec.largeur_m) * .5
		var offset := Vector3.UP * float(spec.ecart_vertical_m) * (-1 if i else 1)
		for j in points.size():
			var alpha := 0.0 if j == 0 or j == points.size() - 1 else 1.0
			for edge in [-half, half]:
				vertices.append(points[j] + offset + edge)
				colors.append(Color(1, 1, 1, alpha))
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_COLOR] = colors
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, arrays)
		(shapes[i].material_override as StandardMaterial3D).albedo_color.a = sin(PI * k) \
			* float(spec.alpha_reduit if reduced else spec.alpha) \
			* (1.0 if i == 0 else float(spec.alpha_secondaire))
