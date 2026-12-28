class_name PalaceWork
extends RefCounted
## Charpentes et galeries du palais d'Ekondo, d'après PROLOGUE_COUR_FETE et PROLOGUE_APPARTEMENTS_FETE :
## galeries à deux étages (poteaux, balustrade, avant-toit de tuiles, fenêtres, lanternes), auvents, corniche du
## faîte des murs, poutres de plafond, lampes de chevet. Bâti depuis `data/decor/<fichier>.json` (`genre` : `palais`,
## champ `architecture` du lieu), regroupé par matière ([EkondoMesh]) : un appel de dessin par matière et par ouvrage.
##
## `lanternes` du lieu (0 à 1) : force des lanternes et des fenêtres ; un éclairage du lieu (`eclairages`) les éteint.
## Collisions : les poteaux seuls, au bord de la cour. Le reste est au-dessus des têtes.

## Entraxe des consoles sous le balcon et des côtes de tuiles, en mètres [D].
const JOIST: float = 0.8
const RIB: float = 0.42


static func build(spec: Dictionary, surfaces: Dictionary, parent: Node3D, glow: float) -> Node3D:
	var root := Node3D.new()
	root.name = "Palais"
	parent.add_child(root)
	var m := MountainYard._materials(spec.matieres, surfaces.merged(spec.get("surfaces", {})))
	for key: String in ["lanterne", "fenetre"]:
		if m.has(key):
			_light_up(m[key], float(spec.matieres[key].get("emission", 1.0)) * glow)
	if m.has("lanterne") and bool(spec.matieres.lanterne.get("papier", false)):
		(m.lanterne as StandardMaterial3D).emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		(m.lanterne as StandardMaterial3D).emission_texture = _paper()
	for gallery: Dictionary in spec.get("galeries", []):
		_gallery(gallery, root, m, glow > 0.0)
	if spec.has("corniche"):
		_cornice(spec.corniche, root, m)
	if spec.has("poutres"):
		_beams(spec.poutres, root, m)
	if spec.has("lampes"):
		var kit := MountainYard._atelier(root, "Lampes", m)
		for lamp: Array in spec.lampes:
			_lamp(kit, Vector3(lamp[0], lamp[1], lamp[2]))
		_finish(kit)
	return root


## Une matière qui brille d'elle-même ; éteinte, elle garde sa couleur peinte.
static func _light_up(paint: StandardMaterial3D, force: float) -> void:
	paint.emission_enabled = force > 0.0
	paint.emission = paint.albedo_color
	paint.emission_energy_multiplier = force


## Papier huilé d'une lanterne : le ventre brûle, les pôles rougissent, les cerceaux restent sombres.
static func _paper() -> GradientTexture2D:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 0.29, 0.31, 0.34, 0.48, 0.5, 0.53, 0.66, 0.69, 0.71, 0.82, 1.0])
	var tones: Array[float] = [0.12, 0.3, 0.62, 0.3, 0.72, 1.0, 0.42, 1.0, 0.72, 0.3, 0.6, 0.28, 0.1]
	var colors := PackedColorArray()
	for tone in tones:
		colors.append(Color(tone, tone * lerpf(0.45, 1.0, tone), tone * lerpf(0.2, 1.0, tone)))
	fade.colors = colors
	var paper := GradientTexture2D.new()
	paper.gradient = fade
	paper.width = 4
	paper.height = 64
	paper.fill_to = Vector2(0, 1)
	return paper


