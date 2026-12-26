class_name RidgeGround
extends RefCounted
## Sol d'une arête au-dessus des nuages (section `trace.arete` d'un lieu tracé) : herbe projetée selon
## la pente (jamais étirée), roche fracturée à deux échelles, et brume qui monte des nuages le long
## des parois. Sans cette section, le terrain garde [method TrailBuilder.terrain_material].
##
## `arete` : {pente [début, fin] (1 − normale.y où la roche prend le dessus), relief (0 à 1),
## brume [bas, haut] (m, hauteurs du lieu où la paroi est noyée puis dégagée)}.

const SHADER: Shader = preload("res://game/world/ridge_ground.gdshader")


static func material(spec: Dictionary, surfaces: Dictionary) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	for pair: Array in [["herbe", "floor"], ["roche", "roche"]]:
		var surface: Dictionary = surfaces.get(pair[1], {})
		var path := str(surface.get("albedo", ""))
		if ResourceLoader.exists(path):
			paint.set_shader_parameter(pair[0] + "_image", load(path))
		paint.set_shader_parameter(pair[0] + "_teinte", Color(str(surface.get("tint", "ffffff"))))
		paint.set_shader_parameter(pair[0] + "_echelle", 1.0 / maxf(float(surface.get("tile_m", 3.0)), 0.01))
	var normal := str((surfaces.get("roche", {}) as Dictionary).get("albedo", "")).get_basename() + SurfaceMaterial.RELIEF_NORMAL
	if ResourceLoader.exists(normal):
		paint.set_shader_parameter("roche_relief", load(normal))
	paint.set_shader_parameter("relief", float(spec.get("relief", 0.8)))
	var steep: Array = spec.get("pente", [0.22, 0.4])
	paint.set_shader_parameter("pente", Vector2(steep[0], steep[1]))
	var mist: Array = spec.get("brume", [-100.0, -99.0])
	paint.set_shader_parameter("brume_y", Vector2(mist[0], mist[1]))
	return paint


## Donne au sol du lieu bâti sous [param place] la brume du moment ([param haze]) ; rend sa matière,
## que le bord naturel partage ([FarEdge]) ; null si le lieu n'a pas de section `arete`.
static func join_haze(layout: RoomLayout, place: Node, haze: Color) -> ShaderMaterial:
	if layout.trail == null or not layout.trail.data.has("arete"):
		return null
	var ground := place.get_node_or_null("Salle/Sol/Terrain") as MeshInstance3D
	var paint: ShaderMaterial = ground.material_override if ground != null \
		else material(layout.trail.data.arete, layout.data.get("surfaces", {}))
	paint.set_shader_parameter("brume", haze)
	return paint
