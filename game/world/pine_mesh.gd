class_name PineMesh
extends RefCounted
## Pin des Monts modelé : tronc courbe et noueux, racines, branches, et nappes de feuillage étagées
## faites de rameaux d'aiguilles détourés. Remplace le pin en éclats triangulaires là où un lieu le
## demande (`data/decor/pin_monts.json`, posé par [ModeledProp]) ; un seul appel de dessin par arbre.
##
## Lumière cuite dans les sommets : le cœur et le dessous des nappes sont sombres, le dessus clair ;
## les normales suivent la nappe entière, pas chaque carte, pour un éclairage doux sans éclats.

const SHADER: Shader = preload("res://game/world/pine.gdshader")
## Tour entre deux branches (angle d'or) : jamais deux nappes l'une sur l'autre.
const GOLDEN: float = 2.39996
## Version légère (arbres hors d'atteinte) : part des rameaux gardés et leur agrandissement [D].
const LIGHT_SHARE: float = 0.3
const LIGHT_SCALE: float = 1.7


## Maillage du pin [param spec], forme [param form], silhouette [param variant]. [param light] :
## version simple pour les arbres qu'on n'approche pas.
static func build(spec: Dictionary, form: String, variant: int, light: bool = false) -> ArrayMesh:
	var shape: Dictionary = spec.formes[form]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(form) + variant * 7919
	var buf := ShapeBuffer.new()
	var tile := float(spec.matieres.tuile)
	var trunk := trunk_path(shape, variant, rng)
	if light:
		trunk = _thin(trunk)
	var radii := PackedFloat32Array()
	var foot := float(shape.rayon_tronc[0])
	for i in trunk.size():
		var t := float(i) / (trunk.size() - 1)
		# Pied évasé, puis fût qui s'amincit.
		radii.append(lerpf(foot, float(shape.rayon_tronc[1]), pow(t, 0.85)) + foot * 0.7 * exp(-t * 14.0))
	buf.tube(trunk, radii, 6 if light else 11, tile, Color.WHITE, 0.09, variant)
	if not light:
		_roots(buf, int(spec.racines), foot, tile, rng)
	var foliage: Dictionary = (spec.nappe as Dictionary).merged(shape.get("nappe", {}), true)
	for pad in pads(shape, trunk, rng):
		var start: Vector3 = pad.depart
		var tip: Vector3 = pad.centre
		var branch := EkondoForms.smooth_path(PackedVector3Array([start,
			start.lerp(tip, 0.45) + Vector3.UP * 0.12, start.lerp(tip, 0.8) - Vector3.UP * 0.05, tip]))
		var thick := PackedFloat32Array()
		for i in branch.size():
			thick.append(lerpf(float(pad.bois), 0.018, float(i) / (branch.size() - 1)))
		buf.tube(branch, thick, 4 if light else 6, tile * 0.5, Color(0.82, 0.8, 0.8))
		_pad(buf, foliage, tip, float(pad.rayon), rng, light)
	return buf.mesh()


## Ligne du tronc, lissée ; une silhouette sur deux penche de l'autre côté.
static func trunk_path(shape: Dictionary, variant: int, rng: RandomNumberGenerator) -> PackedVector3Array:
	var points := PackedVector3Array()
	var side := -1.0 if variant % 2 == 1 else 1.0
	for i in (shape.tronc as Array).size():
		var p: Array = shape.tronc[i]
		var jitter := 0.0 if i < 2 else 0.12
		points.append(Vector3(float(p[0]) * side + rng.randf_range(-jitter, jitter), p[1],
			float(p[2]) + rng.randf_range(-jitter, jitter)))
	return EkondoForms.smooth_path(EkondoForms.smooth_path(points))


