class_name TrailLayout
extends RefCounted
## Tracé d'un lieu en plein air (section `trace` de `data/lieux/<id>.json`) : les voies (route
## principale, fourches, culs-de-sac, raccourcis, belvédères, ponts) sont des courbes qui passent
## par leurs points, avec leur hauteur ; les clairières sont des disques plats. Logique pure : sert
## au terrain ([TrailField]), au constructeur ([TrailBuilder]) et aux vérifications.
## Méthode et règles : `docs/tech/traces.md`.
##
## Champs d'une voie : `id`, `role` (voir [constant ROLES]), `points` [[x, z] ou [x, z, y]…]
## (la courbe passe par chacun ; y = hauteur du sol, 0 par défaut), `largeur` (chemin peint),
## `accotement` (bande praticable de part et d'autre du chemin), `surface` (clé de « surfaces »),
## `suspendu` (pont : le sol visible plonge sous la voie), `zone` (milieu du climat : guet,
## vitesse), `depuis` (voie d'où part une branche).

const ROLES: PackedStringArray = ["principale", "fourche", "cul_de_sac", "raccourci", "belvedere",
	"pont"]
## Pas d'échantillonnage des courbes, en mètres [D].
const STEP: float = 0.5
## Valeurs par défaut d'une voie [D].
const DEFAULT_WIDTH: float = 2.4
const DEFAULT_SHOULDER: float = 1.0
## Pente la plus forte d'une voie praticable (dénivelé / distance) [D] : 0,35 ≈ 19°, sous les 45°
## que gravit le corps du joueur, et lisible comme une montée.
const MAX_SLOPE: float = 0.35
## Marche la plus haute entre une voie et le palier d'une clairière [D].
const MAX_STEP: float = 0.3

## Voies : {id, role, largeur, accotement, surface, suspendu, zone, depuis, samples:
## PackedVector3Array (x, y, z tous les [constant STEP] m), lengths: PackedFloat32Array}.
var voies: Array[Dictionary] = []
## Clairières : {id, centre: Vector2, rayon, y}.
var clairieres: Array[Dictionary] = []
## Ravins (relief seul, sous les ponts) : {id, samples: PackedVector2Array, largeur, profondeur,
## nage}. Un ravin « nage » est praticable dans son lit (l'eau du lieu le remplit : on y nage).
var ravins: Array[Dictionary] = []
## Talus hors des voies : {hauteur, largeur, bruit}.
var talus: Dictionary = {"hauteur": 2.5, "largeur": 6.0, "bruit": 0.8, "chute": 0.0, "retombee": 8.0}
## Terrain peint au-delà des bords du lieu, en mètres.
var marge: float = 12.0
## Bords invisibles qui suivent le tracé (faux : la boîte du lieu seule retient le joueur).
var bornes: bool = true
## Eaux ouvertes où l'on nage (en plus du lit des ravins « nage ») : {id, centre: Vector2, rayon}.
var nages: Array[Dictionary] = []
## Hautes herbes : {id, centre: Vector2, rayon}.
var herbes: Array[Dictionary] = []
## Passes qui adoucissent le sol entre les paliers de hauteurs différentes (0 : aucune).
var lissage: int = 0
var data: Dictionary = {}


