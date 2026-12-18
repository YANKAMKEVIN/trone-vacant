class_name FxSpearImpact
extends Node3D
## Fragments de lumière axiaux : un contact de projection, sans gerbe d'étoiles générique.
var spec: Dictionary
var shapes: Array[MeshInstance3D] = []
var axes: Array[Vector3] = []
var light: OmniLight3D
var reduced := false

static func emit(fx: BattleFx, at: Vector3, from: Vector3, settings: Dictionary = {}) -> void:
	var node := FxSpearImpact.new()
	node.name = "ChocAncestral"
	node.spec = SpearProjection3D.data().choc if settings.is_empty() else settings
	node.reduced = fx.reduced_motion
	fx.add_child(node)
	node.position = at
	var along := (at - from).normalized()
	if along.length_squared() < .01: along = Vector3.RIGHT
	var side := along.cross(Vector3.UP).normalized()
	if side.length_squared() < .01: side = Vector3.FORWARD
	var up := side.cross(along).normalized()
	var eye := (fx.to_local(fx.camera.global_position) - at).normalized()
	var count := int(node.spec.fragments if fx.load.get("detail", false) else node.spec.fragments_bas)
	for i in count:
		var angle := TAU * float(i) / count + .3
		var axis := side * cos(angle) + up * sin(angle)
		var shape := MeshInstance3D.new()
		shape.mesh = FxMeshes.thrust(float(node.spec.longueur_m), float(node.spec.largeur_m))
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.vertex_color_use_as_albedo = true
		mat.albedo_color = Color(str(node.spec.coeur if i == 0 else node.spec.couleur))
		mat.albedo_color *= float(node.spec.intensite)
		shape.material_override = mat
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Fragments dans le plan transversal au choc ; le visage reste au centre libre.
		var cross_ := eye.cross(axis).normalized()
		if cross_.length_squared() < .01: cross_ = along
		shape.basis = Basis(axis, cross_, axis.cross(cross_).normalized())
		node.add_child(shape)
		node.shapes.append(shape)
		node.axes.append(axis)
	if bool(fx.load.get("lumieres", false)) and not node.reduced:
		node.light = OmniLight3D.new()
		node.light.light_color = Color(str(node.spec.couleur))
		node.light.omni_range = float(node.spec.portee_m)
		node.light.shadow_enabled = false
		node.add_child(node.light)
	node.advance(0)
	var tween := node.create_tween()
	tween.tween_method(node.advance, 0.0, 1.0, float(node.spec.duree_s) / fx.speed)
	tween.tween_callback(node.queue_free)

func advance(k: float) -> void:
	var size_ := lerpf(1.0, .35, k)
	var radius := lerpf(float(spec.rayon_m), float(spec.expansion_m), 1 - pow(1 - k, 2))
	var alpha := pow(1 - k, 2) * float(spec.alpha_reduit if reduced else spec.alpha)
	for i in shapes.size():
		shapes[i].position = axes[i] * radius
		shapes[i].scale = Vector3.ONE * size_
		(shapes[i].material_override as StandardMaterial3D).albedo_color.a = alpha
	if light != null: light.light_energy = pow(1 - k, 2) * float(spec.lumiere)
