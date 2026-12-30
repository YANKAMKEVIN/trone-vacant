class_name RegionGrass
extends Node3D
## Hautes herbes et mil d'une région continue ([RegionMap]) : semés par cases autour du héros seulement,
## une case par image au plus, toujours les mêmes au même endroit. Masqués au niveau bas.

## Côté d'une case (m) ; portée, touffes par m² et brins par touffe selon le niveau [D].
const CELL: float = 10.0
const TIERS := {
	"haut": {"portee": 44.0, "densite": 2.0, "brins": 14, "brins_loin": 7},
	"moyen": {"portee": 28.0, "densite": 1.0, "brins": 7},
}
## Rang de mil : écart entre rangs et entre pieds (m) ; un rang sur [constant MIL_GAP] manque : on y passe [D].
const MIL_ROW := Vector2(1.1, 0.75)
const MIL_GAP: int = 7
## Au-delà (m, du héros au centre de la case), des touffes à moitié moins de brins, plus larges [D].
const THIN: float = 21.0
const SHADER: Shader = preload("res://game/world/region_grass.gdshader")

var map: RegionMap
var soil: Image
var hero: Node3D
var reach: float = 0.0
var density: float = 0.0
var cells: Dictionary = {}
var grass: ShaderMaterial
var mil: ShaderMaterial
var _tuft: ArrayMesh
## Touffe des cases lointaines ; la même que de près quand le niveau n'en a qu'une.
var _thin: ArrayMesh
var _stalk: ArrayMesh
var _clumps := FastNoiseLite.new()
var _tier: String = ""
var bare_areas: Array = []


## [param look] : couleurs des touffes propres au lieu (`herbes` : `pied`, `pointe`, `verte`) et rectangles sans plantes (`vides`).
func setup(region: RegionMap, soil_map: Image, player: Node3D, look: Dictionary = {}) -> void:
	name = "Herbes"
	map = region
	soil = soil_map
	hero = player
	_clumps.seed = 12
	_clumps.frequency = 0.045
	grass = ShaderMaterial.new()
	grass.shader = SHADER
	bare_areas = look.get("vides", []).duplicate(true)
	for key: String in look:
		if key == "vides": continue
		grass.set_shader_parameter(key, Color(str(look[key])))
	mil = ShaderMaterial.new()
	mil.shader = SHADER
	mil.set_shader_parameter("pied", Color("7c7a38"))
	mil.set_shader_parameter("pointe", Color("c79a4a"))
	mil.set_shader_parameter("verte", Color("86903e"))
	mil.set_shader_parameter("souplesse", 0.55)
	add_to_group(TrailDressing.DENSE_GROUP)
	_stalk = mil_mesh()


func _process(_delta: float) -> void:
	if hero == null or not is_visible_in_tree():
		return
	if _tier != Graphics.tier:
		_retune()
	if reach <= 0.0:
		return
	var at := hero.global_position
	grass.set_shader_parameter("heros", at)
	mil.set_shader_parameter("heros", at)
	refresh(Vector2(at.x, at.z), 1)


## Sème jusqu'à [param budget] cases manquantes autour de [param centre], les plus proches d'abord, et
## retire celles qui sont loin.
func refresh(centre: Vector2, budget: int) -> void:
	var here := Vector2i((centre / CELL).floor())
	var span := ceili(reach / CELL)
	var missing: Array[Vector2i] = []
	for j in range(-span, span + 1):
		for i in range(-span, span + 1):
			var key := here + Vector2i(i, j)
			if not cells.has(key) and _away(key, centre) < reach + CELL:
				missing.append(key)
	missing.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _away(a, centre) < _away(b, centre))
	for key in missing.slice(0, budget):
		cells[key] = _sow(key)
	for key: Vector2i in cells.keys():
		_refine(key, centre)
		if _away(key, centre) > reach + CELL * 2.5:
			for node: Node in cells[key]:
				node.queue_free()
			cells.erase(key)


