class_name CliffWall
extends RefCounted
## Hautes parois d'une gorge (section `dehors.falaises` d'un lieu) : une falaise continue le long d'un tracé,
## en piliers fendus, avec des corniches où la mousse prend. Décor seul : ni collision, ni lumière cuite.
## Même matière que les arêtes ([RidgeGround]) : roche fracturée à deux échelles, mousse sur le plat, brume au pied.
##
## Une falaise : {id, points [[x, z], …] (la face regarde à gauche de la marche, `envers` : à droite), pied (y),
## hauteur (m), saillie (m, avancée des piliers), corniche [pas, retrait] (m), recul (m, du pied au faîte), graine,
## maille (m, plus fine de près ; [constant STEP] sinon), crete (m, dents du faîte), ombre, roche et mousse (clés de `surfaces`), pente, relief, brume (comme `trace.arete`)}.

## Maille du relief, en mètres le long et en hauteur [D].
const STEP: float = 1.5
const RISE: float = 1.4
## Le faîte se retourne vers l'arrière sur cette profondeur : une montagne, pas une cloison [D].
const CREST: Array[Vector2] = [Vector2(3.0, 0.6), Vector2(9.0, -0.5), Vector2(18.0, -6.0)]


static func build(specs: Array, surfaces: Dictionary, root: Node3D) -> void:
	if specs.is_empty():
		return
	var holder := Node3D.new()
	holder.name = "Falaises"
	root.add_child(holder)
	for spec: Dictionary in specs:
		var wall := MeshInstance3D.new()
		wall.name = str(spec.id)
		wall.mesh = mesh(spec)
		wall.material_override = RidgeGround.material(spec, {"floor": surfaces.get(str(spec.get("mousse", "floor")), {}),
			"roche": surfaces.get(str(spec.get("roche", "roche")), {})})
		if not bool(spec.get("ombre", false)):
			wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(wall)


## Habille de la même roche des objets modelés du lieu (`dehors.roches` : {objets [ids], roche, mousse, pente, relief}) :
## la falaise sculptée des Veilleuses perd son enduit lisse et se fond dans les parois voisines.
static func dress(spec: Dictionary, surfaces: Dictionary, root: Node3D) -> void:
	for id: String in spec.get("objets", []):
		var paint := RidgeGround.material(spec, {"floor": surfaces.get(str(spec.get("mousse", "floor")), {}),
			"roche": surfaces.get(str(spec.get("roche", "roche")), {})})
		var body := root.get_node_or_null("Objets/" + id)
		for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false) if body != null else ([] as Array[Node]):
			mesh.material_override = paint


## La brume du moment au pied des parois bâties sous [param place].
static func tune(place: Node, haze: Color) -> void:
	var holder := place.get_node_or_null("Salle/Dehors/Falaises")
	for wall: MeshInstance3D in holder.get_children() if holder != null else ([] as Array[Node]):
		(wall.material_override as ShaderMaterial).set_shader_parameter("brume", haze)


static func mesh(spec: Dictionary) -> ArrayMesh:
	var step := float(spec.get("maille", STEP))
	var line := path(spec.points, step)
	var noise := FastNoiseLite.new()
	noise.seed = int(spec.get("graine", 1))
	noise.frequency = 1.0
	var tall := float(spec.hauteur)
	var rows := maxi(int(ceil(tall / (RISE * step / STEP))), 4)
	var width := rows + 1 + CREST.size()
	var side := -1.0 if bool(spec.get("envers", false)) else 1.0
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in line.size():
		var ahead := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var face := Vector2(ahead.y, -ahead.x) * side
		var u := i * step
		# Le faîte monte et descend par piliers, jamais en ligne droite.
		var top := tall * (0.88 + 0.3 * noise.get_noise_1d(u * 0.045) + 0.05 * _pillar(noise, u))
		top += float(spec.get("crete", 0.0)) * (noise.get_noise_1d(u * 0.55 + 31.0) + 0.6 * noise.get_noise_1d(u * 1.7 + 12.0))
		var last := 0.0
		for row in rows + 1:
			var y := top * row / rows
			last = _depth(spec, noise, u, y, top)
			tool.set_color(_tone(noise, u, y))
			_add(tool, line[i] + face * last, float(spec.pied) + y)
		for back in CREST:
			var rough := noise.get_noise_2d(u * 0.2, back.x) * 1.6
			_add(tool, line[i] + face * (last - back.x), float(spec.pied) + top + back.y + rough)
	for i in line.size() - 1:
		for row in width - 1:
			var a := i * width + row
			var quad := [a, a + width, a + 1, a + 1, a + width, a + width + 1]
			if side < 0.0:
				quad = [a, a + 1, a + width, a + 1, a + width + 1, a + width]
			for k: int in quad:
				tool.add_index(k)
	tool.generate_normals()
	return tool.commit()


