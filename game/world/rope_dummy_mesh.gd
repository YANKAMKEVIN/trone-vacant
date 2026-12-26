class_name RopeDummyMesh
extends RefCounted
## Mannequin de corde de la Cour d'armes : un poteau tourné dont chaque spire de corde est un vrai
## bourrelet, des bandes de cuir et de toile, deux barres de frappe et une jupe de paille. Une
## surface, un appel de dessin. Réglages : `data/decor/mannequin_corde.json` ([ModeledProp]).

const SIDES: int = 14


static func build(spec: Dictionary, variant: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 311 + variant
	var buf := ShapeBuffer.new()
	var tints: Dictionary = spec.couleurs
	var profile := PackedVector2Array()
	var tones := PackedColorArray()
	var skirt: Dictionary = spec.jupe
	var y := float(skirt.hauteur) * 0.75
	for band: Array in spec.bandes:
		var color := Color(str(tints[band[0]])) * rng.randf_range(0.92, 1.06)
		var step := float(band[1]) / int(band[3])
		var radius := float(band[2])
		for i in int(band[3]):
			# Une spire : creux sombre, flanc, bourrelet, flanc.
			for part: Array in [[0.0, 0.78, 0.42], [0.22, 0.95, 0.85], [0.5, 1.02, 1.0], [0.78, 0.95, 0.85]]:
				profile.append(Vector2(radius * float(part[1]), y + step * float(part[0])))
				tones.append(_shade(color, float(part[2])))
			y += step
	# Dessus : bout de corde bombé.
	for cap: Array in [[0.15, 0.0], [0.09, 0.035], [0.0, 0.045]]:
		profile.append(Vector2(cap[0], y + float(cap[1])))
		tones.append(_shade(Color(str(tints.corde)), 0.8))
	buf.lathe(profile, tones, SIDES, Vector3.ZERO, 0.5)
	_skirt(buf, skirt, Color(str(tints.paille)), rng)
	for bar: Array in spec.barres:
		_bar(buf, bar, Color(str(tints.bois)))
	return buf.mesh()


static func _shade(color: Color, k: float) -> Color:
	return Color(color.r * k, color.g * k, color.b * k)


## Jupe de paille : brins plats effilés, du pied du poteau vers le sol, en deux couches.
static func _skirt(buf: ShapeBuffer, spec: Dictionary, color: Color, rng: RandomNumberGenerator) -> void:
	var count := int(spec.brins)
	for i in count:
		var angle := TAU * i / count + rng.randf_range(-0.05, 0.05)
		var out := Vector3(cos(angle), 0, sin(angle))
		var side := Vector3(-sin(angle), 0, cos(angle))
		var top := out * 0.165 + Vector3.UP * float(spec.hauteur)
		var foot := out * float(spec.rayon) * rng.randf_range(0.82, 1.08) + side * rng.randf_range(-0.03, 0.03)
		var tone := _shade(color, rng.randf_range(0.7, 1.1))
		var dark := _shade(tone, 0.55)
		var normal := (out + Vector3.UP * 0.3).normalized()
		var first := buf.verts.size()
		buf.add(top - side * 0.026, normal, side, dark, Vector2(0, 0))
		buf.add(top + side * 0.026, normal, side, dark, Vector2(0.1, 0))
		buf.add(foot + side * 0.02, normal, side, tone, Vector2(0.1, 0.5))
		buf.add(foot - side * 0.02, normal, side, tone, Vector2(0, 0.5))
		buf.indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])


static func _bar(buf: ShapeBuffer, bar: Array, color: Color) -> void:
	var out := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(float(bar[1])))
	var half := float(bar[2])
	var centre := Vector3.UP * float(bar[0]) + out * float(bar[3])
	var path := PackedVector3Array([centre - out * (half + 0.004), centre - out * half, centre,
		centre + out * half, centre + out * (half + 0.004)])
	buf.tube(path, PackedFloat32Array([0.005, 0.04, 0.046, 0.042, 0.005]), 8, 0.4, color)


static func material(spec: Dictionary, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var paint := SurfaceMaterial.build(spec.matiere, "c9a468")
	# La matière est déroulée sur la forme, pas projetée : la paille suit la corde.
	paint.uv1_triplanar = false
	paint.uv1_world_triplanar = false
	paint.uv1_scale = Vector3.ONE
	paint.albedo_color = Color(1.5, 1.5, 1.6) * tint
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.metallic_specular = 0.1
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	return paint
