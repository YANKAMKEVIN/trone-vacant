class_name CliffCrystal
extends Node3D
## Cristal original des falaises : facettes, gangue et lueur lente. Il disparaît une fois pris.
## Maillage construit avant l'entrée dans l'arbre pour les mesures de PropPlacer.

var _place: Place
var _stone: StandardMaterial3D
var _poll: float = 0.0


func _init() -> void:
	_stone = StandardMaterial3D.new()
	_stone.albedo_color = Color("d2e3dd")
	_stone.vertex_color_use_as_albedo = true
	_stone.metallic = 0.0
	_stone.roughness = 0.34
	_stone.clearcoat_enabled = true
	_stone.clearcoat = 0.35
	_stone.clearcoat_roughness = 0.22
	_stone.emission_enabled = true
	_stone.emission = Color("aec6bb")
	_stone.emission_energy_multiplier = 0.08
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_stone)
	for spec: Array in [[Vector3(0, 0.05, 0), 0.065, 0.34, -0.10],
			[Vector3(-0.10, 0.02, 0.04), 0.040, 0.23, 0.28],
			[Vector3(0.095, 0.02, -0.03), 0.035, 0.18, -0.35]]:
		_shard(surface, spec[0], spec[1], spec[2], spec[3])
	var crystal := MeshInstance3D.new()
	crystal.name = "Facettes"
	crystal.mesh = surface.commit()
	add_child(crystal)
	var base := MeshInstance3D.new()
	base.name = "Gangue"
	base.mesh = KitShapes.rock(Vector3.ONE, 681)
	base.scale = Vector3(0.32, 0.11, 0.24)
	base.position.y = 0.04
	var rock := StandardMaterial3D.new()
	rock.albedo_color = Color("6b706c")
	rock.roughness = 0.96
	base.material_override = rock
	add_child(base)


func _ready() -> void:
	var ancestor := get_parent()
	while ancestor != null and not ancestor is Place: ancestor = ancestor.get_parent()
	_place = ancestor as Place
	_sync()


func _process(delta: float) -> void:
	_poll -= delta
	if _poll > 0.0: return
	_poll = 0.1
	_sync()
	if not visible: return
	var reduced := Settings.values.switch("mouvements_reduits")
	var breeze := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.001 * TAU / 5.2)
	_stone.emission_energy_multiplier = 0.08 if reduced else 0.04 + 0.12 * pow(breeze, 3.0)


func _sync() -> void:
	if is_instance_valid(_place):
		visible = not (str(_place.state.flags.get("quete.puits", "")) in ["cristal", "finie"])


static func _shard(surface: SurfaceTool, origin: Vector3, radius: float, tall: float, tilt: float) -> void:
	var turn := Basis(Vector3.FORWARD, tilt)
	var ring := PackedVector3Array()
	for i in 6:
		var angle := TAU * float(i) / 6.0
		ring.append(Vector3(cos(angle) * radius, tall * 0.72, sin(angle) * radius))
	for i in 6:
		var next := (i + 1) % 6
		# Des faces minérales froides et claires, au lieu d'un aplat bleu.
		var tint := Color("d6e7dc").lerp(Color("759b9b"), float(i % 3) / 2.0)
		surface.set_color(tint)
		var a := Vector3(ring[i].x, 0, ring[i].z)
		var b := Vector3(ring[next].x, 0, ring[next].z)
		_tri(surface, origin, turn, a, ring[next], b)
		_tri(surface, origin, turn, a, ring[i], ring[next])
		surface.set_color(tint.lerp(Color("e1f3eb"), 0.45))
		_tri(surface, origin, turn, ring[i], Vector3(0.01, tall, -0.005), ring[next])


static func _tri(surface: SurfaceTool, origin: Vector3, turn: Basis, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := turn * (b - a).cross(c - a).normalized()
	for point: Vector3 in [a, b, c]:
		surface.set_normal(normal)
		surface.add_vertex(origin + turn * point)
