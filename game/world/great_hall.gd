class_name GreatHall
extends RefCounted
## Salle haute de l'École des Monts, d'après CH1_ECOLE_JOUR : terrasse de pierre sèche, volée de marches
## inégales entre deux murs d'échiffre, grande salle de terre à soubassement de pierre et chaume épais,
## deux ailes basses, fenêtres à barreaux, porte à deux vantaux, mâts des bannières (l'étoffe est dans
## `hangings`). Bâtie depuis `data/decor/salle_haute.json` (`genre` : `salle_monts`, champ `architecture`
## du lieu), avec les matières et les pièces de [MountainYard]. Décor vu de la cour : aucune collision.
##
## `sortie` : deux poteaux et l'amorce des marches à la brèche du muret, tournées vers le dehors.

## Hauteur et profondeur d'une marche [D].
const STEP := Vector2(0.2, 0.32)


static func build(spec: Dictionary, surfaces: Dictionary, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "SalleHaute"
	parent.add_child(root)
	var m := MountainYard._materials(spec.matieres, surfaces)
	var hall := Node3D.new()
	hall.name = "Salle"
	hall.position = Vector3(spec.position[0], 0, spec.position[1])
	root.add_child(hall)
	_terrace(spec, hall, m)
	var kit := MountainYard._atelier(hall, "Bati", m)
	for wing: Dictionary in spec.corps:
		_body(wing, float(spec.terrasse.haut), kit)
	for pole: Array in spec.mats:
		_pole(pole, float(spec.terrasse.haut), kit)
	kit.finish()
	if spec.has("sortie"):
		_way_out(spec.sortie, spec.teintes_pierre, root, m)
	return root


## Terrasse : remblai, murs de pierre sèche devant et sur les côtés, garde-corps bas, marches.
static func _terrace(spec: Dictionary, root: Node3D, m: Dictionary) -> void:
	var t: Dictionary = spec.terrasse
	var top := float(t.haut)
	var half := float(t.largeur) / 2.0
	var deep := float(t.profondeur)
	var front := float(t.devant)
	var gap := float(spec.marches.largeur) / 2.0 + 0.45
	var kit := MountainYard._atelier(root, "Remblai", m)
	kit.block(Vector3(half * 2.0 - 0.7, top + 4.0, deep - 0.7), Vector3(0, top / 2.0 - 2.0 - 0.04, front - deep / 2.0), "maconnerie")
	kit.block(Vector3(half * 2.0 - 0.3, 0.1, deep - 0.3), Vector3(0, top - 0.02, front - deep / 2.0), "dalles")
	kit.finish()
	var tones: Array = spec.teintes_pierre
	var tall := top + float(t.garde) + 0.9
	for side: int in [-1, 1]:
		var long := half - gap
		_wall(root, "Devant%d" % side, Vector3(long, tall, 0.6), Vector3(side * (gap + long / 2.0), -0.9, front), 0.0, tones, m)
		_wall(root, "Cote%d" % side, Vector3(deep, tall, 0.6), Vector3(side * half, -0.9, front - deep / 2.0), PI / 2.0, tones, m)
	_stairs(spec.marches, top, front, tones, root, m)


static func _wall(root: Node3D, label: String, size: Vector3, at: Vector3, turn: float, tones: Array, m: Dictionary) -> void:
	var wall := MountainYard._add(root, label, DryStone.wall(size, hash(label), tones, 1.4), m.pierre)
	wall.position = at
	wall.rotation.y = turn


## Marches de dalles inégales jusqu'à [param top], entre deux murs dont le faîte descend avec elles.
static func _stairs(s: Dictionary, top: float, front: float, tones: Array, root: Node3D, m: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var buf := ShapeBuffer.new()
	var count := roundi(top / STEP.x)
	var wide := float(s.largeur)
	for i in count:
		var high := STEP.x * (count - i)
		var z := front + STEP.y * (i + 0.5)
		_slabs(buf, wide, high, z, tones, rng)
		for side: int in [-1, 1]:
			# Échiffre : une pierre par marche, posée sur un mur qui descend jusqu'au sol.
			var box := Vector3(0.5, high + 0.42, STEP.y + 0.05)
			var part := KitShapes._block(box, 0.08, 0.02, 0.05, rng.randi(), -box.y / 2.0, 2)
			buf.stone(part, Transform3D(Basis(Vector3.UP, rng.randf_range(-0.06, 0.06)),
				Vector3(side * (wide / 2.0 + 0.24), box.y / 2.0, z)), DryStone._tone(tones, rng))
	MountainYard._add(root, "Marches", buf.mesh(), m.pierre)


## Une marche : trois ou quatre dalles côte à côte, dessus à [param high].
static func _slabs(buf: ShapeBuffer, wide: float, high: float, z: float, tones: Array, rng: RandomNumberGenerator) -> void:
	var x := -wide / 2.0
	while x < wide / 2.0 - 0.05:
		var long := rng.randf_range(0.7, 1.3)
		if wide / 2.0 - x - long < 0.5:
			long = wide / 2.0 - x
		var part := KitShapes._block(Vector3(long - 0.015, 0.34, STEP.y + 0.12), 0.045, 0.01, 0.03, rng.randi(), -INF, 2)
		buf.stone(part, Transform3D(Basis(Vector3.RIGHT, rng.randf_range(-0.02, 0.02)),
			Vector3(x + long / 2.0, high - 0.17 + rng.randf_range(-0.012, 0.012), z)), DryStone._tone(tones, rng))
		x += long


## Un corps de bâtiment : {x, z, largeur, profondeur, hauteur, fenetres, porte [x, l, h], poteaux, toit}.
static func _body(s: Dictionary, floor_y: float, kit: EkondoMesh) -> void:
	var w := float(s.largeur)
	var d := float(s.profondeur)
	var h := float(s.hauteur)
	var at := Vector3(s.x, floor_y, s.z)
	kit.block(Vector3(w + 0.18, 0.62, d + 0.18), at + Vector3(0, 0.27, 0), "maconnerie", Vector3.ZERO, true)
	kit.put(KitShapes.block(Vector3(w, h, d), 0.12, 0.05, 0.04, 7 + int(w * 10.0), -h / 2.0 - 0.3, 6), "terre", at + Vector3(0, h / 2.0, 0))
	var front := at + Vector3(0, 0, d / 2.0)
	for x: float in s.fenetres:
		MountainYard._window(kit, front + Vector3(x, h * 0.6, 0.02), Vector2(0.86, 0.72))
	_door(s.porte, front, kit)
	for x: float in s.get("poteaux", []):
		kit.block(Vector3(0.36, 0.22, 0.36), front + Vector3(x, 0.1, 0.62), "maconnerie", Vector3.ZERO, true)
		kit.frustum(0.1, 0.13, h, front + Vector3(x, h / 2.0, 0.62), "bois_clair")
	if s.has("poteaux"):
		kit.block(Vector3(w + 0.3, 0.2, 0.18), front + Vector3(0, h - 0.04, 0.62), "bois_clair", Vector3.ZERO, true)
	var roof: Dictionary = s.toit
	for layer in int(roof.couches):
		var inset := layer * 0.2
		kit.put(KitShapes.thatch_roof(Vector3(w - inset, float(roof.hauteur), d - inset), float(roof.debord),
			float(roof.retombe), 0.07, 217 + layer + int(w), 18), "chaume", at + Vector3(0, h + layer * 0.09, 0))
	# Faîtière de bois aux bouts relevés, et perches qui tiennent la paille.
	var y := h + float(roof.hauteur) + float(roof.couches) * 0.09 - 0.02
	var ridge := (w - d) / 2.0 + 0.25
	kit.beam(at + Vector3(-ridge, y, 0), at + Vector3(ridge, y, 0), 0.17, "bois_clair")
	for side: int in [-1, 1]:
		kit.beam(at + Vector3(side * (ridge - 0.05), y, 0), at + Vector3(side * (ridge + 0.5), y + 0.3, 0), 0.15, "bois_clair")


## Porte à deux vantaux de planches, dans un cadre de bois, sous un linteau épais.
static func _door(s: Array, front: Vector3, kit: EkondoMesh) -> void:
	var at := front + Vector3(float(s[0]), 0, 0)
	var w := float(s[1])
	var h := float(s[2])
	kit.block(Vector3(w, h, 0.06), at + Vector3(0, h / 2.0, 0.03), "ombre")
	var planks := maxi(4, roundi(w / 0.24))
	for i in planks:
		var x := (float(i) + 0.5) / planks * w - w / 2.0
		kit.block(Vector3(w / planks - 0.02, h - 0.06, 0.06), at + Vector3(x, h / 2.0, 0.07), "bois", Vector3.ZERO, true)
	for y: float in [0.22, 0.78]:
		kit.block(Vector3(w - 0.1, 0.13, 0.05), at + Vector3(0, h * y, 0.12), "bois_clair", Vector3.ZERO, true)
	for side: int in [-1, 1]:
		kit.block(Vector3(0.18, h + 0.1, 0.24), at + Vector3(side * (w / 2.0 + 0.07), h / 2.0, 0.08), "bois_clair", Vector3.ZERO, true)
	kit.block(Vector3(w + 0.7, 0.24, 0.32), at + Vector3(0, h + 0.12, 0.1), "bois_clair", Vector3.ZERO, true)


## Mât de bannière : [x, z, hauteur, largeur de la vergue].
static func _pole(s: Array, floor_y: float, kit: EkondoMesh) -> void:
	var foot := Vector3(s[0], floor_y, s[1])
	var tall := float(s[2])
	kit.block(Vector3(0.45, 0.3, 0.45), foot + Vector3.UP * 0.12, "maconnerie", Vector3.ZERO, true)
	kit.frustum(0.055, 0.09, tall, foot + Vector3.UP * tall / 2.0, "bois_clair")
	var arm := foot + Vector3(0, tall - 0.35, 0.1)
	kit.beam(arm - Vector3(float(s[3]) / 2.0, 0, 0), arm + Vector3(float(s[3]) / 2.0, 0, 0), 0.07, "bois_clair")


static func _way_out(s: Dictionary, tones: Array, root: Node3D, m: Dictionary) -> void:
	var node := Node3D.new()
	node.name = "Sortie"
	node.position = Vector3(s.position[0], 0, s.position[1])
	node.rotation.y = deg_to_rad(float(s.get("tour", 0.0)))
	root.add_child(node)
	var half := float(s.largeur) / 2.0
	var kit := MountainYard._atelier(node, "Poteaux", m)
	for side: int in [-1, 1]:
		var x := side * (half + 0.1)
		kit.block(Vector3(0.62, 0.7, 0.62), Vector3(x, 0.3, 0), "maconnerie", Vector3.ZERO, true)
		kit.frustum(0.12, 0.16, float(s.hauteur), Vector3(x, float(s.hauteur) / 2.0, 0), "bois_clair")
		kit.block(Vector3(0.36, 0.14, 0.36), Vector3(x, float(s.hauteur) + 0.05, 0), "bois_clair", Vector3.ZERO, true)
	kit.beam(Vector3(-half - 0.6, float(s.hauteur) - 0.12, 0), Vector3(half + 0.6, float(s.hauteur) - 0.12, 0), 0.17, "bois")
	kit.finish()
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var buf := ShapeBuffer.new()
	for i in int(s.marches):
		_slabs(buf, half * 2.0 + 0.1 * i, 0.03 - STEP.x * i * 0.8, 0.1 + STEP.y * 1.35 * i, tones, rng)
	MountainYard._add(node, "Marches", buf.mesh(), m.pierre)