static func from_data(source: Dictionary) -> TrailLayout:
	var trail := TrailLayout.new()
	trail.data = source
	for raw: Dictionary in source.get("voies", []):
		trail.voies.append(_voie(raw))
	for raw: Dictionary in source.get("clairieres", []):
		trail.clairieres.append({"id": str(raw.get("id", "")), "centre": _v2(raw.get("centre", [0, 0])),
			"rayon": float(raw.get("rayon", 3.0)), "y": float(raw.get("y", 0.0))})
	for raw: Dictionary in source.get("ravins", []):
		var points: Array[Vector3] = []
		for p: Array in raw.get("points", []):
			points.append(Vector3(float(p[0]), 0.0, float(p[1])))
		var flat := PackedVector2Array()
		for s in catmull_rom(points, STEP):
			flat.append(Vector2(s.x, s.z))
		trail.ravins.append({"id": str(raw.get("id", "")), "samples": flat,
			"largeur": float(raw.get("largeur", 4.0)), "profondeur": float(raw.get("profondeur", 6.0)),
			"nage": bool(raw.get("nage", false))})
	for raw: Dictionary in source.get("nages", []):
		trail.nages.append({"id": str(raw.get("id", "")), "centre": _v2(raw.get("centre", [0, 0])),
			"rayon": float(raw.get("rayon", 3.0)), "traversee": bool(raw.get("traversee", false))})
	for raw: Dictionary in source.get("herbes", []):
		trail.herbes.append({"id": str(raw.get("id", "")), "centre": _v2(raw.get("centre", [0, 0])),
			"rayon": float(raw.get("rayon", 2.0))})
	var slope: Dictionary = source.get("talus", {})
	for key: String in trail.talus:
		trail.talus[key] = float(slope.get(key, trail.talus[key]))
	trail.marge = float(source.get("marge", trail.marge))
	trail.bornes = bool(source.get("bornes", true))
	trail.lissage = int(source.get("lissage", 0))
	return trail


static func _voie(raw: Dictionary) -> Dictionary:
	var points: Array[Vector3] = []
	for p: Array in raw.get("points", []):
		points.append(Vector3(float(p[0]), float(p[2]) if p.size() > 2 else 0.0, float(p[1])))
	var samples := catmull_rom(points, STEP)
	var lengths := PackedFloat32Array()
	var total := 0.0
	for i in samples.size():
		if i > 0:
			total += Vector2(samples[i].x, samples[i].z).distance_to(
				Vector2(samples[i - 1].x, samples[i - 1].z))
		lengths.append(total)
	return {"id": str(raw.get("id", "")), "role": str(raw.get("role", "principale")),
		"largeur": float(raw.get("largeur", DEFAULT_WIDTH)),
		"accotement": float(raw.get("accotement", DEFAULT_SHOULDER)),
		"surface": str(raw.get("surface", "sentier")), "suspendu": bool(raw.get("suspendu", false)),
		"zone": str(raw.get("zone", "")), "depuis": str(raw.get("depuis", "")),
		"points": points, "samples": samples, "lengths": lengths}