## La finesse des touffes d'une case suit sa distance ; un mètre de jeu évite d'hésiter à la limite.
func _refine(key: Vector2i, centre: Vector2) -> void:
	if _thin == _tuft:
		return
	for node: MultiMeshInstance3D in cells[key]:
		if node.material_override != grass:
			continue
		var thin := node.multimesh.mesh == _thin
		var wanted := _away(key, centre) > (THIN - 1.0 if thin else THIN + 1.0)
		if wanted != thin:
			node.multimesh.mesh = _thin if wanted else _tuft


func _away(key: Vector2i, centre: Vector2) -> float:
	return ((Vector2(key) + Vector2.ONE * 0.5) * CELL).distance_to(centre)


func _retune() -> void:
	_tier = Graphics.tier
	for nodes: Array in cells.values():
		for node: Node in nodes:
			node.queue_free()
	cells.clear()
	var spec: Dictionary = TIERS.get(_tier, {})
	reach = float(spec.get("portee", 0.0))
	density = float(spec.get("densite", 0.0))
	if reach > 0.0:
		_tuft = tuft_mesh(int(spec.brins))
		_thin = tuft_mesh(int(spec.brins_loin)) if spec.has("brins_loin") else _tuft
		grass.set_shader_parameter("portee", reach)
		mil.set_shader_parameter("portee", reach + 6.0)


func _sow(key: Vector2i) -> Array[Node]:
	var tufts: Array[Transform3D] = []
	var stalks: Array[Transform3D] = []
	var corner := Vector2(key) * CELL
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	for i in int(CELL * CELL * density):
		var p := corner + Vector2(rng.randf(), rng.randf()) * CELL
		var luck := rng.randf()
		var turn := rng.randf() * TAU
		var g := ground(p)
		var thick := _clumps.get_noise_2dv(p) * 0.9 + 0.62
		if g.r + g.g * 2.0 + g.b * 1.3 > 0.35 or g.a < 0.72 or thick < luck or _steep(p):
			continue
		if _bare(p): continue
		# Au bord des chemins et des nappes, l'herbe est rase ; au cœur, elle monte à la taille.
		var tall := lerpf(0.2, 1.05, pow(clampf(thick * 0.8 + luck * 0.35 - g.r * 1.6, 0.0, 1.0), 1.35))
		tufts.append(_stand(p, turn, Vector3(1.0, tall, 1.0) * lerpf(0.85, 1.25, luck)))
	var row := ceili(corner.x / MIL_ROW.x)
	while row * MIL_ROW.x < corner.x + CELL:
		var k := ceili(corner.y / MIL_ROW.y)
		while k * MIL_ROW.y < corner.y + CELL:
			var p := Vector2(row * MIL_ROW.x, k * MIL_ROW.y) + Vector2(rng.randf(), rng.randf()) * 0.22
			k += 1
			if posmod(row, MIL_GAP) == 0 or ground(p).g < 0.6 or ground(p).a < 0.8:
				continue
			# Garder les mêmes tirages hors de la zone dégagée.
			var stalk := _stand(p, rng.randf() * TAU, Vector3.ONE * rng.randf_range(0.82, 1.12))
			if not _bare(p): stalks.append(stalk)
		row += 1
	var out: Array[Node] = []
	for lot: Array in [[tufts, _tuft, grass], [stalks, _stalk, mil]]:
		if not (lot[0] as Array).is_empty():
			out.append(_field(lot[0], lot[1], lot[2], corner))
	return out


## Rectangles du lieu laissés nus pour une natte ou un passage, dans le repère X/Z de Godot.
func _bare(p: Vector2) -> bool:
	for area: Dictionary in bare_areas:
		var center: Array = area.get("centre", [])
		var size: Array = area.get("taille", [])
		if center.size()!=2 or size.size()!=2 or float(size[0])<=0. or float(size[1])<=0.: continue
		var local := (p-Vector2(center[0],center[1])).rotated(deg_to_rad(float(area.get("yaw_deg",0.))))
		if absf(local.x)<=float(size[0])*.5 and absf(local.y)<=float(size[1])*.5: return true
	return false


