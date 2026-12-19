class_name StormSpearFx
extends Node3D
## Filaments sur le vrai fer, trace en espace monde et décharge locale ; aucune image plein écran.

var spear: MeshInstance3D
var camera: Camera3D
var rate := 1.0
var reduced := false
var detail := true
var lights := true
var power := 0.0
var tracing := false
var _clock := 0.0
var _coils: Array[MeshInstance3D] = []
var _trail: MeshInstance3D
var _halo: MeshInstance3D
var _history := PackedVector3Array()
var _times := PackedFloat32Array()
var _spec: Dictionary


func _ready() -> void:
	_spec = SpearStorm3D.data()
	for i in int(_spec.coils.nombre):
		_coils.append(_shape(Color(str(_spec.coeur)) if i == 0 else Color(str(_spec.couleur))))
	_trail = _shape(Color(str(_spec.coeur)))
	_halo = _shape(Color(str(_spec.couleur), 0.3))


func tip_world() -> Vector3:
	var box := spear.get_aabb()
	return spear.to_global(Vector3(0, box.end.y, 0))


func _process(delta: float) -> void:
	if not is_instance_valid(spear):
		queue_free()
		return
	_clock += delta * rate
	var box := spear.get_aabb()
	var eye := to_local(camera.global_position)
	for index in _coils.size():
		var points := PackedVector3Array()
		var count := int(_spec.coils.segments) if detail else int(_spec.coils.segments_bas)
		for i in count + 1:
			var k := float(i) / count
			var a := TAU * (k * float(_spec.coils.tours) + index * 0.5 - _clock * float(_spec.coils.frequence_hz))
			var radius := float(_spec.coils.rayon_m) * sin(PI * k) * power
			var y := lerpf(box.position.y + box.size.y * float(_spec.coils.debut_tige), box.end.y, k)
			points.append(to_local(spear.to_global(Vector3(cos(a) * radius, y, sin(a) * radius))))
		_coils[index].mesh = FxMeshes.ribbon(points, float(_spec.coils.largeur_m), eye)
		(_coils[index].material_override as StandardMaterial3D).albedo_color.a = power \
			* float(_spec.coils.alpha_reduit if reduced else _spec.coils.alpha)
	if tracing:
		_record_trace(to_local(tip_world()))
	if _history.size() > 1:
		_trail.mesh = FxMeshes.ribbon(_history, float(_spec.trace.largeur_m), eye)
		_halo.mesh = FxMeshes.ribbon(_history, float(_spec.trace.halo_m), eye)
	_trail.visible = tracing and not reduced and _history.size() > 1
	_halo.visible = _trail.visible and detail


func _record_trace(point: Vector3) -> void:
	# Une pause ou une transition de clip ne doit pas laisser un triangle suspendu.
	while not _times.is_empty() and _clock - _times[0] > float(_spec.trace.vie_s):
		_pop_trace()
	if not _history.is_empty() and point.distance_to(_history[-1]) > float(_spec.trace.saut_max_m):
		_history.clear()
		_times.clear()
	if _history.is_empty() or point.distance_to(_history[-1]) > float(_spec.trace.pas_m):
		_history.append(point)
		_times.append(_clock)
	var length_ := 0.0
	for i in range(_history.size() - 1, 0, -1):
		length_ += _history[i].distance_to(_history[i - 1])
		if length_ > float(_spec.trace.longueur_max_m):
			for j in i: _pop_trace()
			break
	while _history.size() > int(_spec.trace.points): _pop_trace()


func _pop_trace() -> void:
	_history.remove_at(0)
	_times.remove_at(0)


func contact(world_chest: Vector3, world_feet: Vector3) -> void:
	var root := Node3D.new()
	root.name = "DechargePercee"
	get_parent().get_parent().add_child(root)  # terrain : survit à la fin de la charge, possède sa durée
	var a := root.to_local(tip_world())
	var b := root.to_local(world_chest)
	var ground := root.to_local(world_feet) + Vector3.UP * float(_spec.contact.decalage_sol_m)
	var eye := root.to_local(camera.global_position)
	var rng := RandomNumberGenerator.new()
	rng.seed = 713
	var spec: Dictionary = _spec.contact
	var shapes: Array[MeshInstance3D] = []
	var bolt := FxMeshes.bolt_points(a, b, int(spec.segments), float(spec.jitter_m), rng)
	shapes.append(_under(root, FxMeshes.ribbon(bolt, float(spec.largeur_m), eye),
		Color(str(_spec.coeur))))
	# Trois décharges brisées vers le sol : direction du choc, pas une gerbe qui cache le buste.
	for i in int(spec.branches) if detail else int(spec.branches_bas):
		var angle := TAU * i / float(spec.branches)
		var foot := ground + Vector3(cos(angle) * float(spec.rayon_m), 0,
			sin(angle) * float(spec.rayon_m))
		var points := FxMeshes.bolt_points(b, foot, int(spec.segments_branches), float(spec.jitter_branches_m), rng)
		shapes.append(_under(root, FxMeshes.ribbon(points, float(spec.largeur_m), eye),
			Color(str(_spec.couleur), 0.8 if not reduced else 0.35)))
	var ring := _under(root, FxMeshes.ring(float(spec.anneau[0]), float(spec.anneau[1]),
		float(spec.anneau[2]), false, int(spec.segments_anneau)), Color(str(_spec.or), 0.7))
	ring.position = ground
	shapes.append(ring)
	var tw := root.create_tween()
	tw.set_parallel(true)
	for shape in shapes:
		tw.tween_property(shape.material_override, "albedo_color:a", 0.0, float(spec.duree_s) / rate)
	tw.tween_property(ring, "scale", Vector3.ONE * float(spec.expansion_anneau), float(spec.duree_s) / rate)
	if lights:
		var light := OmniLight3D.new()
		light.light_color = Color(str(_spec.couleur))
		light.light_energy = float(spec.lumiere) * (0.3 if reduced else 1.0)
		light.omni_range = float(spec.portee_lumiere_m)
		light.shadow_enabled = false
		root.add_child(light)
		light.position = b
		tw.tween_property(light, "light_energy", 0.0, float(spec.duree_s) / rate)
	tw.chain().tween_callback(root.queue_free)


func _shape(color: Color) -> MeshInstance3D:
	return _under(self, null, color)


static func _under(parent: Node3D, mesh: Mesh, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := FxParticles.additive(false).duplicate() as StandardMaterial3D
	var tint := color * float(SpearStorm3D.data().eclat_hdr)
	tint.a = color.a
	mat.albedo_color = tint
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	node.material_override = mat
	parent.add_child(node)
	return node
