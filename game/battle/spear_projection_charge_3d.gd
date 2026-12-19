class_name SpearProjectionCharge3D
extends Node3D
## Concentration au vrai fer, calée sur l'horloge du geste ; aucune attente supplémentaire.
var clock: AdultSpearClock3D
var spear: MeshInstance3D
var camera: Camera3D
var reduced := false
var detail := false
var marker_s := 0.0
var spec: Dictionary
var shapes: Array[MeshInstance3D] = []
var light: OmniLight3D

static func start(d: BattleDirector, uid: String, timer: AdultSpearClock3D) -> void:
	var figure := d.stage.figure(uid)
	var weapon := figure.find_child("Arme_lance", true, false) as MeshInstance3D
	if weapon == null: return
	var node := SpearProjectionCharge3D.new()
	node.name = "ConcentrationLance"
	node.clock = timer
	node.spear = weapon
	node.camera = d.stage.camera
	node.reduced = d.stage.reduced_motion
	node.detail = bool(d.fx.load.get("detail", false))
	var settings := SpearProjection3D.data(timer.clip.get_slice("/", 1))
	node.spec = settings.concentration
	node.marker_s = float(settings.geste.contact_s)
	node.process_priority = 20 # après la vraie pose du squelette
	figure.add_child(node)
	for i in int(node.spec.filaments) if node.detail else 1:
		var shape := MeshInstance3D.new()
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.vertex_color_use_as_albedo = true
		mat.albedo_color = Color(str(node.spec.coeur if i == 0 else node.spec.couleur))
		mat.albedo_color *= float(node.spec.intensite)
		mat.albedo_color.a = 0
		shape.material_override = mat
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(shape)
		node.shapes.append(shape)
	if bool(d.fx.load.get("lumieres", false)) and not node.reduced:
		node.light = OmniLight3D.new()
		node.light.light_color = Color(str(node.spec.couleur))
		node.light.light_energy = 0
		node.light.omni_range = float(node.spec.portee_m)
		node.light.shadow_enabled = false
		node.add_child(node.light)

func _process(_delta: float) -> void:
	if not is_instance_valid(clock) or clock.done or not is_instance_valid(spear) \
			or clock.elapsed >= marker_s:
		queue_free()
		return
	var k := clampf(inverse_lerp(float(spec.debut_s), marker_s, clock.elapsed), 0, 1)
	var power := smoothstep(0, 1, k)
	var tip := spear.get_aabb().end.y
	var eye := to_local(camera.global_position)
	for index in shapes.size():
		var points := PackedVector3Array()
		for i in int(spec.segments) + 1:
			var p := float(i) / float(spec.segments)
			var angle := TAU * (p * float(spec.tours) + float(index) / shapes.size() - k * .5)
			var radius := float(spec.rayon_m) * sin(PI * p) * power
			var at := Vector3(cos(angle) * radius, tip - float(spec.longueur_m) * (1 - p), sin(angle) * radius)
			points.append(to_local(spear.to_global(at)))
		shapes[index].mesh = FxMeshes.ribbon(points, float(spec.largeur_m), eye, true, true)
		(shapes[index].material_override as StandardMaterial3D).albedo_color.a = power \
			* float(spec.alpha_reduit if reduced else spec.alpha)
	if light != null:
		light.position = to_local(spear.to_global(Vector3(0, tip, 0)))
		light.light_energy = power * float(spec.lumiere)