## Usure, champ, sable et lumière du sol en [param p] (carte `sol` du lieu).
func ground(p: Vector2) -> Color:
	var g := (p / (map.half() * 2.0) + Vector2.ONE * 0.5) * float(soil.get_width())
	if g.x < 0.0 or g.y < 0.0 or g.x >= soil.get_width() or g.y >= soil.get_height():
		return Color(1, 0, 0, 0)
	return soil.get_pixelv(Vector2i(g))


func _steep(p: Vector2) -> bool:
	var g := (p + Vector2.ONE * map.half()) / map.step
	return map.normal_at(roundi(g.x), roundi(g.y)).y < 0.9


func _stand(p: Vector2, turn: float, size: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, turn).scaled(size), Vector3(p.x, map.height_at(p) - 0.04, p.y))


func _field(places: Array[Transform3D], mesh: Mesh, material: Material, corner: Vector2) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = places.size()
	for i in places.size():
		multi.set_instance_transform(i, places[i])
	var node := MultiMeshInstance3D.new()
	node.name = "Case_%d_%d" % [int(corner.x), int(corner.y)]
	node.multimesh = multi
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


## Touffe d'un mètre : [param blades] brins courbés vers le dehors, trois triangles chacun.
static func tuft_mesh(blades: int) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	var wide := 0.007 + 0.10 / blades
	for blade in blades:
		var turn := TAU * float(blade) / blades + rng.randf_range(-0.4, 0.4)
		var out := Vector3(sin(turn), 0.0, cos(turn))
		var base := out * rng.randf_range(0.02, 0.26)
		var lean := rng.randf_range(0.14, 0.5)
		_blade(tool, base, base + out * lean + Vector3.UP * rng.randf_range(0.6, 1.0), wide)
	return tool.commit()


## Pied de mil, 2,3 m : une tige, six longues feuilles retombantes et l'épi.
static func mil_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for turn: float in [0.0, PI / 2.0]:
		var side := Vector3(cos(turn), 0, sin(turn))
		for part: Array in [[0.0, 1.95, 0.018, 0.0, 0.75], [1.85, 2.35, 0.045, 0.95, 1.0]]:
			var a := side * float(part[2])
			var low := Vector3.UP * float(part[0])
			var high := Vector3.UP * float(part[1])
			for corner: Array in [[low - a, part[3]], [low + a, part[3]], [high + a, part[4]],
					[low - a, part[3]], [high + a, part[4]], [high - a, part[4]]]:
				tool.set_color(Color(corner[1], 0, 0))
				tool.add_vertex(corner[0])
	for i in 6:
		var turn := i * 2.4
		var out := Vector3(sin(turn), 0, cos(turn))
		var from := Vector3.UP * (0.45 + 0.24 * i)
		_blade(tool, from, from + out * rng.randf_range(0.5, 0.75) + Vector3.UP * 0.12, 0.035, 0.3, 0.35)
	return tool.commit()


static func _blade(tool: SurfaceTool, base: Vector3, tip: Vector3, wide: float, low: float = 0.0, arch: float = 0.0) -> void:
	var along := tip - base
	var side := along.cross(Vector3.UP).normalized() * wide
	var mid := base + along * 0.5 + Vector3.UP * (along.length() * (0.12 + arch))
	var high := 1.0 if low == 0.0 else 0.6
	var half := (low + high) / 2.0
	for corner: Array in [[base - side, low], [base + side, low], [mid + side * 0.8, half],
			[base - side, low], [mid + side * 0.8, half], [mid - side * 0.8, half],
			[mid - side * 0.8, half], [mid + side * 0.8, half], [tip, high]]:
		tool.set_color(Color(corner[1], 0, 0))
		tool.add_vertex(corner[0])