## Les volumes lumineux ne font pas d'ombre : la leur tomberait sur le mur qu'ils éclairent.
static func _finish(kit: EkondoMesh) -> void:
	kit.finish()
	for node in kit.root.get_children():
		if node is MeshInstance3D and str(node.name) in ["lanterne", "fenetre"]:
			(node as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Une galerie contre un mur : `position` [x, z] au pied du mur, `tour` (°, 0 : la façade regarde +z), `longueur`,
## `profondeur`, `travees`, `etages` [plancher du balcon, haut des poteaux], `toit` [haut au mur, débord].
## `auvent` : le toit seul, sur consoles, sans poteau ni balcon.
## [param lit] : les lanternes de la fête sont tendues ; les autres soirs, leurs cordes sont décrochées.
static func _gallery(s: Dictionary, root: Node3D, m: Dictionary, lit: bool) -> void:
	var kit := MountainYard._atelier(root, str(s.id), m)
	kit.root.position = Vector3(s.position[0], 0, s.position[1])
	kit.root.rotation.y = deg_to_rad(float(s.tour))
	var long := float(s.longueur)
	var deep := float(s.profondeur)
	var bays := int(s.travees)
	var tops: Array = s.etages
	var low := float(tops[0])
	var high := float(tops[1])
	var hung := bool(s.get("auvent", false))
	for i in bays + 1:
		var x := lerpf(-long / 2.0 + 0.2, long / 2.0 - 0.2, float(i) / bays)
		if hung:
			kit.beam(Vector3(x, high - 0.9, 0.05), Vector3(x, high, deep), 0.13, "bois")
		else:
			_post(kit, x, deep, low, high)
	kit.block(Vector3(long + 0.3, 0.26, 0.24), Vector3(0, high, deep), "bois_clair", Vector3.ZERO, true)
	_roof(kit, long, deep, high, s.toit)
	if hung:
		_finish(kit)
		return
	kit.block(Vector3(long + 0.1, 0.24, 0.22), Vector3(0, low - 0.14, deep), "bois_clair", Vector3.ZERO, true)
	kit.block(Vector3(long, 0.12, deep + 0.2), Vector3(0, low + 0.04, deep / 2.0 + 0.1), "bois")
	for i in int(long / JOIST):
		kit.block(Vector3(0.12, 0.16, 0.5), Vector3((i + 0.5) * JOIST - long / 2.0, low - 0.1, deep + 0.15), "bois")
	_rail(kit, long, low + 0.1, deep)
	for i in bays:
		var x := lerpf(-long / 2.0 + 0.2, long / 2.0 - 0.2, (i + 0.5) / bays)
		_opening(kit, Vector3(x, low + 1.15, 0.0), Vector2(0.95, 1.35))
		if i % 2 == 0:
			_opening(kit, Vector3(x, low * 0.52, 0.0), Vector2(0.85, 1.1))
		if lit:
			var half := (long - 0.4) / bays / 2.0
			_garland(kit, Vector3(x, low - 0.36, deep + 0.3), half, 3)
			_garland(kit, Vector3(x, high - 0.22, deep + 0.2), half, 2)
	_finish(kit)


static func _post(kit: EkondoMesh, x: float, z: float, low: float, high: float) -> void:
	kit.block(Vector3(0.46, 0.5, 0.46), Vector3(x, 0.25, z), "pierre", Vector3.ZERO, true)
	kit.block(Vector3(0.26, low, 0.26), Vector3(x, low / 2.0, z), "bois_clair", Vector3.ZERO, true)
	kit.block(Vector3(0.2, high - low, 0.2), Vector3(x, (low + high) / 2.0, z), "bois_clair", Vector3.ZERO, true)
	for y: float in [0.62, low - 0.62, high - 0.4]:
		kit.block(Vector3(0.34, 0.1, 0.34), Vector3(x, y, z), "bronze", Vector3.ZERO, true)
	for top: float in [low - 0.2, high - 0.08]:
		for side: int in [-1, 1]:
			kit.beam(Vector3(x, top - 0.6, z), Vector3(x + side * 0.6, top, z), 0.1, "bois")
	kit.solid(Vector3(0.36, high, 0.36), Vector3(x, high / 2.0, z), "Poteau")


## Garde-corps à croisillons.
static func _rail(kit: EkondoMesh, long: float, floor_y: float, z: float) -> void:
	for y: float in [0.14, 0.86]:
		kit.block(Vector3(long, 0.09, 0.1), Vector3(0, floor_y + y, z), "bois_clair", Vector3.ZERO, true)
	var count := int(long / 0.55)
	for i in count:
		var x := (i + 0.5) / count * long - long / 2.0
		for side: int in [-1, 1]:
			kit.beam(Vector3(x - side * 0.26, floor_y + 0.18, z), Vector3(x + side * 0.26, floor_y + 0.82, z), 0.045, "bois")


## Pan de toit incliné : planches, côtes de tuiles, rive de bois au bord.
static func _roof(kit: EkondoMesh, long: float, deep: float, high: float, roof: Array) -> void:
	var wall := Vector3(0, float(roof[0]), 0.0)
	var edge := Vector3(0, high + 0.12, deep + float(roof[1]))
	var fall := (edge - wall).angle_to(Vector3.BACK)
	kit.block(Vector3(long + 0.6, 0.12, wall.distance_to(edge)), (wall + edge) / 2.0, "tuile", Vector3(fall, 0, 0))
	var up := Vector3(0, 0.08, 0)
	var count := int((long + 0.5) / RIB)
	for i in count + 1:
		var side := Vector3((float(i) / count - 0.5) * (long + 0.5), 0, 0)
		kit.beam(wall + side + up, edge + side + up, 0.13, "tuile")
	kit.block(Vector3(long + 0.7, 0.16, 0.1), edge + Vector3(0, -0.02, 0.03), "bois_clair", Vector3.ZERO, true)


## Fenêtre à croisillons, éclairée du dedans.
static func _opening(kit: EkondoMesh, at: Vector3, size: Vector2) -> void:
	kit.block(Vector3(size.x, size.y, 0.05), at + Vector3(0, 0, 0.03), "fenetre")
	for side: int in [-1, 1]:
		kit.block(Vector3(0.13, size.y + 0.26, 0.16), at + Vector3(side * size.x / 2.0, 0, 0.07), "bois_clair", Vector3.ZERO, true)
		kit.block(Vector3(size.x + 0.4, 0.14, 0.18), at + Vector3(0, side * size.y / 2.0, 0.07), "bois_clair", Vector3.ZERO, true)
	for i in 3:
		kit.block(Vector3(0.045, size.y, 0.04), at + Vector3((i - 1) * size.x * 0.25, 0, 0.08), "bois")
		kit.block(Vector3(size.x, 0.045, 0.04), at + Vector3(0, (i - 1) * size.y * 0.25, 0.08), "bois")


## Corde tendue entre deux poteaux, qui ploie, et ses [param count] lanternes.
static func _garland(kit: EkondoMesh, at: Vector3, half: float, count: int) -> void:
	var sag := func(x: float) -> Vector3: return at + Vector3(x * half, -0.2 * (1.0 - x * x), 0)
	for i in 6:
		kit.beam(sag.call(i / 3.0 - 1.0), sag.call((i + 1) / 3.0 - 1.0), 0.03, "bois_clair")
	for i in count:
		_lantern(kit, sag.call((i + 0.5) / count * 2.0 - 1.0), 0.21)


## Lanterne de papier huilé pendue à [param at] (son attache).
static func _lantern(kit: EkondoMesh, at: Vector3, radius: float) -> void:
	var ball := SphereMesh.new()
	ball.radius = radius
	ball.height = radius * 2.3
	ball.radial_segments = 10
	ball.rings = 5
	kit.put(ball, "lanterne", at - Vector3(0, radius * 1.45, 0))
	for y: float in [0.3, 2.55]:
		kit.block(Vector3(radius, 0.05, radius), at - Vector3(0, radius * y, 0), "bois")
	kit.block(Vector3(0.02, radius * 0.4, 0.02), at - Vector3(0, radius * 0.15, 0), "bois")


## Lampe à huile posée en [param at] : socle, verre clair, anse.
static func _lamp(kit: EkondoMesh, at: Vector3) -> void:
	kit.frustum(0.05, 0.085, 0.07, at + Vector3(0, 0.035, 0), "bronze")
	var glass := SphereMesh.new()
	glass.radius = 0.075
	glass.height = 0.2
	glass.radial_segments = 12
	glass.rings = 6
	kit.put(glass, "lanterne", at + Vector3(0, 0.16, 0))
	kit.frustum(0.03, 0.055, 0.05, at + Vector3(0, 0.27, 0), "bronze")
	kit.ring(0.06, 0.012, at + Vector3(0, 0.33, 0), "bronze", Vector3(PI / 2.0, 0, 0))


## Corniche du faîte : bandeau de bois, abouts de solives, couvertine de tuiles. `murs` : [[x, z, tour, longueur], …].
static func _cornice(s: Dictionary, root: Node3D, m: Dictionary) -> void:
	var kit := MountainYard._atelier(root, "Corniche", m)
	var y := float(s.hauteur)
	for wall: Array in s.murs:
		var turn := Vector3(0, deg_to_rad(float(wall[2])), 0)
		var basis := Basis.from_euler(turn)
		var at := Vector3(wall[0], y, wall[1])
		var long := float(wall[3])
		kit.block(Vector3(long, 0.34, 0.3), at + basis * Vector3(0, -0.3, 0.12), "bois_clair", turn)
		kit.block(Vector3(long + 0.5, 0.22, 1.1), at + basis * Vector3(0, 0.08, 0.0), "tuile", turn)
		for i in int(long / 1.2):
			var x := (i + 0.5) * 1.2 - long / 2.0
			kit.block(Vector3(0.18, 0.2, 0.62), at + basis * Vector3(x, -0.08, 0.3), "bois", turn)
	_finish(kit)


## Plafond d'une chambre : solives en travers et deux maîtresses poutres. {hauteur, largeur, profondeur, nombre}.
static func _beams(s: Dictionary, root: Node3D, m: Dictionary) -> void:
	var kit := MountainYard._atelier(root, "Poutres", m)
	var y := float(s.hauteur)
	var wide := float(s.largeur)
	var deep := float(s.profondeur)
	for i in int(s.nombre):
		var z := ((i + 0.5) / float(s.nombre) - 0.5) * deep
		kit.block(Vector3(wide, 0.26, 0.24), Vector3(0, y - 0.13, z), "bois", Vector3.ZERO, true)
	for side: int in [-1, 1]:
		kit.block(Vector3(0.3, 0.34, deep), Vector3(side * (wide / 2.0 - 0.16), y - 0.38, 0), "bois_clair", Vector3.ZERO, true)
	for side: int in [-1, 1]:
		kit.block(Vector3(wide, 0.34, 0.28), Vector3(0, y - 0.38, side * (deep / 2.0 - 0.15)), "bois_clair", Vector3.ZERO, true)
	_finish(kit)
