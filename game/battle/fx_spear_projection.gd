class_name FxSpearProjection
extends Node3D
## Trait effilé et filaments courbes ; temps piloté par le tween du trajet, pas par TIME.
var source: Vector3
var target: Vector3
var camera: Camera3D
var detail := true
var reduced := false
var progress := 0.0
var _spec: Dictionary
var _shapes: Array[MeshInstance3D] = []

static func emit(fx: BattleFx, from: Vector3, to: Vector3, color: Color, seconds: float) -> void:
	var node := FxSpearProjection.new()
	node.name = "TraitAncestral"
	node.camera = fx.camera
	node.detail = bool(fx.load.get("detail", false))
	node.reduced = fx.reduced_motion
	fx.add_child(node)
	await node.play(from, to, color, seconds, fx.speed)
	node.queue_free()

func play(from: Vector3, to: Vector3, color: Color, seconds: float, rate: float) -> void:
	source = from
	target = to
	_spec = SpearProjection3D.data().trait
	for i in int(_spec.filaments) + 1 if detail else 1:
		var shape := MeshInstance3D.new()
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.vertex_color_use_as_albedo = true
		material.no_depth_test = false
		material.albedo_color = Color(str(_spec.coeur)) if i == 0 else color
		shape.material_override = material
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i == 0: shape.mesh = FxMeshes.thrust(float(_spec.longueur_m), float(_spec.largeur_m))
		add_child(shape)
		_shapes.append(shape)
	advance(0)
	var tw := create_tween()
	tw.tween_method(advance, 0.0, 1.0, seconds / rate)
	await tw.finished

func advance(k: float) -> void:
	progress = k
	var along := (target - source).normalized()
	var eye := camera.global_position if is_instance_valid(camera) else source + Vector3(3, 3, 3)
	eye = to_local(eye)
	var side := along.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.01: side = Vector3.RIGHT
	var distance := source.distance_to(target)
	var head := source.lerp(target, k)
	var length_ := minf(float(_spec.longueur_m), distance * k)
	for index in _shapes.size():
		if index == 0:
			# Une vraie pointe effilée ; les filaments accompagnent sa queue sans former une coque.
			var cross_ := along.cross((eye - head).normalized()).normalized()
			if cross_.length_squared() < 0.01: cross_ = side
			var factor := maxf(0.001, length_ / float(_spec.longueur_m))
			_shapes[index].transform = Transform3D(Basis(along * factor, cross_, along.cross(cross_)),
				head - along * length_ * 0.3)
			(_shapes[index].material_override as StandardMaterial3D).albedo_color.a = \
				sin(PI * clampf(k, 0.0, 1.0)) * float(_spec.alpha_reduit if reduced else _spec.alpha)
			continue
		var points := PackedVector3Array()
		for i in int(_spec.segments) + 1:
			var p := float(i) / float(_spec.segments)
			var point := head - along * length_ * (1 - p)
			if index > 0:
				var angle := TAU * (p * float(_spec.tours) + float(index) / float(_shapes.size()))
				point += (side * cos(angle) + Vector3.UP * sin(angle)) \
					* float(_spec.rayon_m) * sin(PI * p) * sin(PI * k)
			points.append(point)
		var width := float(_spec.filament_m)
		_shapes[index].mesh = FxMeshes.ribbon(points, width, eye, true, true)
		var mat := _shapes[index].material_override as StandardMaterial3D
		mat.albedo_color.a = sin(PI * clampf(k, 0.0, 1.0)) \
			* float(_spec.alpha_reduit if reduced else _spec.alpha) * float(_spec.filament_alpha)
