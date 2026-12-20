class_name BattleFxShapes
extends RefCounted
## Les formes animées des effets de combat de [BattleFx] : arcs de lame, estoc, tourbillon, onde,
## colonne, dôme, sceau, révélation et spirales. Elles posent leurs nœuds sur le terrain de
## [member fx] (qui fournit la vitesse, la caméra et les matériaux) et s'effacent seules.

var fx: BattleFx


func _init(target: BattleFx) -> void:
	fx = target


func slash(mesh: Mesh, at: Vector3, color: Color, roll: float, seconds: float, delay: float = 0.0) -> void:
	var node := fx.shape_node(mesh, color, at)
	fx.face_camera(node, roll)
	node.scale = Vector3.ONE * 0.75
	node.visible = delay <= 0.0
	var tw := fx.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay / fx.speed)
		tw.tween_callback(node.show)
	tw.tween_property(node, "scale", Vector3.ONE * 1.15, seconds / fx.speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_method(_rolled.bind(node), 0.0, deg_to_rad(55.0), seconds / fx.speed)
	tw.parallel().tween_property(node.material_override, "albedo_color:a", 0.0, seconds / fx.speed).set_ease(Tween.EASE_IN)
	tw.tween_callback(node.queue_free)


func thrust(at: Vector3, toward: Vector3, color: Color) -> void:
	var node := fx.shape_node(FxMeshes.thrust(), color, at)
	var dir := at - toward if toward != Vector3.ZERO else Vector3.RIGHT
	var roll := 0.0
	if fx.camera != null:
		var basis_ := fx.global_basis.inverse() * fx.camera.global_basis
		roll = rad_to_deg(atan2(dir.dot(basis_.y), dir.dot(basis_.x)))
	fx.face_camera(node, roll)
	node.scale = Vector3(0.2, 1, 1)
	var tw := fx.create_tween()
	tw.tween_property(node, "scale", Vector3(1.25, 1, 1), 0.12 / fx.speed).set_ease(Tween.EASE_OUT)
	tw.tween_property(node.material_override, "albedo_color:a", 0.0, 0.16 / fx.speed)
	tw.tween_callback(node.queue_free)


func whirl(at: Vector3, color: Color) -> void:
	for i in 2:
		var node := fx.shape_node(FxMeshes.arc(0.7, 0.12, 0, 200), color, at + Vector3.UP * (i * 0.35 - 0.25))
		node.rotation = Vector3(PI / 2, i * PI, 0)
		var tw := fx.create_tween()
		tw.tween_property(node, "rotation:y", node.rotation.y + TAU * 0.8, 0.4 / fx.speed)
		tw.parallel().tween_property(node, "position:y", node.position.y + 0.5, 0.4 / fx.speed)
		tw.parallel().tween_property(node.material_override, "albedo_color:a", 0.0, 0.4 / fx.speed).set_ease(Tween.EASE_IN)
		tw.tween_callback(node.queue_free)


func wave(at: Vector3, color: Color, radius: float, seconds: float) -> void:
	var node := fx.shape_node(FxMeshes.ring(0.72, 0.9, 1.0), color, at + Vector3.UP * 0.04)
	node.scale = Vector3.ONE * 0.2
	var tw := fx.create_tween()
	tw.tween_property(node, "scale", Vector3.ONE * radius, seconds / fx.speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(node.material_override, "albedo_color:a", 0.0, seconds / fx.speed).set_ease(Tween.EASE_IN)
	tw.tween_callback(node.queue_free)


func column(at: Vector3, color: Color) -> void:
	var node := fx.shape_node(FxMeshes.column(), color, at)
	node.scale = Vector3(1, 0.05, 1)
	var tw := fx.create_tween()
	tw.tween_property(node, "scale", Vector3(1, 1, 1), 0.2 / fx.speed).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector3(0.3, 1.2, 0.3), 0.45 / fx.speed)
	tw.parallel().tween_property(node.material_override, "albedo_color:a", 0.0, 0.45 / fx.speed)
	tw.tween_callback(node.queue_free)


func dome(at: Vector3, color: Color, height: float) -> void:
	var node := fx.shape_node(FxMeshes.dome(maxf(0.8, height * 0.7)), color, at)
	node.scale = Vector3.ONE * 0.3
	var tw := fx.create_tween()
	tw.tween_property(node, "scale", Vector3.ONE * 1.08, 0.18 / fx.speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(node, "scale", Vector3.ONE, 0.1 / fx.speed)
	tw.tween_interval(0.35 / fx.speed)
	tw.tween_property(node.material_override, "albedo_color:a", 0.0, 0.3 / fx.speed)
	tw.tween_callback(node.queue_free)
	wave(at, color, 1.3, 0.35)


func seal(at: Vector3, color: Color) -> void:
	var painted := FxPainted.shape_material("sceau") != null
	var node := fx.shape_node(FxMeshes.disc() if painted else FxMeshes.seal(), color, at + Vector3.UP * 0.05)
	node.material_override.albedo_color.a = 0.0
	var tw := fx.create_tween()
	tw.tween_property(node.material_override, "albedo_color:a", color.a, 0.12 / fx.speed)
	tw.parallel().tween_property(node, "rotation:y", PI * 0.5, 0.9 / fx.speed)
	tw.tween_property(node.material_override, "albedo_color:a", 0.0, 0.3 / fx.speed)
	tw.tween_callback(node.queue_free)


func reveal(at: Vector3, color: Color) -> void:
	for i in 2:
		var node := fx.shape_node(FxMeshes.ring(0.75, 0.9, 1.0, true), color, at)
		fx.face_camera(node, 0.0)
		node.scale = Vector3.ONE * 0.15
		var tw := fx.create_tween()
		tw.tween_interval(i * 0.12 / fx.speed)
		tw.tween_property(node, "scale", Vector3.ONE * (1.1 + 0.4 * i), 0.4 / fx.speed).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(node.material_override, "albedo_color:a", 0.0, 0.4 / fx.speed).set_ease(Tween.EASE_IN)
		tw.tween_callback(node.queue_free)


func coils(at: Vector3, color: Color, height: float) -> void:
	for i in 3:
		var node := fx.shape_node(FxMeshes.ring(0.82, 0.92, 1.0), color, at + Vector3.UP * height * (0.25 + 0.22 * i))
		node.scale = Vector3.ONE * 1.4
		var tw := fx.create_tween()
		tw.tween_property(node, "scale", Vector3.ONE * 0.45, 0.3 / fx.speed).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
		tw.tween_interval(0.2 / fx.speed)
		tw.tween_property(node.material_override, "albedo_color:a", 0.0, 0.25 / fx.speed)
		tw.tween_callback(node.queue_free)


func _rolled(angle: float, node: Node3D) -> void:
	if is_instance_valid(node):
		node.rotate_object_local(Vector3.FORWARD, angle * 0.04)