## Tracé adouci entre les points donnés, un point tous les [param step] mètres.
static func path(points: Array, step: float = STEP) -> PackedVector2Array:
	var out := PackedVector2Array()
	var p: Array[Vector2] = []
	for at: Array in points:
		p.append(Vector2(at[0], at[1]))
	for i in p.size() - 1:
		var before := p[maxi(i - 1, 0)]
		var after := p[mini(i + 2, p.size() - 1)]
		var count := maxi(int(round(p[i].distance_to(p[i + 1]) / step)), 1)
		for k in count:
			out.append(p[i].cubic_interpolate(p[i + 1], before, after, float(k) / count))
	out.append(p[p.size() - 1])
	return out


## Avancée de la paroi (m, vers la gorge) à [param u] mètres du départ et [param y] mètres du pied.
static func _depth(spec: Dictionary, noise: FastNoiseLite, u: float, y: float, top: float) -> float:
	var ledge: Array = spec.get("corniche", [7.0, 1.3])
	var out := float(spec.get("saillie", 3.5)) * _pillar(noise, u + 1.5 * noise.get_noise_2d(u * 0.1, y * 0.06))
	# Fentes entre les pans, et cassures de la roche.
	out -= 1.6 * _crack(noise, u, y)
	out += 0.9 * noise.get_noise_2d(u * 0.33, y * 0.21)
	# Corniches : chaque pilier a les siennes ; le pied s'évase en éboulis.
	var t := y / float(ledge[0]) + 3.0 * noise.get_noise_1d(u * 0.06 + 90.0)
	out -= (floorf(t) + smoothstep(0.72, 1.0, t - floorf(t)) - 3.0 * noise.get_noise_1d(u * 0.06 + 90.0)) * float(ledge[1])
	out -= float(spec.get("recul", 2.0)) * y / top
	return out + 1.8 * pow(1.0 - clampf(y / 6.0, 0.0, 1.0), 2.0)


## Fente verticale entre deux pans (0 à 1).
static func _crack(noise: FastNoiseLite, u: float, y: float) -> float:
	return smoothstep(0.7, 1.0, 1.0 - absf(noise.get_noise_2d(u * 0.17 + 40.0, y * 0.025)) * 2.2)


## Teinte peinte dans les sommets : fentes et creux sombres, nez des piliers plus chauds, coulées de mousse.
static func _tone(noise: FastNoiseLite, u: float, y: float) -> Color:
	var open := lerpf(0.5, 1.0, _pillar(noise, u)) * (1.0 - 0.6 * _crack(noise, u, y))
	var stone := Color(0.86, 0.88, 0.95).lerp(Color(1.0, 0.92, 0.8), 0.5 + 1.2 * noise.get_noise_2d(u * 0.07, y * 0.05 + 20.0))
	var damp := smoothstep(0.12, 0.4, noise.get_noise_2d(u * 0.42 + 7.0, y * 0.03))
	var tone := stone.lerp(Color(0.5, 0.62, 0.34), damp * 0.75) * open
	return Color(tone.r, tone.g, tone.b)


## Profil des piliers (0 : fond d'une fente, 1 : nez d'un pilier).
static func _pillar(noise: FastNoiseLite, u: float) -> float:
	return 1.0 - pow(1.0 - clampf(absf(noise.get_noise_1d(u * 0.085)) * 2.2, 0.0, 1.0), 2.0)


static func _add(tool: SurfaceTool, at: Vector2, y: float) -> void:
	tool.add_vertex(Vector3(at.x, y, at.y))