## Un point du tronc sur trois : assez pour un arbre lointain.
static func _thin(path: PackedVector3Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in range(0, path.size(), 3):
		out.append(path[i])
	out.append(path[path.size() - 1])
	return out


## Nappes : {depart, centre, rayon, bois}, de la plus basse à la cime.
static func pads(shape: Dictionary, trunk: PackedVector3Array, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var count := int(shape.nappes)
	var turn := rng.randf() * TAU
	for i in count:
		var rise := float(i) / (count - 1)
		var at := lerpf(float(shape.depart), 0.97, rise) * (trunk.size() - 1)
		var index := mini(floori(at), trunk.size() - 2)
		var start := trunk[index].lerp(trunk[index + 1], at - index)
		turn += GOLDEN + rng.randf_range(-0.35, 0.35)
		var reach := lerpf(float(shape.portee[0]), float(shape.portee[1]), rise) * rng.randf_range(0.78, 1.15)
		var tip := start + Vector3(cos(turn), 0, sin(turn)) * reach + Vector3.UP * rng.randf_range(0.12, 0.42)
		if i == count - 1:
			tip = trunk[trunk.size() - 1] + Vector3.UP * 0.12
		out.append({"depart": start, "centre": tip, "bois": lerpf(0.095, 0.035, rise),
			"rayon": lerpf(float(shape.rayon[0]), float(shape.rayon[1]), rise) * rng.randf_range(0.85, 1.12)})
	return out


static func _roots(buf: ShapeBuffer, count: int, foot: float, tile: float, rng: RandomNumberGenerator) -> void:
	for i in count:
		var angle := TAU * (i + rng.randf_range(-0.25, 0.25)) / count
		var out := Vector3(cos(angle), 0, sin(angle))
		var bend := out.rotated(Vector3.UP, rng.randf_range(-0.5, 0.5))
		var reach := rng.randf_range(0.55, 1.0)
		var path := EkondoForms.smooth_path(PackedVector3Array([out * foot * 0.5 + Vector3.UP * 0.32,
			out * foot * 1.7 + Vector3.UP * 0.08, out * foot * 2.0 + bend * reach * 0.5 - Vector3.UP * 0.02,
			out * foot * 2.0 + bend * reach - Vector3.UP * 0.22]))
		var radii := PackedFloat32Array()
		for k in path.size():
			radii.append(lerpf(foot * 0.5, 0.03, float(k) / (path.size() - 1)))
		buf.tube(path, radii, 6, tile * 0.6, Color(0.85, 0.84, 0.82))


## Une nappe : rameaux dressés en dôme aplati, et une couche de dessous, sombre et couchée. Clarté réglable :
## `ton_dessous` (couche de dessous, 0.42) et `ton_pied` (pied des rameaux, 0.6).
static func _pad(buf: ShapeBuffer, spec: Dictionary, centre: Vector3, radius: float,
		rng: RandomNumberGenerator, light: bool) -> void:
	var count := int(spec.rameaux)
	var size := float(spec.taille)
	if light:
		count = int(count * LIGHT_SHARE)
		size *= LIGHT_SCALE
	var under := int(count * float(spec.dessous))
	for i in count:
		var angle := i * GOLDEN + rng.randf_range(-0.3, 0.3)
		var u := sqrt((i % (count - under) + 0.5) / (count - under)) if i < count - under else sqrt(rng.randf())
		var out := Vector3(cos(angle), 0, sin(angle))
		var dome := (1.0 - u * u) * float(spec.epaisseur) * radius
		var lift := rng.randf_range(-0.05, 0.06)
		var at := centre + out * u * radius * 0.8 + Vector3.UP * (dome + lift)
		var aim := (out * (0.25 + u * 1.25) + Vector3.UP * (1.05 - u * 0.6)
			+ Vector3(rng.randf_range(-0.3, 0.3), 0, rng.randf_range(-0.3, 0.3))).normalized()
		var tone := lerpf(0.62, 1.0, clampf(dome / (float(spec.epaisseur) * radius) * 0.6 + u * 0.4, 0, 1))
		if i >= count - under:
			at.y = centre.y - rng.randf_range(0.02, 0.1)
			aim = (out + Vector3.UP * rng.randf_range(-0.28, 0.05)).normalized()
			tone = float(spec.get("ton_dessous", 0.42))
		tone *= rng.randf_range(0.85, 1.12)
		# Pointes au soleil un peu plus jaunes, dessous plus froid.
		var color := Color(tone * lerpf(0.92, 1.06, tone), tone, tone * lerpf(1.12, 0.92, tone), 0.0)
		_sprig(buf, at, aim, (out * u * 0.9 + Vector3.UP).normalized(), size * rng.randf_range(0.8, 1.2),
			color, rng.randf() * PI, float(spec.get("ton_pied", 0.6)))


## Rameau : deux cartes croisées autour de [param aim], quatre triangles.
static func _sprig(buf: ShapeBuffer, at: Vector3, aim: Vector3, normal: Vector3, size: float,
		color: Color, spin: float, foot: float) -> void:
	var side := aim.cross(Vector3.UP if absf(aim.y) < 0.95 else Vector3.RIGHT).normalized().rotated(aim, spin)
	var base := at - aim * size * 0.12
	var dark := Color(color.r * foot, color.g * (foot + 0.02), color.b * (foot + 0.06), 0.0)
	for k in 2:
		var half := side.rotated(aim, k * PI / 2.0) * size * 0.5
		var first := buf.verts.size()
		buf.add(base - half, normal, half.normalized(), dark, Vector2(0, 1))
		buf.add(base + half, normal, half.normalized(), dark, Vector2(1, 1))
		buf.add(base + half + aim * size, normal, half.normalized(), color, Vector2(1, 0))
		buf.add(base - half + aim * size, normal, half.normalized(), color, Vector2(0, 0))
		buf.indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])


## Matière partagée par tous les pins d'une même description, teintée de [param tint] (la nuit).
static func material(spec: Dictionary, tint: Color = Color.WHITE) -> ShaderMaterial:
	var m: Dictionary = spec.matieres
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	for key: String in ["ecorce", "relief", "aiguilles"]:
		paint.set_shader_parameter(key, load(str(m[key])))
	paint.set_shader_parameter("teinte_bois", Color(str(m.teinte_bois)) * tint)
	paint.set_shader_parameter("teinte_aiguilles", Color(str(m.teinte_aiguilles)) * tint)
	paint.set_shader_parameter("eclat", float(m.eclat))
	paint.set_shader_parameter("vent", 0.0 if Settings.values.switch("mouvements_reduits") else 1.0)
	return paint