## Courbe de Catmull-Rom (centripète) qui passe par [param points], échantillonnée tous les
## [param step] mètres environ sur le plan ; la hauteur (y) suit la même courbe.
static func catmull_rom(points: Array[Vector3], step: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	if points.size() < 2:
		for p in points:
			out.append(p)
		return out
	var ext: Array[Vector3] = [points[0] * 2.0 - points[1]]
	ext.append_array(points)
	ext.append(points[-1] * 2.0 - points[-2])
	for i in range(1, ext.size() - 2):
		var p0 := ext[i - 1]
		var p1 := ext[i]
		var p2 := ext[i + 1]
		var p3 := ext[i + 2]
		var count := maxi(1, ceili(Vector2(p1.x, p1.z).distance_to(Vector2(p2.x, p2.z)) / step))
		for k in count:
			out.append(_centripetal(p0, p1, p2, p3, float(k) / count))
	out.append(points[-1])
	return out


static func _centripetal(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, u: float) -> Vector3:
	var t0 := 0.0
	var t1 := t0 + maxf(sqrt(p0.distance_to(p1)), 0.0001)
	var t2 := t1 + maxf(sqrt(p1.distance_to(p2)), 0.0001)
	var t3 := t2 + maxf(sqrt(p2.distance_to(p3)), 0.0001)
	var t := lerpf(t1, t2, u)
	var a1 := p0 * ((t1 - t) / (t1 - t0)) + p1 * ((t - t0) / (t1 - t0))
	var a2 := p1 * ((t2 - t) / (t2 - t1)) + p2 * ((t - t1) / (t2 - t1))
	var a3 := p2 * ((t3 - t) / (t3 - t2)) + p3 * ((t - t2) / (t3 - t2))
	var b1 := a1 * ((t2 - t) / (t2 - t0)) + a2 * ((t - t0) / (t2 - t0))
	var b2 := a2 * ((t3 - t) / (t3 - t1)) + a3 * ((t - t1) / (t3 - t1))
	return b1 * ((t2 - t) / (t2 - t1)) + b2 * ((t - t1) / (t2 - t1))


## Ce qu'il y a en (x, z) : `f` = distance signée au bord praticable (négative dedans), `y` =
## hauteur du sol (une clairière est un palier : dans son disque, sa hauteur l'emporte ; ailleurs
## la voie la plus proche), `voie` = id de la voie ou de la clairière, `suspendu`, `zone`.
func probe(point: Vector2) -> Dictionary:
	var best := {"f": INF, "y": 0.0, "voie": "", "suspendu": false, "zone": "", "axe": INF}
	for voie in voies:
		var half: float = voie.largeur / 2.0 + voie.accotement
		var samples: PackedVector3Array = voie.samples
		for i in range(1, samples.size()):
			var hit := closest_on_segment(point, samples[i - 1], samples[i])
			var f: float = hit.z - half
			if f < best.f:
				best = {"f": f, "y": hit.y, "voie": voie.id, "suspendu": voie.suspendu,
					"zone": voie.zone, "axe": hit.z, "largeur": voie.largeur}
	var floor_f := INF
	for c in clairieres:
		var f: float = point.distance_to(c.centre) - float(c.rayon)
		if f <= 0.0 and f < floor_f:
			floor_f = f
			best["y"] = c.y
			if not bool(best.suspendu):
				best["voie"] = c.id
		if f < best.f:
			best["f"] = f
			if floor_f == INF:
				best["y"] = c.y
				best["voie"] = c.id
				best["zone"] = ""
				best["suspendu"] = false
				best["axe"] = INF
	return best


## Point de [param a] → [param b] le plus proche de [param point] : (x = t, y = hauteur,
## z = distance sur le plan).
static func closest_on_segment(point: Vector2, a: Vector3, b: Vector3) -> Vector3:
	var a2 := Vector2(a.x, a.z)
	var ab := Vector2(b.x, b.z) - a2
	var len2 := ab.length_squared()
	var t := 0.0 if len2 < 0.000001 else clampf((point - a2).dot(ab) / len2, 0.0, 1.0)
	return Vector3(t, lerpf(a.y, b.y, t), point.distance_to(a2 + ab * t))


## Vrai si un cercle de rayon [param radius] centré en [param point] est tout entier praticable.
func walkable(point: Vector2, radius: float = 0.0) -> bool:
	return float(probe(point).f) <= -radius


## Vrai si le segment [param from] → [param to] reste praticable à [param radius] près.
func segment_walkable(from: Vector2, to: Vector2, radius: float) -> bool:
	var count := maxi(1, ceili(from.distance_to(to) / 0.25))
	for i in count + 1:
		if not walkable(from.lerp(to, float(i) / count), radius):
			return false
	return true


## Vrai si (x, z) est dans une touffe de hautes herbes.
func in_grass(point: Vector2) -> bool:
	for h in herbes:
		if point.distance_to(h.centre) <= float(h.rayon):
			return true
	return false


## La clairière [param id] ({} si elle n'existe pas).
func clairiere(id: String) -> Dictionary:
	for c in clairieres:
		if c.id == id:
			return c
	return {}


## Marches entre une voie et le palier d'une clairière qu'elle traverse : au bord du disque, la
## voie doit être à la hauteur de la clairière (à [constant MAX_STEP] près).
func _steps(v: Dictionary) -> Array[String]:
	var problems: Array[String] = []
	if bool(v.suspendu):
		return problems
	var samples: PackedVector3Array = v.samples
	for c in clairieres:
		for i in range(1, samples.size()):
			var a := Vector2(samples[i - 1].x, samples[i - 1].z).distance_to(c.centre) <= float(c.rayon)
			var b := Vector2(samples[i].x, samples[i].z).distance_to(c.centre) <= float(c.rayon)
			if a != b and absf(samples[i].y - float(c.y)) > MAX_STEP:
				problems.append("voie %s : marche de %.2f m au bord de %s" % [v.id,
					absf(samples[i].y - float(c.y)), c.id])
				break
	return problems


## La voie [param id] ({} si elle n'existe pas).
func voie(id: String) -> Dictionary:
	for v in voies:
		if v.id == id:
			return v
	return {}


## Problèmes du tracé (vide si tout va bien) : rôles connus, une route principale, branches
## rattachées à leur voie, pentes praticables, tout dans le lieu de [param size] (x, z).
func validate(size: Vector2) -> Array[String]:
	var problems: Array[String] = []
	var main := 0
	for v in voies:
		if not v.role in ROLES:
			problems.append("voie %s : rôle inconnu « %s »" % [v.id, v.role])
		if v.role == "principale":
			main += 1
		var samples: PackedVector3Array = v.samples
		if samples.size() < 2:
			problems.append("voie %s : il faut deux points au moins" % v.id)
			continue
		var half: float = v.largeur / 2.0 + v.accotement
		for s in samples:
			if absf(s.x) > size.x / 2.0 - half + 0.01 or absf(s.z) > size.y / 2.0 - half + 0.01:
				problems.append("voie %s : sort du lieu en (%.1f, %.1f)" % [v.id, s.x, s.z])
				break
		var lengths: PackedFloat32Array = v.lengths
		for i in range(1, samples.size()):
			var run := lengths[i] - lengths[i - 1]
			if run > 0.01 and absf(samples[i].y - samples[i - 1].y) / run > MAX_SLOPE + 0.001:
				problems.append("voie %s : pente trop forte vers (%.1f, %.1f)" % [v.id, samples[i].x,
					samples[i].z])
				break
		if not v.depuis.is_empty():
			var parent := voie(v.depuis)
			var glade := clairiere(v.depuis)
			var start := Vector2(samples[0].x, samples[0].z)
			if parent.is_empty() and glade.is_empty():
				problems.append("voie %s : part de « %s », inconnue" % [v.id, v.depuis])
			elif not parent.is_empty() and not _on_voie(parent, start):
				problems.append("voie %s : ne part pas de %s" % [v.id, v.depuis])
			elif not glade.is_empty() and start.distance_to(glade.centre) > float(glade.rayon):
				problems.append("voie %s : ne part pas de %s" % [v.id, v.depuis])
		problems.append_array(_steps(v))
	if main != 1:
		problems.append("il faut une seule route principale (%d)" % main)
	return problems


func _on_voie(v: Dictionary, point: Vector2) -> bool:
	var samples: PackedVector3Array = v.samples
	var half: float = v.largeur / 2.0 + v.accotement
	for i in range(1, samples.size()):
		if closest_on_segment(point, samples[i - 1], samples[i]).z <= half:
			return true
	return false


## Vrai si le sol est plat (à [param tolerance] près) sur le disque [param centre] de rayon
## [param radius] : un terrain de combat ou une scène se tient sur un palier.
func flat(centre: Vector2, radius: float, tolerance: float = 0.05) -> bool:
	var y0 := float(probe(centre).y)
	for i in 12:
		for r in [radius * 0.5, radius]:
			var at: Vector2 = centre + Vector2.RIGHT.rotated(TAU * i / 12.0) * float(r)
			var p := probe(at)
			if float(p.f) <= 0.0 and absf(float(p.y) - y0) > tolerance:
				return false
	return true


static func _v2(value: Array) -> Vector2:
	return Vector2(float(value[0]), float(value[1]))
