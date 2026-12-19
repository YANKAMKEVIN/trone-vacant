class_name FxSpearArc
extends Node3D
## Croissant peint vers une vraie cible ; le directeur émet un trajet par cible résolue.
var source: Vector3
var target: Vector3
var progress := 0.0
var camera: Camera3D
var spec: Dictionary
var reduced := false
var shapes: Array[MeshInstance3D] = []

static func emit(fx: BattleFx, from: Vector3, to: Vector3, color: Color, seconds: float) -> void:
	var node := FxSpearArc.new()
	node.name = "CroissantAncestral"
	node.source = from
	node.target = to
	node.camera = fx.camera
	node.reduced = fx.reduced_motion
	node.spec = SpearProjection3D.data("cercle_de_lance").arc
	fx.add_child(node)
	for i in 2 if fx.load.get("detail", false) else 1:
		var shape := MeshInstance3D.new()
		shape.mesh = FxMeshes.arc(float(node.spec.rayon_m if i == 0 else node.spec.halo_rayon_m),
			float(node.spec.largeur_m if i == 0 else node.spec.halo_largeur_m),
			float(node.spec.angle_debut_deg), float(node.spec.angle_total_deg))
		var mat := FxParticles.additive(false).duplicate() as StandardMaterial3D
		mat.vertex_color_use_as_albedo = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_texture = FxPainted.texture("formes", "arc")
		mat.albedo_color = Color(str(node.spec.coeur)) if i == 0 else color
		shape.material_override = mat
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(shape)
		node.shapes.append(shape)
	node.advance(0)
	var tween := node.create_tween()
	tween.tween_method(node.advance, 0.0, 1.0, seconds / fx.speed)
	tween.tween_callback(node.queue_free)
	await tween.finished

func advance(k: float) -> void:
	progress = k
	position = source.lerp(target, k)
	var parent := get_parent() as Node3D
	var eye := (parent.to_local(camera.global_position) - position).normalized()
	var along := (target - source).normalized()
	var axis := along - eye * along.dot(eye)
	if axis.length_squared() < .01: axis = parent.global_basis.inverse() * camera.global_basis.x
	axis = axis.normalized()
	var up := eye.cross(axis).normalized()
	basis = Basis(axis, up, axis.cross(up))
	var size_ := lerpf(float(spec.taille_depart), float(spec.taille_fin), smoothstep(0, .4, k))
	scale = Vector3.ONE * size_
	for i in shapes.size():
		(shapes[i].material_override as StandardMaterial3D).albedo_color.a = \
			sin(PI * clampf(k, 0, 1)) * float(spec.alpha_reduit if reduced else spec.alpha) \
			* (1.0 if i == 0 else float(spec.halo_alpha))
