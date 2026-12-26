class_name MountainYard
extends RefCounted
## Cour d'armes de l'École des Monts, d'après CH1_COUR_ARMES_MATIN : aire de sable ratissé bordée de
## pierres, muret de pierre sèche, dojo à véranda et resserre au chaume, portail de bois à l'est,
## râteliers de lances, tonneaux. Tout est bâti ici depuis `data/decor/cour_monts.json` (`genre` :
## `cour_monts`, champ `architecture` du lieu) ; les mannequins sont des `props` ([ModeledProp]),
## les pins et la brume du dehors viennent de `dehors` ([PlaceOutside]).
##
## Volumes regroupés par matière ([EkondoMesh]) : un appel de dessin par matière et par ouvrage.

const SAND: Shader = preload("res://game/world/raked_sand.gdshader")
## Pas entre deux barreaux d'une fenêtre [D].
const BAR_STEP: float = 0.13


static func build(spec: Dictionary, surfaces: Dictionary, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "CourMonts"
	parent.add_child(root)
	var m := _materials(spec.matieres, surfaces)
	_sand(spec.aire, root, m, surfaces)
	for wall: Dictionary in spec.murets:
		_wall(wall, spec, root, m)
	for house: Dictionary in spec.maisons:
		_house(house, root, m)
	_gate(spec.portail, root, m)
	var kit := _atelier(root, "Accessoires", m)
	for rack: Array in spec.rateliers:
		_rack(rack, kit)
	for barrel: Array in spec.tonneaux:
		_barrel(barrel, kit)
	for plank: Array in spec.planches:
		kit.block(Vector3(plank[3], 0.05, 0.2), Vector3(plank[0], 0.04 + float(plank[4]), plank[1]), "bois",
			Vector3(0, deg_to_rad(float(plank[2])), 0), true)
	kit.finish()
	var stones := _add(root, "Pierres", DryStone.loose(spec.pierres, 91, spec.teintes_pierre), m.pierre)
	stones.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


static func _materials(specs: Dictionary, surfaces: Dictionary) -> Dictionary:
	var out := {}
	for key: String in specs:
		var entry: Dictionary = specs[key]
		var paint := SurfaceMaterial.build(surfaces.get(str(entry.get("surface", "")), {}), str(entry.couleur),
			float(entry.get("metal", 0.0)), float(entry.get("rugosite", 0.95)))
		# `clarte` : une peinture trop sombre (le bois) remonte au-dessus de sa propre valeur.
		var light := float(entry.get("clarte", 1.0))
		paint.albedo_color = Color(str(entry.couleur)) * light
		paint.albedo_color.a = 1.0
		paint.vertex_color_use_as_albedo = true
		paint.vertex_color_is_srgb = true
		paint.metallic_specular = float(entry.get("reflet", 0.12))
		out[key] = paint
	return out


static func _atelier(parent: Node3D, label: String, m: Dictionary) -> EkondoMesh:
	var node := Node3D.new()
	node.name = label
	parent.add_child(node)
	var kit := EkondoMesh.new(node, m)
	kit.painted = true
	return kit


static func _add(root: Node3D, label: String, mesh: Mesh, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	root.add_child(node)
	return node


static func _sand(s: Dictionary, root: Node3D, m: Dictionary, surfaces: Dictionary) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = float(s.rayon)
	disc.bottom_radius = float(s.rayon)
	disc.height = 0.03
	disc.radial_segments = 64
	disc.rings = 1
	disc.cap_bottom = false
	var paint := ShaderMaterial.new()
	paint.shader = SAND
	paint.set_shader_parameter("grain", load(str(surfaces.floor.albedo)))
	paint.set_shader_parameter("couleur", Color(str(s.couleur)))
	paint.set_shader_parameter("creux", Color(str(s.creux)))
	paint.set_shader_parameter("pas", float(s.pas))
	paint.set_shader_parameter("relief", float(s.relief))
	var sand := _add(root, "SableRatisse", disc, paint)
	sand.position.y = 0.0
	sand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b: Array = s.bordure
	_add(root, "Bordure", DryStone.ring(float(s.rayon) + float(b[3]) * 0.4, int(b[0]),
		Vector3(b[1], b[2], b[3]), 57, s.teintes), m.pierre)


## Un pan : de [x, z] à [x, z], avec une seule collision, pleine et droite.
static func _wall(s: Dictionary, spec: Dictionary, root: Node3D, m: Dictionary) -> void:
	var from := Vector2(s.de[0], s.de[1])
	var to := Vector2(s.a[0], s.a[1])
	var size := Vector3(from.distance_to(to), float(s.get("hauteur", spec.muret.hauteur)), float(spec.muret.epaisseur))
	var body := StaticBody3D.new()
	body.name = str(s.id)
	body.position = Vector3((from.x + to.x) / 2.0, 0, (from.y + to.y) / 2.0)
	body.rotation.y = -(to - from).angle()
	root.add_child(body)
	_add(body, "Pierres", DryStone.wall(size, hash(str(s.id)), spec.teintes_pierre), m.pierre)
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	(collider.shape as BoxShape3D).size = size
	collider.position.y = size.y / 2.0
	body.add_child(collider)


## Maison de terre au soubassement de pierre et au chaume en croupe ; façade vers +z avant son tour.
static func _house(s: Dictionary, root: Node3D, m: Dictionary) -> void:
	var kit := _atelier(root, str(s.id), m)
	kit.root.position = Vector3(s.position[0], 0, s.position[1])
	kit.root.rotation.y = deg_to_rad(float(s.tour))
	var w := float(s.largeur)
	var d := float(s.profondeur)
	var h := float(s.hauteur)
	var porch := float(s.get("veranda", 0.0))
	var floor_y := float(s.get("seuil", 0.3))
	var back := -porch / 2.0
	var front := back + d / 2.0
	# Le soubassement descend sous le sol : la lèvre du terrain baisse derrière le muret.
	kit.block(Vector3(w + 0.16, 1.05 + 1.4, d + 0.16), Vector3(0, 1.05 / 2.0 - 0.7, back), "maconnerie", Vector3.ZERO, true)
	kit.put(KitShapes.block(Vector3(w, h, d), 0.1, 0.03, 0.03, 5, -h / 2.0 - 0.4, 5), "terre", Vector3(0, h / 2.0, back))
	kit.solid(Vector3(w, h, d + porch), Vector3(0, h / 2.0, 0), "Corps")
	for x: float in s.fenetres:
		_window(kit, Vector3(x, h * 0.6, front), Vector2(0.86, 0.78))
	var door := float(s.porte)
	kit.block(Vector3(1.05, 1.95, 0.1), Vector3(door, floor_y + 0.97, front + 0.03), "bois", Vector3.ZERO, true)
	for x: float in [door - 0.58, door + 0.58]:
		kit.block(Vector3(0.14, 2.05, 0.18), Vector3(x, floor_y + 1.02, front + 0.05), "bois_clair", Vector3.ZERO, true)
	kit.block(Vector3(1.5, 0.16, 0.22), Vector3(door, floor_y + 2.08, front + 0.05), "bois_clair", Vector3.ZERO, true)
	if porch > 0.0:
		_porch(kit, w, h, front, porch, floor_y)
	var roof: Dictionary = s.toit
	for layer in int(roof.couches):
		var inset := layer * 0.16
		kit.put(KitShapes.thatch_roof(Vector3(w - inset, float(roof.hauteur), d + porch - inset), float(roof.debord),
			float(roof.retombe), 0.05, 117 + layer, 16), "chaume", Vector3(0, h + layer * 0.07, 0))
	# Faîtière et perches qui tiennent la paille.
	var ridge := w / 2.0 - (d + porch) / 2.0 + 0.5
	kit.beam(Vector3(-ridge, h + float(roof.hauteur) + 0.16, 0), Vector3(ridge, h + float(roof.hauteur) + 0.16, 0), 0.15, "bois_clair")
	kit.finish()


static func _porch(kit: EkondoMesh, w: float, h: float, front: float, porch: float, floor_y: float) -> void:
	kit.block(Vector3(w, floor_y, porch), Vector3(0, floor_y / 2.0, front + porch / 2.0), "bois_clair", Vector3.ZERO, true)
	kit.block(Vector3(1.8, floor_y * 0.5, 0.45), Vector3(0, floor_y * 0.25, front + porch + 0.2), "pierre", Vector3.ZERO, true)
	var edge := front + porch - 0.16
	var count := maxi(2, roundi(w / 2.1))
	for i in count + 1:
		var x := lerpf(-w / 2.0 + 0.16, w / 2.0 - 0.16, float(i) / count)
		kit.block(Vector3(0.4, 0.26, 0.4), Vector3(x, floor_y + 0.06, edge), "pierre", Vector3.ZERO, true)
		kit.frustum(0.105, 0.14, h - floor_y, Vector3(x, (h + floor_y) / 2.0, edge), "bois_clair")
	kit.block(Vector3(w + 0.3, 0.2, 0.18), Vector3(0, h - 0.02, edge), "bois_clair", Vector3.ZERO, true)


static func _window(kit: EkondoMesh, at: Vector3, size: Vector2) -> void:
	kit.block(Vector3(size.x, size.y, 0.05), at + Vector3(0, 0, 0.03), "ombre")
	for side: int in [-1, 1]:
		kit.block(Vector3(0.1, size.y + 0.24, 0.14), at + Vector3(side * size.x / 2.0, 0, 0.06), "bois_clair", Vector3.ZERO, true)
		kit.block(Vector3(size.x + 0.3, 0.11, 0.15), at + Vector3(0, side * size.y / 2.0, 0.06), "bois_clair", Vector3.ZERO, true)
	for i in int(size.x / BAR_STEP):
		kit.block(Vector3(0.035, size.y, 0.035), at + Vector3(-size.x / 2.0 + BAR_STEP * (i + 0.6), 0, 0.08), "bois_clair")


## Portail de bois, ouvert vers l'est : deux poteaux, un linteau courbe, deux vantaux repliés.
static func _gate(s: Dictionary, root: Node3D, m: Dictionary) -> void:
	var kit := _atelier(root, "Portail", m)
	kit.root.position = Vector3(s.position[0], 0, s.position[1])
	kit.root.rotation.y = deg_to_rad(float(s.tour))
	var half := float(s.passage) / 2.0
	var h := float(s.hauteur)
	for side: int in [-1, 1]:
		var x := side * (half + 0.17)
		kit.frustum(0.15, 0.19, h, Vector3(x, h / 2.0, 0), "bois_clair")
		kit.block(Vector3(0.6, 0.4, 0.6), Vector3(x, 0.18, 0), "pierre", Vector3.ZERO, true)
		kit.solid(Vector3(0.36, h, 0.5), Vector3(x, h / 2.0, 0), "Poteau%d" % side)
		# Vantail replié vers le dehors, planches et deux traverses.
		var leaf := Vector3(side * (half + 0.06), 0, -0.7)
		kit.block(Vector3(0.07, 1.75, 1.05), leaf + Vector3.UP * 1.0, "bois", Vector3.ZERO, true)
		for y: float in [0.5, 1.5]:
			kit.block(Vector3(0.05, 0.12, 1.0), leaf + Vector3(-side * 0.05, y, 0), "bois_clair", Vector3.ZERO, true)
	var reach := half + 0.75
	var lintel := EkondoForms.smooth_path(PackedVector3Array([Vector3(-reach, h + 0.2, 0), Vector3(-half * 0.5, h + 0.06, 0),
		Vector3(half * 0.5, h + 0.06, 0), Vector3(reach, h + 0.2, 0)]))
	kit.put(EkondoForms.tube(lintel, 0.14, 0.14, 10, true), "bois_clair", Vector3.ZERO)
	kit.block(Vector3(reach * 2.0 - 0.5, 0.14, 0.12), Vector3(0, h - 0.36, 0), "bois_clair", Vector3.ZERO, true)
	kit.finish()


## Râtelier de lances debout : [x, z, tour (°), longueur].
static func _rack(s: Array, kit: EkondoMesh) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(float(s[2])))
	var at := Vector3(s[0], 0, s[1])
	var long := float(s[3])
	for side: int in [-1, 1]:
		kit.beam(at + turn * Vector3(side * long / 2.0, 0, 0), at + turn * Vector3(side * long / 2.0, 1.35, 0), 0.13, "bois_clair")
	for y: float in [0.45, 1.15]:
		kit.beam(at + turn * Vector3(-long / 2.0 - 0.12, y, 0), at + turn * Vector3(long / 2.0 + 0.12, y, 0), 0.085, "bois_clair")
	kit.solid(Vector3(absf((turn * Vector3(long, 0, 0.3)).x) + 0.1, 1.3, absf((turn * Vector3(long, 0, 0.3)).z) + 0.1),
		at + Vector3.UP * 0.65, "Ratelier")
	var count := int(long / 0.3)
	for i in count:
		var x := lerpf(-long / 2.0 + 0.2, long / 2.0 - 0.2, float(i) / (count - 1))
		var lean := 0.03 * sin(i * 2.4)
		var foot := at + turn * Vector3(x, 0.02, 0.1)
		var neck := at + turn * Vector3(x + lean, 1.62 + 0.09 * sin(i * 1.7), 0.02)
		kit.beam(foot, neck, 0.035, "bois")
		kit.frustum(0.035, 0.05, 0.14, neck - Vector3.UP * 0.1, "gland")
		kit.frustum(0.0, 0.045, 0.26, neck + Vector3.UP * 0.13, "acier")


## Tonneau cerclé : [x, z, rayon, hauteur].
static func _barrel(s: Array, kit: EkondoMesh) -> void:
	var at := Vector3(s[0], 0, s[1])
	var r := float(s[2])
	var h := float(s[3])
	kit.frustum(r, r * 0.84, h / 2.0, at + Vector3.UP * h * 0.25, "bois_clair")
	kit.frustum(r * 0.84, r, h / 2.0, at + Vector3.UP * h * 0.75, "bois_clair")
	kit.cylinder(r * 0.74, 0.02, at + Vector3.UP * (h + 0.005), "ombre")
	for y: float in [0.2, 0.8]:
		kit.ring(r * lerpf(0.88, 1.03, 1.0 - absf(y - 0.5) * 2.0), 0.035, at + Vector3.UP * h * y, "acier")
