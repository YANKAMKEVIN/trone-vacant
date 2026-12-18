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
var subdivisions := 12
var geometry_targets := 0
var zone: Dictionary = {}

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
	node.subdivisions = int(node.spec.segments if fx.load.get("detail", false) else node.spec.segments_bas)
	fx.add_child(node)
	for i in 2 if fx.load.get("detail", false) else 1:
		var shape := MeshInstance3D.new()
		shape.mesh = ArrayMesh.new()
		var mat := FxParticles.additive(false).duplicate() as StandardMaterial3D
		mat.vertex_color_use_as_albedo = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_texture = FxPainted.texture("formes", "arc")
		mat.albedo_color = Color(str(node.spec.couleur if i == 0 else node.spec.secondaire))
		shape.material_override = mat
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(shape)
		node.shapes.append(shape)
	node.motion = node.create_tween()
	node.motion.tween_method(node.advance, 0.0, 1.0, seconds / fx.speed)
	await node.motion.finished
	node.extinguish(fx.speed)

## Les extrémités de chaque destination restent mesurables pendant la propagation.
func endpoints(k: float) -> Array[Vector3]:
	var points: Array[Vector3] = []
	for target in targets: points.append(source.lerp(target, k))
	return points

func advance(k: float) -> void:
	progress = k
	if geometry_targets != targets.size(): _build()
	position = source
	scale = Vector3.ONE * maxf(k, .0001)
	for i in shapes.size():
		(shapes[i].material_override as StandardMaterial3D).albedo_color.a = sin(PI * k * float(spec.arrivee_part)) \
			* float(spec.alpha_reduit if reduced else spec.alpha) \
			* (1.0 if i == 0 else float(spec.alpha_secondaire))

## La propagation est affine : construire une fois, puis déplacer/agrandir, sans réallouer par image.
func _build() -> void:
	geometry_targets = targets.size()
	var center := Vector3.ZERO
	for target in targets: center += target
	center /= targets.size()
	var forward := center - source
	forward.y = 0
	forward = forward.normalized() if forward.length_squared() > .0001 else Vector3.FORWARD
	var side := Vector3.UP.cross(forward).normalized()
	var near := INF
	var far := 0.0
	var low := INF
	var high := -INF
	for target in targets:
		var delta := target - source
		var radius := Vector2(delta.x,delta.z).length()
		var angle := atan2(delta.dot(side),delta.dot(forward))
		near = minf(near,radius)
		far = maxf(far,radius)
		low = minf(low,angle)
		high = maxf(high,angle)
	zone = {"rayon_min_m":maxf(.01,near-float(spec.bord_m)), "rayon_max_m":far+float(spec.bord_m),
		"angle_min_rad":low-float(spec.marge_angle_rad), "angle_max_rad":high+float(spec.marge_angle_rad),
		"centre_y_m":center.y, "hauteur_m":float(spec.hauteur_m),
		"avant":[forward.x,forward.y,forward.z], "cote":[side.x,side.y,side.z]}
	for i in shapes.size():
		var mesh := shapes[i].mesh as ArrayMesh
		mesh.clear_surfaces()
		var vertices := PackedVector3Array()
		var colors := PackedColorArray()
		var uv := PackedVector2Array()
		var half := Vector3.UP * float(spec.largeur_m) * .5
		var offset := Vector3.UP * float(spec.ecart_vertical_m) * (-1 if i else 1)
		var radius := float(zone.rayon_max_m if i == 0 else zone.rayon_min_m)
		for j in subdivisions + 1:
			var along := float(j) / subdivisions
			var angle := lerpf(float(zone.angle_min_rad),float(zone.angle_max_rad),along)
			var point := (forward*cos(angle)+side*sin(angle))*radius
			point.y = center.y-source.y
			var fringe := float(spec.frange_part)
			var alpha := smoothstep(0, fringe, along) * (1.0 - smoothstep(1 - fringe, 1, along))
			for edge in [-half, half]:
				vertices.append(point + offset + edge)
				colors.append(Color(1, 1, 1, alpha))
				uv.append(Vector2(along, 0 if edge == -half else 1))
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_TEX_UV] = uv
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, arrays)

## Le front est une zone en arc, pas une ligne qui zigzague pour relier chaque poitrine.
## Ses bords intérieur/extérieur encadrent les vraies cibles à l’arrivée.
func contains(point: Vector3,k: float=1.0) -> bool:
	if zone.is_empty() or k<=0: return false
	var delta := point-source
	var forward := AdultSpearClips3D.vector(zone.avant)
	var side := AdultSpearClips3D.vector(zone.cote)
	var radius := Vector2(delta.x,delta.z).length()/k
	var angle := atan2(delta.dot(side),delta.dot(forward))
	return radius>=float(zone.rayon_min_m)-.0001 and radius<=float(zone.rayon_max_m)+.0001 \
		and angle>=float(zone.angle_min_rad)-.0001 and angle<=float(zone.angle_max_rad)+.0001 \
		and absf(point.y-lerpf(source.y,float(zone.centre_y_m),k))<=float(zone.hauteur_m)*k*.5+.0001


## Le contact logique arrive à la fin du trajet ; l’extinction visuelle continue sans le retarder.
func extinguish(rate: float) -> void:
	name = "FrontRoyalExtinction"
	var fade := create_tween().set_parallel(true)
	for shape in shapes:
		var material := shape.material_override as StandardMaterial3D
		fade.tween_property(material,"albedo_color:a",0.0,float(spec.extinction_s)/rate)
	await fade.finished
	queue_free()
