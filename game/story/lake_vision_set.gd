class_name LakeVisionSet
extends RefCounted
## Décor original du rêve : eau, reflet du vrai rig, ruines et roseaux. Aucun fichier externe.

const WATER: Shader = preload("res://game/story/lake_vision_water.gdshader")
const REFLECTION: Shader = preload("res://game/story/lake_vision_reflection.gdshader")
## Comme SkinLook : le serveur peut relire le matériau pendant la libération d'une instance.
## Cache borné par les textures de cette seule silhouette, partagé par les visites du rêve.
static var _reflections: Dictionary = {}


static func build(root: Node3D, flags: Dictionary) -> Dictionary:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var paint := ProceduralSkyMaterial.new()
	paint.sky_top_color = Color("060d24")
	paint.sky_horizon_color = Color("182d40")
	paint.ground_horizon_color = Color("182d40")
	paint.ground_bottom_color = Color("081320")
	sky.sky_material = paint
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("647994")
	env.ambient_light_energy = 0.32
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_light_color = Color("1d354a")
	env.fog_density = 0.025
	env.fog_sky_affect = 0.65
	world.environment = env
	root.add_child(world)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("a2d4e3")
	moon.light_energy = 1.25
	moon.rotation_degrees = Vector3(-28, -155, 0)
	moon.shadow_enabled = false
	root.add_child(moon)
	var water := ShaderMaterial.new()
	water.shader = WATER
	var plane := PlaneMesh.new()
	plane.size = Vector2(500, 500)
	var lake := MeshInstance3D.new()
	lake.mesh = plane
	lake.material_override = water
	lake.position.y = -0.025
	root.add_child(lake)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("122632")
	stone.roughness = 0.95
	_ruins(root, stone)
	# Roseaux réunis dans un seul maillage, de part et d'autre du passage sur l'eau.
	var reeds := SurfaceTool.new()
	reeds.begin(Mesh.PRIMITIVE_TRIANGLES)
	var reed_material := stone.duplicate() as StandardMaterial3D
	reed_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	reeds.set_material(reed_material)
	for i in 64:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * (3.3 + float(i % 7) * 0.19)
		var z := -2.0 - float(i / 7) * 0.6
		var tall := 0.65 + float(i % 5) * 0.13
		for vertex: Vector3 in [Vector3(x - 0.015, 0, z), Vector3(x + side * 0.16, tall, z), Vector3(x + 0.015, 0, z)]:
			reeds.set_normal(Vector3.FORWARD)
			reeds.add_vertex(vertex)
	var reed_mesh := MeshInstance3D.new()
	reed_mesh.mesh = reeds.commit()
	root.add_child(reed_mesh)
	var figure := CharacterModel.create("alma", flags)
	figure.name = "Silhouette"
	root.add_child(figure)
	var mirror := CharacterModel.create("alma", flags)
	mirror.name = "Reflet"
	mirror.scale.y = -1.0
	root.add_child(mirror)
	# Le reflet reprend le mouvement du rig, pas les correcteurs de texture du visage.
	mirror.set_process(false)
	for node in mirror.find_children("*", "", true, false):
		if node is FaceLife: node.set_process(false)
	for mesh: MeshInstance3D in mirror.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for parameter: StringName in [&"mimique", &"sourire", &"regard", &"tete_x", &"tete_y", &"tete_z"]:
			if mesh.get_instance_shader_parameter(parameter) != null:
				mesh.set_instance_shader_parameter(parameter, null)
		for surface in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(surface)
			var tex: Texture2D = source.get_shader_parameter("albedo_texture") if source is ShaderMaterial else (source.albedo_texture if source is BaseMaterial3D else null)
			var id := tex.get_rid().get_id() if tex != null else 0
			if not _reflections.has(id):
				var material := ShaderMaterial.new()
				material.shader = REFLECTION
				material.set_shader_parameter("albedo_texture", tex)
				_reflections[id] = material
			mesh.set_surface_override_material(surface, _reflections[id])
	var key := LakeVisionKey.create(figure)
	return {"figure": figure, "mirror": mirror, "key": key, "water": water, "environment": env}


static func _ruins(root: Node3D, stone: StandardMaterial3D) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(stone)
	for i in 9:
		var center := Vector3(-12 + i * 3.0, -0.5, -12 - float(i % 3) * 2)
		var tall := 1.8 + float(i % 4) * 0.6
		var rings: Array[PackedVector3Array] = []
		for level in 3:
			var ring := PackedVector3Array()
			for side in 7:
				var angle := TAU * float(side) / 7.0 + 0.13 * i
				var radius := (0.34 + float(i % 3) * 0.12) * (1.25 - level * 0.16)
				radius *= 1.0 + 0.12 * sin(side * 4.7 + i)
				var y := level * tall * 0.5
				if level == 2: y += 0.19 * sin(side * 2.4 + i)
				ring.append(center + Vector3(cos(angle) * radius + level * 0.06, y, sin(angle) * radius))
			rings.append(ring)
		for level in 2:
			for side in 7:
				var next := (side + 1) % 7
				var a := rings[level][side]
				var b := rings[level][next]
				var c := rings[level + 1][next]
				var d := rings[level + 1][side]
				var normal := (d - a).cross(b - a).normalized()
				for vertex: Vector3 in [a, c, b, a, d, c]:
					surface.set_normal(normal)
					surface.add_vertex(vertex)
		for side in range(1, 6):
			for vertex: Vector3 in [rings[2][0], rings[2][side + 1], rings[2][side]]:
				surface.set_normal(Vector3.UP)
				surface.add_vertex(vertex)
	var blocks := MeshInstance3D.new()
	blocks.mesh = surface.commit()
	root.add_child(blocks)
