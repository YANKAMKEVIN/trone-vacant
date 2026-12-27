extends RefCounted
## Une lueur sobre à la jonction réelle des paumes ; aucune lumière pour masquer un contact absent.
static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var spec: Dictionary = phases[0]
	var a := _palm(take,str(spec.premier),str(spec.main_premier))
	var b := _palm(take,str(spec.second),str(spec.main_second))
	var root := take.objects.get(key,{}).get("node") as Node3D
	if not is_instance_valid(root):
		root = _build(spec)
		take.add_child(root)
		take.objects[key] = {"node":root,"phase":0}
	root.visible = a != Vector3.INF and b != Vector3.INF and a.distance_to(b) < .12
	if not root.visible: return
	root.global_position = a.lerp(b,.5)
	var weight := smoothstep(float(spec.get("debut",.15)),float(spec.get("debut",.15))+float(spec.get("montee",1.2)),at)
	if take.instant: weight *= .35
	root.scale = Vector3.ONE * weight
	for i in 2:
		var ring := root.get_node("Fil"+str(i)) as Node3D
		ring.rotation = Vector3(.65+i*.8,at*.35*(1 if i==0 else -1),.3+i)
	(root.get_node("Lueur") as OmniLight3D).light_energy = float(spec.get("lumiere",.18))*weight

static func _palm(take: ScenePerformance, who: String, hand: String) -> Vector3:
	var body := StagingCast.find(take.place,take.place.story.cast,who)
	var skeleton := body.get("skeleton") as Skeleton3D
	if skeleton == null: return Vector3.INF
	var palm := PerformanceReach.palm(skeleton,hand)
	return palm.get("center",Vector3.INF)

static func _build(spec: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "LienDesJumeaux"
	var colors: Array = spec.get("couleurs",["e7b65f","63c8cf"])
	var radius := float(spec.get("rayon",.025))
	for i in 2:
		var ring := MeshInstance3D.new()
		ring.name = "Fil"+str(i)
		var mesh := TorusMesh.new()
		mesh.inner_radius = radius*.85
		mesh.outer_radius = radius
		mesh.rings = 16
		mesh.ring_segments = 8
		ring.mesh = mesh
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(str(colors[i]))
		material.emission_enabled = true
		material.emission = material.albedo_color
		material.emission_energy_multiplier = .6
		ring.material_override = material
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(ring)
	var light := OmniLight3D.new()
	light.name = "Lueur"
	light.light_color = Color(str(colors[1]))
	light.omni_range = .55
	light.light_specular = 0.
	light.shadow_enabled = false
	root.add_child(light)
	return root
