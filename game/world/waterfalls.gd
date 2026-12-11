class_name Waterfalls
extends RefCounted
## Cascades (section `cascades` d'un lieu, lot B2 « relief ») : un ruban d'eau qui tombe (un seul
## quadrilatère, filets qui défilent dans le shader, sans texture) et une bruine au pied
## (quelques particules processeur, moins au niveau bas). Décor seul, sans collision.
##
## Une ligne : {id, haut: [x, y, z] (milieu du bord haut), largeur, hauteur, yaw_deg, couleur,
## bruine (nombre de gouttes, 0 pour aucune)}.

const SHADER := "res://game/world/waterfall.gdshader"


static func build(specs: Array, root: Node3D) -> Node3D:
	var node := Node3D.new()
	node.name = "Cascades"
	root.add_child(node)
	for spec: Dictionary in specs:
		node.add_child(place(spec))
	return node


static func place(spec: Dictionary) -> Node3D:
	var top: Array = spec.get("haut", [0.0, 6.0, 0.0])
	var width := float(spec.get("largeur", 1.5))
	var height := float(spec.get("hauteur", 6.0))
	var color := Color(str(spec.get("couleur", "dff4f4")))
	var node := Node3D.new()
	node.name = str(spec.get("id", "cascade"))
	node.position = Vector3(top[0], top[1], top[2])
	node.rotation.y = deg_to_rad(float(spec.get("yaw_deg", 0.0)))
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	var material := ShaderMaterial.new()
	material.shader = load(SHADER)
	material.set_shader_parameter("water_color", color)
	material.set_shader_parameter("streaks", maxf(3.0, width * 6.0))
	var sheet := MeshInstance3D.new()
	sheet.name = "Eau"
	sheet.mesh = quad
	sheet.material_override = material
	sheet.position = Vector3(0, -height / 2.0, 0)
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(sheet)
	var drops := int(spec.get("bruine", 16))
	if drops > 0:
		node.add_child(_mist(width, height, drops, color))
	return node


static func _mist(width: float, height: float, amount: int, color: Color) -> CPUParticles3D:
	var mist := CPUParticles3D.new()
	mist.name = "Bruine"
	mist.add_to_group(TrailDressing.DENSE_GROUP)
	mist.position = Vector3(0, -height + 0.2, 0.3)
	mist.amount = amount
	mist.lifetime = 1.6
	mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	mist.emission_box_extents = Vector3(width / 2.0, 0.1, 0.2)
	mist.direction = Vector3(0, 1, 0.6)
	mist.spread = 35.0
	mist.initial_velocity_min = 0.4
	mist.initial_velocity_max = 1.0
	mist.gravity = Vector3(0, -0.3, 0)
	mist.scale_amount_min = 0.5
	mist.scale_amount_max = 1.1
	var puff := QuadMesh.new()
	puff.size = Vector2(0.6, 0.6)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_color = Color(color, 0.25)
	puff.material = material
	mist.mesh = puff
	return mist
