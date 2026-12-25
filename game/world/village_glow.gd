class_name VillageGlow
extends RefCounted
## Foyers allumés d'un village (`lueurs` du lieu) : la porte des cases rondes s'éclaire de l'intérieur
## et une tache chaude s'étale devant le seuil. Peint, sans une seule vraie lumière : deux appels de
## dessin pour tout le village, le téléphone ne calcule rien de plus. Masqué au niveau bas.
##
## Champs : `moments` (moment → force, 0 à 1), `couleur`, `maisons` (identifiants de `batisses`), `taches`
## [[x, z, rayon, couleur, hauteur?], …] : halo au pied des objets ; hauteur = 0,05 m par défaut.

const NODE_NAME: String = "Lueurs"
## Longueur de la tache devant le seuil, demi-largeurs au seuil et au bout, en mètres [D].
const REACH: float = 3.4
const NEAR: float = 0.42
const FAR: float = 1.7
const STEPS: int = 8
const SIDES: int = 6
const HALO_RINGS: int = 6
const HALO_SIDES: int = 14


## Pose les lueurs de [param layout] sous [param parent] ; null si rien n'est allumé à ce moment.
static func build(layout: RoomLayout, parent: Node3D, moment: String) -> Node3D:
	var spec: Dictionary = layout.data.get("lueurs", {})
	var force := float((spec.get("moments", {}) as Dictionary).get(moment, 0.0))
	if force <= 0.0:
		return null
	var color := Color(str(spec.get("couleur", "ffad5c"))).srgb_to_linear()
	var doors := SurfaceTool.new()
	var pools := SurfaceTool.new()
	doors.begin(Mesh.PRIMITIVE_TRIANGLES)
	pools.begin(Mesh.PRIMITIVE_TRIANGLES)
	for house in lit_houses(layout):
		if str(house.type) == "case_ronde":  # la case-fleur a sa vraie porte et son foyer
			_door(doors, layout, house, color * force)
		_pool(pools, layout, house, color * force)
	for spot: Array in spec.get("taches", []):
		_halo(pools, layout, spot, force)
	var root := Node3D.new()
	root.name = NODE_NAME
	root.add_to_group(TrailDressing.DENSE_GROUP)
	parent.add_child(root)
	var lit := doors.commit()
	if lit.get_surface_count() > 0:
		_add(root, "Portes", lit, false)
	_add(root, "Seuils", pools.commit(), true)
	return root


static func lit_houses(layout: RoomLayout) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var wanted: Array = (layout.data.get("lueurs", {}) as Dictionary).get("maisons", [])
	for house: Dictionary in layout.data.get("batisses", []):
		if house.id in wanted and (str(house.type) == "case_ronde" or str(house.type) in KitWind.HOUSES or str(house.type) == "case_racine"):
			out.append(house)
	return out


## Repère de la façade : origine au pied du mur devant la porte, z vers le dehors.
static func facade(layout: RoomLayout, house: Dictionary) -> Transform3D:
	var at: Array = house.position
	var turn := Basis(Vector3.UP, deg_to_rad(float(house.get("yaw_deg", 0.0))))
	var foot := Vector3(at[0], float(at[1]) + layout.ground_y(at[0], at[2]), at[2])
	return Transform3D(turn, foot + turn * Vector3(0, 0, minf(house.taille[0], house.taille[1]) / 2.0))


## Fond de la porte : clair en bas (le foyer), presque noir sous l'arc.
static func _door(tool: SurfaceTool, layout: RoomLayout, house: Dictionary, color: Color) -> void:
	var at := facade(layout, house)
	var arch := KitVillage.door_arch()
	var heart := Vector3(0.12, 0.45, 0.075)
	for k in arch.size():
		for p: Vector3 in [heart, arch[k] + Vector3(0, 0, 0.075), arch[(k + 1) % arch.size()] + Vector3(0, 0, 0.075)]:
			var fall := clampf(1.0 - p.distance_to(heart) / 1.15, 0.0, 1.0)
			var tone := color * lerpf(0.05, 0.85, fall * fall)
			tool.set_color(Color(tone.r, tone.g * lerpf(0.45, 0.85, fall), tone.b * lerpf(0.25, 0.6, fall), 1.0))
			tool.add_vertex(at * p)


## Tache au sol, qui épouse le terrain : forte au seuil, éteinte sur les bords.
static func _pool(tool: SurfaceTool, layout: RoomLayout, house: Dictionary, color: Color) -> void:
	var at := facade(layout, house)
	var point := func(i: int, j: int) -> Array:
		var u := float(i) / STEPS
		var v := float(j) / SIDES * 2.0 - 1.0
		var p := at * Vector3(v * lerpf(NEAR, FAR, u), 0.0, 0.62 + u * REACH)
		p.y = layout.ground_y(p.x, p.z) + 0.05
		var glow := (1.0 - u) * (1.0 - u) * (1.0 - v * v) * 0.4
		return [p, Color(color.r * glow, color.g * glow, color.b * glow, 1.0)]
	for i in STEPS:
		for j in SIDES:
			for c: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var vertex: Array = point.call(i + c[0], j + c[1])
				tool.set_color(vertex[1])
				tool.add_vertex(vertex[0])


## Halo rond, posé sur le terrain, qui s'éteint au bord.
static func _halo(tool: SurfaceTool, layout: RoomLayout, spot: Array, force: float) -> void:
	var color := Color(str(spot[3])).srgb_to_linear() * force
	var point := func(ring: int, k: int) -> Array:
		var at := Vector2(spot[0], spot[1]) + Vector2.RIGHT.rotated(TAU * k / HALO_SIDES) * float(spot[2]) * ring / HALO_RINGS
		var glow := pow(1.0 - float(ring) / HALO_RINGS, 2.3) * 0.40
		return [Vector3(at.x, layout.ground_y(at.x, at.y) + (float(spot[4]) if spot.size() > 4 else .05), at.y), Color(color.r * glow, color.g * glow, color.b * glow, 1.0)]
	for ring in HALO_RINGS:
		for k in HALO_SIDES:
			for c: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var vertex: Array = point.call(ring + c[0], k + c[1])
				tool.set_color(vertex[1])
				tool.add_vertex(vertex[0])


static func _add(root: Node3D, id: String, mesh: Mesh, additive: bool) -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	if additive:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		material.disable_fog = true
	var node := MeshInstance3D.new()
	node.name = id
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
