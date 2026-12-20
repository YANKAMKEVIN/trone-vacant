class_name BattleArena
extends RefCounted
## Les décors de l'arène d'essai de [BattleStage] : anneau de sélection, sol, lune et braseros.


## Anneau turquoise posé au sol sous un combattant visé (caché jusqu'à la sélection).
static func make_ring() -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.55
	torus.outer_radius = 0.66
	ring.mesh = torus
	ring.scale = Vector3(1, 0.08, 1)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = UiTokens.color("TURQUOISE")
	ring.material_override = mat
	ring.visible = false
	return ring


## Lieu d'essai : sol de pierre sombre, nuit indigo, une lune et deux braseros turquoise. Le
## combat de l'histoire se jouera dans le lieu de la rencontre (lot suivant).
static func build(stage: Node3D) -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("0c0f20")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("51626e")
	e.ambient_light_energy = 0.9
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	stage.add_child(env)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("aab8e0")
	moon.light_energy = 0.9
	moon.shadow_enabled = true
	moon.rotation_degrees = Vector3(-55, 35, 0)
	stage.add_child(moon)
	for x in [-5.5, 4.5]:
		var fire := OmniLight3D.new()
		fire.light_color = UiTokens.color("TURQUOISE")
		fire.light_energy = 2.5
		fire.omni_range = 9.0
		fire.position = Vector3(x, 2.2, -0.5)
		stage.add_child(fire)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("2a2a33")
	mat.roughness = 0.95
	floor_mesh.material_override = mat
	stage.add_child(floor_mesh)
