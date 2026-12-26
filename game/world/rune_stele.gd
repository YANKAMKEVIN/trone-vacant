class_name RuneStele
extends RefCounted
## Stèle gravée modelée (`genre` « stele », [ModeledProp]) : une dalle de roche au faîte cassé, amincie
## vers le haut, et des signes creusés sur ses deux grandes faces, un filet de lumière au fond.
## Trois matières : roche, creux sombre, lueur (trois appels de dessin). `gravure` : le creux prend la lumière
## comme une entaille en V (un bord dans l'ombre, l'autre éclairé) au lieu d'un aplat posé.

## Les gravures se posent juste devant le grain de la roche [D].
const LIFT: float = 0.02


static func build(spec: Dictionary) -> ArrayMesh:
	var size := Vector3(spec.taille[0], spec.taille[1], spec.taille[2])
	var taper := float(spec.retrait)
	var slab := ShapeBuffer.new()
	slab.stone(KitShapes._block(Vector3(size.x, size.y + 0.4, size.z), 0.13, 0.0, 0.05, 5, -INF, 9),
		Transform3D(Basis(), Vector3(0, size.y / 2.0 - 0.2, 0)), Color.WHITE)
	for i in slab.verts.size():
		var p := slab.verts[i]
		var rise := clampf(p.y / size.y, 0.0, 1.0)
		var thin := 1.0 - taper * rise
		# Faîte cassé en biais, pied assombri par la terre.
		var y := p.y - (0.22 * (p.x / size.x + 0.5) + 0.05 * sin(p.x * 9.0)) * smoothstep(0.86, 1.0, rise)
		slab.verts[i] = Vector3(p.x * thin, y, p.z * thin)
		slab.colors[i] = Color.WHITE * lerpf(0.6, 1.0, smoothstep(0.0, 0.14, rise))
	var groove := ShapeBuffer.new()
	var glow := ShapeBuffer.new()
	for sign: Array in spec.signes:
		for line in strokes(str(sign[0]), float(sign[2]), float(sign[3])):
			for face: float in [1.0, -1.0]:
				if bool(spec.get("gravure", false)):
					_notch(groove, line, float(sign[1]), float(spec.trait[0]), size, taper, face)
				else:
					_stroke(groove, line, float(sign[1]), float(spec.trait[0]), size, taper, face, LIFT)
				_stroke(glow, line, float(sign[1]), float(spec.trait[1]), size, taper, face, LIFT * 1.6)
	var out := slab.mesh()
	for part: ShapeBuffer in [groove, glow]:
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, part.mesh().surface_get_arrays(0))
	_paint(out, spec.matieres)
	return out


## Lignes brisées d'un signe de demi-taille ([param w], [param h]), autour de son centre.
static func strokes(kind: String, w: float, h: float) -> Array[PackedVector2Array]:
	match kind:
		"losange":
			return [PackedVector2Array([Vector2(0, h), Vector2(w, 0), Vector2(0, -h), Vector2(-w, 0), Vector2(0, h)])]
		"carre":
			return [PackedVector2Array([Vector2(-w, -h), Vector2(-w, h), Vector2(w, h), Vector2(w, -h), Vector2(-w, -h)])]
		"chevron":
			return [PackedVector2Array([Vector2(-w, -h), Vector2(0, h), Vector2(w, -h)])]
		"spirale":
			return [PackedVector2Array([Vector2(-w, -h), Vector2(-w, h), Vector2(w, h), Vector2(w, -h * 0.6),
				Vector2(-w * 0.4, -h * 0.6), Vector2(-w * 0.4, h * 0.4), Vector2(w * 0.4, h * 0.4), Vector2(w * 0.4, -h * 0.05)])]
	return [PackedVector2Array([Vector2(-w, 0), Vector2(w, 0)])]


## Un trait de largeur [param wide] couché sur la grande face [param face] (1 devant, -1 derrière).
static func _stroke(buf: ShapeBuffer, line: PackedVector2Array, middle: float, wide: float, size: Vector3,
		taper: float, face: float, lift: float) -> void:
	for i in line.size() - 1:
		var along := (line[i + 1] - line[i]).normalized() * wide * 0.5
		var side := along.orthogonal()
		var first := buf.verts.size()
		for corner: Vector2 in [line[i] - along - side, line[i] - along + side, line[i + 1] + along + side,
				line[i + 1] + along - side]:
			var y := middle + corner.y
			var depth := size.z * 0.5 * (1.0 - taper * y / size.y) + 0.035 + lift
			buf.add(Vector3(corner.x * face, y, depth * face), Vector3(0, 0, face), Vector3.RIGHT, Color.WHITE, Vector2.ZERO)
		buf.indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])


## Entaille en V : deux versants par trait, dont les normales se font face ; la lumière du lieu creuse le signe.
static func _notch(buf: ShapeBuffer, line: PackedVector2Array, middle: float, wide: float, size: Vector3,
		taper: float, face: float) -> void:
	for i in line.size() - 1:
		var along := (line[i + 1] - line[i]).normalized() * wide * 0.5
		var side := along.orthogonal()
		for slope: float in [1.0, -1.0]:
			var first := buf.verts.size()
			var inward := -side.normalized() * slope
			var normal := Vector3(inward.x * face, inward.y, 0.75 * face).normalized()
			for corner: Vector2 in [line[i] - along, line[i] - along + side * slope,
					line[i + 1] + along + side * slope, line[i + 1] + along]:
				var y := middle + corner.y
				var depth := size.z * 0.5 * (1.0 - taper * y / size.y) + 0.035 + LIFT
				buf.add(Vector3(corner.x * face, y, depth * face), normal, Vector3.RIGHT, Color.WHITE, Vector2.ZERO)
			var turn := slope * face > 0.0
			buf.indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3] if turn
				else [first, first + 2, first + 1, first, first + 3, first + 2])


static func _paint(mesh: ArrayMesh, looks: Dictionary) -> void:
	var rock := SurfaceMaterial.build(looks.roche, "8a8680")
	rock.uv1_triplanar = false
	rock.uv1_world_triplanar = false
	rock.vertex_color_use_as_albedo = true
	rock.metallic_specular = 0.15
	mesh.surface_set_material(0, rock)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(str(looks.creux))
	dark.metallic_specular = 0.0
	dark.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(1, dark)
	var light := dark.duplicate() as StandardMaterial3D
	light.albedo_color = Color(str(looks.lueur))
	light.emission_enabled = true
	light.emission = Color(str(looks.lueur))
	light.emission_energy_multiplier = float(looks.energie)
	mesh.surface_set_material(2, light)
