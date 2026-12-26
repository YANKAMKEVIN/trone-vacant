class_name MountainMesh
extends RefCounted
## Montagnes et éperons du lointain modelés ([FarLandmarks], [FarScenery]) à la place des cônes à
## facettes : flancs à arêtes, éboulis, neige retenue sur les pentes douces. Sans lumière du moteur :
## l'éclairage du moment est peint dans les sommets, la part de brume dans leur alpha
## (`far_mountain.gdshader`), qui ajoute le grain de la roche. Un appel de dessin par maillage.
##
## Une montagne : {pied (Vector3, centre), hauteur, rayon, graine, plateau (part du rayon plat au
## sommet, 0 : cime), neige (part de la hauteur où elle commence, 1 : aucune), brume (part de la
## hauteur noyée au pied), voile (brume de distance, 0 à 1), roche, dessus (couleurs)}.

const SHADER: Shader = preload("res://game/world/far_mountain.gdshader")
const ROCK: String = "res://assets/decor/monts/textures/roche_fracturee.jpg"
const SECTORS: int = 48
const RINGS: int = 14
## Côté éclairé : comme les éperons du lointain, un soleil fixe pour l'œil [D].
const SUN := Vector3(-0.6, 0.45, 0.66)


## Maillage de toutes les [param peaks], éclairées par [param light] (lumière du moment).
static func build(peaks: Array[Dictionary], light: Color) -> ArrayMesh:
	var buf := ShapeBuffer.new()
	for peak in peaks:
		_add(buf, peak, light)
	return buf.mesh()


static func material(haze: Color, grain_m: float) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	paint.set_shader_parameter("brume", haze)
	paint.set_shader_parameter("roche", load(ROCK))
	paint.set_shader_parameter("echelle", 1.0 / maxf(grain_m, 1.0))
	return paint


## Forme du flanc : hauteur (0 à 1) à la part [param t] du rayon ; un plateau tombe d'abord à pic.
static func flank(t: float, plateau: float) -> float:
	if t <= plateau:
		return 1.0
	var s := (t - plateau) / (1.0 - plateau)
	return pow(1.0 - s, 1.75 if plateau > 0.0 else 1.5)


static func _add(buf: ShapeBuffer, peak: Dictionary, light: Color) -> void:
	var foot: Vector3 = peak.pied
	var height := float(peak.hauteur)
	var radius := float(peak.rayon)
	var plateau := float(peak.get("plateau", 0.0))
	var crag := FastNoiseLite.new()
	crag.seed = int(peak.get("graine", 1))
	crag.frequency = 1.0
	crag.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	crag.fractal_octaves = 3
	var points := PackedVector3Array()
	for ring in RINGS + 1:
		var t := float(ring) / RINGS
		for k in SECTORS:
			var angle := TAU * k / SECTORS
			var out := Vector3(sin(angle), 0.0, cos(angle))
			# Arêtes : des contreforts qui s'écartent vers le bas, d'un tracé cassé.
			var spur := crag.get_noise_3d(out.x * 1.3, 7.0 + t * 0.5, out.z * 1.3)
			var reach := t * radius * (1.0 + (0.5 * spur + 0.1) * smoothstep(0.0, 0.7, t))
			var y := flank(t, plateau)
			var bite := crag.get_noise_3d(out.x * t * 3.4, 31.0, out.z * t * 3.4)
			var bump := (bite - 0.15) * (0.02 if t <= plateau else 0.3) * smoothstep(0.0, 0.3, t) * (1.0 - t * 0.7)
			# Autour d'un plateau habité, rien ne dépasse : une corne de roche cacherait les bâtiments.
			y += bump if plateau <= 0.0 else minf(bump, 0.0)
			points.append(foot + out * reach + Vector3.UP * y * height)
	var first := buf.verts.size()
	for ring in RINGS + 1:
		for k in SECTORS:
			var i := ring * SECTORS + k
			var side := points[ring * SECTORS + (k + 1) % SECTORS] - points[ring * SECTORS + (k + SECTORS - 1) % SECTORS]
			var down := points[mini(ring + 1, RINGS) * SECTORS + k] - points[maxi(ring - 1, 0) * SECTORS + k]
			var normal := down.cross(side).normalized() if ring > 0 else Vector3.UP
			var tone := _tone(peak, normal, (points[i].y - foot.y) / height, k + ring * 57, light)
			buf.add(points[i], normal, Vector3.RIGHT, tone, Vector2.ZERO)
	for ring in RINGS:
		for k in SECTORS:
			var a := first + ring * SECTORS + k
			var b := first + ring * SECTORS + (k + 1) % SECTORS
			buf.indices.append_array([a, b, a + SECTORS, b, b + SECTORS, a + SECTORS])


## Couleur d'un sommet : roche ou dessus selon la pente, ombre et lumière, brume dans l'alpha.
static func _tone(peak: Dictionary, normal: Vector3, rise: float, key: int, light: Color) -> Color:
	var rock: Color = peak.get("roche", Color(0.3, 0.33, 0.37))
	var top: Color = peak.get("dessus", Color(0.9, 0.93, 0.97))
	var from := float(peak.get("neige", 1.0)) + 0.12 * (FarLayout._hash(key, 71) - 0.5)
	var cover := smoothstep(from, from + 0.1, rise) * smoothstep(0.3, 0.52, normal.y)
	var lit := 0.3 + 0.85 * maxf(normal.dot(SUN.normalized()), 0.0)
	var base := rock.lerp(top, cover)
	var fog := 1.0 - smoothstep(0.0, maxf(float(peak.get("brume", 0.4)), 0.01), rise)
	return Color(minf(base.r * light.r * 2.0 * lit, 1.0), minf(base.g * light.g * 2.0 * lit, 1.0),
		minf(base.b * light.b * 2.0 * lit, 1.0), maxf(fog, float(peak.get("voile", 0.0))))
