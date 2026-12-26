class_name CloudSea
extends RefCounted
## Mer de nuages en relief ([FarScenery]) : bancs bombés qui dérivent lentement et se perdent dans la
## brume de l'horizon, à la place de la nappe plate. Demandée par `mer_nuages.bancs` (région, ou un
## seul lieu par `lointain.reglages.mer_nuages`) : {relief (m), clair, sombre (couleurs, facultatives),
## tuile (m), derive (m/s), calme (m autour du lieu où les bancs restent bas), moments ({matin, jour, soir,
## nuit} : réglages propres au moment), horizon [début, fin] (parts du rayon où ils se perdent dans la brume)}. Sans couleurs, celles de la lumière et de la brume du moment.
##
## Une grille posée autour du lieu, un appel de dessin, opaque : le relief est lu dans la texture par
## les sommets, la lumière rasante y est déjà peinte (tools/assets/roche_et_nuages.py).

const SHADER: Shader = preload("res://game/world/cloud_sea.gdshader")
const IMAGE: String = "res://assets/decor/monts/textures/mer_nuages.jpg"
const RINGS: int = 28
const SECTORS: int = 52


static func build(spec: Dictionary, radius: float, haze: Color, light: Color, moment: String = "") -> MeshInstance3D:
	var banks := (spec.bancs as Dictionary).merged((spec.bancs.get("moments", {}) as Dictionary).get(moment, {}), true)
	var node := MeshInstance3D.new()
	node.name = "MerDeNuages"
	node.mesh = grid(radius)
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	paint.set_shader_parameter("nuages", load(IMAGE))
	paint.set_shader_parameter("brume", haze)
	# Clair : la lumière du moment sur du blanc ; sombre : le creux, vers la brume assombrie.
	var white := Color(light.r * 1.3, light.g * 1.3, light.b * 1.3).clamp(Color.BLACK, Color.WHITE)
	paint.set_shader_parameter("clair", Color(str(banks.clair)) if banks.has("clair") else white)
	paint.set_shader_parameter("sombre", Color(str(banks.sombre)) if banks.has("sombre") else haze.darkened(0.3))
	paint.set_shader_parameter("relief", float(banks.get("relief", 14.0)))
	paint.set_shader_parameter("tuile", float(banks.get("tuile", 260.0)))
	paint.set_shader_parameter("calme", float(banks.get("calme", 60.0)))
	if banks.has("horizon"):
		paint.set_shader_parameter("horizon", Vector2(banks.horizon[0], banks.horizon[1]))
	paint.set_shader_parameter("fin", radius)
	paint.set_shader_parameter("derive", 0.0 if Settings.values.switch("mouvements_reduits")
		else float(banks.get("derive", 0.8)))
	node.material_override = paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 60.0
	return node


## Disque en grille polaire, serré près du lieu ; faces tournées vers le ciel.
static func grid(radius: float) -> ArrayMesh:
	var buf := ShapeBuffer.new()
	buf.add(Vector3.ZERO, Vector3.UP, Vector3.RIGHT, Color.WHITE, Vector2.ZERO)
	for ring in RINGS:
		var away := radius * pow(float(ring + 1) / RINGS, 2.2)
		for k in SECTORS:
			var angle := TAU * (k + 0.5 * (ring % 2)) / SECTORS
			buf.add(Vector3(sin(angle), 0.0, -cos(angle)) * away, Vector3.UP, Vector3.RIGHT, Color.WHITE, Vector2.ZERO)
	for k in SECTORS:
		buf.indices.append_array([0, 1 + k, 1 + (k + 1) % SECTORS])
	for ring in RINGS - 1:
		for k in SECTORS:
			var a := 1 + ring * SECTORS + k
			var b := 1 + ring * SECTORS + (k + 1) % SECTORS
			buf.indices.append_array([a, a + SECTORS, b, b, a + SECTORS, b + SECTORS])
	return buf.mesh()
