class_name FarMesa
extends RefCounted
## Tables rocheuses du lointain ([FarPlain]) : massifs marqués `mesa` dans `data/lointain/<région>.json`.
## Un éboulis raviné, deux falaises cannelées séparées par une vire, un sommet plat. Bancs de roche peints
## dans les sommets, facettes franches (moins nombreuses sur un téléphone modeste) : un seul maillage pour toutes les tables, un appel de dessin.

const SECTORS := {"haut": 72, "moyen": 48, "bas": 12}
## Profil, du pied au sommet : [rayon, hauteur (parts du massif), cannelures, matière].
## Matière : 0 éboulis herbeux, 1 éboulis nu, 2 à 5 bancs de roche, 6 dessus.
const PROFILE: Array = [
	[1.95, 0.0, 0.05, 0], [1.55, 0.09, 0.07, 0], [1.27, 0.21, 0.075, 1], [1.09, 0.34, 0.06, 1],
	[1.05, 0.47, 0.075, 2], [1.035, 0.50, 0.06, 5], [1.02, 0.60, 0.07, 3], [0.955, 0.615, 0.05, 1],
	[0.93, 0.74, 0.065, 4], [0.925, 0.77, 0.05, 2], [0.905, 0.95, 0.06, 3], [0.87, 1.0, 0.04, 5], [0.45, 1.03, 0.0, 6]]


## Toutes les tables de [param far] en un maillage ; null s'il n'y en a pas.
static func build(far: Dictionary, spec: Dictionary) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var found := false
	for massif: Dictionary in (far.region.get("relief", {}) as Dictionary).get("massifs", []):
		if massif.get("mesa", false):
			_add(tool, far, massif, _tones(spec))
			found = true
	if not found:
		return null
	tool.generate_normals()
	return tool.commit()


static func _tones(spec: Dictionary) -> Array[Color]:
	var grass := Color(str(spec.get("herbe", "#b08a4a")))
	var earth := Color(str(spec.get("terre", "#9a5a38")))
	var rock := Color(str(spec.get("roche", "#8a4a30")))
	return [grass.lerp(earth, 0.35), earth, rock, rock.lightened(0.22), rock.lerp(Color("d9a878"), 0.55), rock.darkened(0.3),
		grass.lerp(earth, 0.15)]


static func _add(tool: SurfaceTool, far: Dictionary, massif: Dictionary, tones: Array[Color]) -> void:
	var sectors := int(SECTORS.get(Graphics.tier, SECTORS.moyen))
	var centre := FarLayout.to_local(far, Vector2(massif.centre[0], massif.centre[1]))
	var seed := hash(str(massif.id)) % 1000
	var rings: Array[PackedVector3Array] = []
	for level: Array in PROFILE:
		var ring := PackedVector3Array()
		for s in sectors:
			var turn := TAU * s / sectors
			var reach := float(massif.rayon) * float(level[0]) * _edge(turn, seed) * (1.0 + float(level[2]) * _flute(turn, seed))
			var at := centre + Vector2.from_angle(turn) * reach
			# Le pied se perd dans la plaine ; plus haut, les bancs ondulent à peine.
			var foot := FarPlain.height(far, at) - 3.0 if is_zero_approx(float(level[1])) else 0.0
			var base := FarPlain.height(far, centre) * 0.6
			var y := foot if is_zero_approx(float(level[1])) else base + float(massif.hauteur) * (float(level[1])
				+ 0.018 * sin(turn * 5.0 + seed + float(level[1]) * 9.0))
			ring.append(Vector3(at.x, y, at.y))
		rings.append(ring)
	for k in rings.size() - 1:
		var tone := tones[int(PROFILE[k + 1][3])]
		for s in sectors:
			var n := (s + 1) % sectors
			var worn := (tone * (0.93 + 0.14 * fposmod(sin(s * 12.9 + k * 4.1 + seed) * 43.7, 1.0))).srgb_to_linear()
			worn.a = 1.0
			tool.set_color(worn)
			for p: Vector3 in [rings[k][s], rings[k + 1][s], rings[k + 1][n], rings[k][s], rings[k + 1][n], rings[k][n]]:
				tool.add_vertex(p)
	tool.set_color(tones[6].srgb_to_linear())
	var top := rings[-1]
	var middle := Vector3(centre.x, top[0].y, centre.y)
	for s in sectors:
		for p: Vector3 in [top[s], middle, top[(s + 1) % sectors]]:
			tool.add_vertex(p)


## Contour d'une table vue du ciel : allongé, échancré, jamais rond.
static func _edge(turn: float, seed: int) -> float:
	return 1.0 + 0.16 * sin(turn * 2.0 + seed) + 0.09 * sin(turn * 3.0 + seed * 1.7) + 0.06 * sin(turn * 5.0 - seed * 0.6)


## Cannelures : piliers et ravines, plus serrés que le contour.
static func _flute(turn: float, seed: int) -> float:
	return absf(sin(turn * 11.0 + seed + 0.8 * sin(turn * 4.0))) * 1.3 - 0.8 + 0.5 * sin(turn * 23.0 + seed * 2.0)
