class_name FarLayout
extends RefCounted
## Le lointain d'un lieu en plein air (voie C, lot C1) : ce qu'on voit au-delà du praticable,
## calculé depuis les données de la région (`data/lointain/<region>.json`) et la place du lieu
## dans la région (section `lointain` du lieu : `origine` [x, z], `altitude`, `cap_deg`).
## Logique pure : [FarScenery] ne fait que tracer ces points.
##
## Le relief de la région est le même pour tous ses lieux : massifs (bosses ou creux en cloche)
## posés sur un fond bosselé (bruit de valeur déterministe). Chaque anneau de silhouettes
## échantillonne ce relief à sa distance du lieu, si bien que les mêmes crêtes se retrouvent au
## même endroit d'un lieu à l'autre, et que le repère de la région garde sa direction.

const DIR: String = "res://data/lointain/%s.json"
## Échantillons d'un anneau, au moins et au plus.
const SAMPLES_MIN: int = 48
const SAMPLES_MAX: int = 512

static var _cache: Dictionary = {}


## Données du lointain de [param region] ; vide si la région n'en a pas.
static func region_data(region: String) -> Dictionary:
	if region.is_empty():
		return {}
	if not _cache.has(region):
		var path := DIR % region
		_cache[region] = DataFile.load_dict(path) if FileAccess.file_exists(path) else {}
	return _cache[region]


## Le lointain d'un lieu : région, place, anneaux, repères ; vide si le lieu n'en a pas.
## [param place] : données du lieu (`size`, `climat`, `lointain`).
static func for_place(place: Dictionary, region_override: Dictionary = {}) -> Dictionary:
	var spec: Dictionary = place.get("lointain", {})
	if spec.is_empty():
		return {}
	var region := region_override
	if region.is_empty():
		region = region_data(String((place.get("climat", {}) as Dictionary).get("region", "")))
	if region.is_empty():
		return {}
	region = tuned(region, spec.get("reglages", {}))
	var size: Dictionary = place.get("size", {})
	return {
		"lieu": String(place.get("id", "")),
		"region": region,
		"origine": _vec2(spec.get("origine", [0, 0])),
		"altitude": float(spec.get("altitude", 0.0)),
		"cap": deg_to_rad(float(spec.get("cap_deg", 0.0))),
		# Une région continue bâtit ses propres repères (le Grand Grenier) : pas de double au loin.
		"reperes": bool(spec.get("reperes", true)),
		"rayon_lieu": inner_radius(float(size.get("width", 20.0)), float(size.get("depth", 20.0))),
	}


## La région vue d'un seul lieu : `lointain.reglages` du lieu ajuste `voile`, `panorama`, `mer_nuages`, `repere`,
## `bords` (lèvre du terrain), `pied_brume`, `brumes` (couleur du voile lointain par moment), chaque anneau et chaque groupe de `reperes_lieux` (par `id`), et ajoute des `pics`, sans toucher à la région partagée ni aux autres lieux.
static func tuned(region: Dictionary, own: Dictionary) -> Dictionary:
	if own.is_empty():
		return region
	var out := region.duplicate()
	for key: String in ["voile", "panorama", "mer_nuages", "repere", "brumes", "bords"]:
		out[key] = (region.get(key, {}) as Dictionary).merged(own.get(key, {}), true)
	for key: String in ["pied_brume", "pics"]:
		if own.has(key):
			out[key] = own[key]
	for key: String in ["anneaux", "reperes_lieux"]:
		var items: Array = []
		for item: Dictionary in region.get(key, []):
			items.append(item.merged((own.get(key, {}) as Dictionary).get(str(item.get("id", "")), {}), true))
		out[key] = items
	return out


## Demi-diagonale du lieu : les anneaux commencent au-delà, pour ne jamais couper le praticable.
static func inner_radius(width: float, depth: float) -> float:
	return Vector2(width, depth).length() * 0.5


## Point de la région vu depuis le lieu (coordonnées du lieu, plan x/z).
static func to_local(far: Dictionary, region_point: Vector2) -> Vector2:
	return (region_point - far.origine).rotated(-float(far.cap))


## Point du lieu dans la région.
static func to_region(far: Dictionary, local: Vector2) -> Vector2:
	return far.origine + local.rotated(float(far.cap))


## Hauteur du relief de [param region] au point [param p] (altitude de la région).
static func relief(region: Dictionary, p: Vector2) -> float:
	var spec: Dictionary = region.get("relief", {})
	var scale := maxf(float(spec.get("echelle_bosses", 100.0)), 1.0)
	var seed := int(spec.get("graine", 0))
	var bumps := _fbm(p / scale, seed)
	var h := float(spec.get("fond", 0.0)) + float(spec.get("bosses", 0.0)) * bumps
	for massif: Dictionary in spec.get("massifs", []):
		var d := p.distance_to(_vec2(massif.centre)) / maxf(float(massif.rayon), 1.0)
		if String(massif.get("forme", "")) == "table":
			# Une « mesa » a sa roche à elle ([FarMesa]) : la plaine ne monte ici qu'à son pied.
			h += float(massif.hauteur) * (0.1 * (1.0 - smoothstep(0.9, 2.1, d)) if massif.get("mesa", false)
				else _table(d, p, seed))
		else:
			h += float(massif.hauteur) * exp(-d * d)
	return h


## Table rocheuse (« forme » : « table ») : sommet plat, falaise, puis un éboulis en pente douce.
## [param d] : distance au centre en rayons ; le bord ondule pour ne pas faire un cylindre.
static func _table(d: float, p: Vector2, seed: int) -> float:
	var edge := d + 0.16 * _value_noise(p / 45.0, seed + 53)
	return 0.72 * (1.0 - smoothstep(0.78, 0.98, edge)) + 0.28 * (1.0 - smoothstep(0.7, 1.7, edge))


## Brume de distance du lointain, entre 0 (net) et 1 (couleur du brouillard).
static func veil(region: Dictionary, distance: float) -> float:
	var spec: Dictionary = region.get("voile", {})
	var reach := maxf(float(spec.get("portee", 400.0)), 1.0)
	return clampf(1.0 - exp(-distance / reach), float(spec.get("min", 0.0)), float(spec.get("max", 1.0)))


## Rayon d'un anneau autour du centre du lieu.
static func ring_radius(far: Dictionary, ring: Dictionary) -> float:
	return float(far.rayon_lieu) + float(ring.get("distance", 50.0))


## Nombre d'échantillons d'un anneau, d'après son pas en mètres.
static func ring_samples(far: Dictionary, ring: Dictionary) -> int:
	var step := maxf(float(ring.get("pas", 8.0)), 0.5)
	var n := ceili(TAU * ring_radius(far, ring) / step)
	return clampi(n, SAMPLES_MIN, SAMPLES_MAX)


## Sommets d'un anneau, en coordonnées du lieu (y relatif au sol du lieu), dans l'ordre des
## angles. Pour une forêt : le haut du sous-bois (relief + un tiers des cimes), les arbres
## se posent dessus ([method forest_trees]).
static func ring_profile(far: Dictionary, ring: Dictionary) -> PackedVector3Array:
	var region: Dictionary = far.region
	var radius := ring_radius(far, ring)
	var n := ring_samples(far, ring)
	var under := float(ring.get("cimes", 0.0)) * 0.35 if _is_forest(ring) else 0.0
	under += float(ring.get("hausse", 0.0))
	var rough := float(ring.get("rugosite", 0.0))
	var seed := int((region.get("relief", {}) as Dictionary).get("graine", 0)) + 211
	var points := PackedVector3Array()
	for i in n:
		var angle := TAU * float(i) / float(n)
		var local := Vector2(sin(angle), -cos(angle)) * radius
		var y := relief(region, to_region(far, local)) - float(far.altitude) + under
		# Arêtes : bruit fin le long de l'anneau, aiguisé (valeur absolue) pour des crêtes vives.
		y += rough * (1.0 - absf(_value_noise(Vector2(float(i) * 0.35, 0.5), seed)) * 1.6)
		points.append(Vector3(local.x, y, local.y))
	return points


## Arbres d'un anneau de forêt : pied (x, y, z) et hauteur (w), un par pas, la distance et la
## taille un peu tirées au sort (toujours les mêmes). Vide pour une crête.
static func forest_trees(far: Dictionary, ring: Dictionary) -> PackedVector4Array:
	var trees := PackedVector4Array()
	if not _is_forest(ring):
		return trees
	var radius := ring_radius(far, ring)
	var n := ring_samples(far, ring)
	var crowns := float(ring.get("cimes", 6.0))
	var step := float(ring.get("pas", 4.0))
	var seed := int((far.region.get("relief", {}) as Dictionary).get("graine", 0)) + 101
	# Rangs du plus loin au plus près : les arbres de devant se dessinent après ceux de derrière.
	for row in range(int(ring.get("rangs", 1)) - 1, -1, -1):
		for i in n:
			var k := i + row * 7919
			var angle := TAU * (float(i) + 0.5 * float(row) + _hash(k, seed + 3) * 0.6) / float(n)
			var r := radius + float(row) * step * 1.3 + (_hash(k, seed + 5) - 0.5) * step
			var local := Vector2(sin(angle), -cos(angle)) * r
			var y := relief(far.region, to_region(far, local)) - float(far.altitude)
			trees.append(Vector4(local.x, y, local.y, crowns * (0.7 + 0.6 * _hash(k, seed))))
	return trees


static func _is_forest(ring: Dictionary) -> bool:
	return String(ring.get("nature", "")) == "foret"


## Altitude de la mer de nuages, relative au sol du lieu.
static func cloud_sea_y(far: Dictionary) -> float:
	return float((far.region.get("mer_nuages", {}) as Dictionary).get("altitude", -40.0)) - float(far.altitude)


## Repère de la région vu du lieu : position locale du pied, hauteur au-dessus du sol du lieu ;
## vide si le lieu est sur le repère (à moins de `masque` mètres de son bord).
static func landmark(far: Dictionary) -> Dictionary:
	var spec: Dictionary = far.region.get("repere", {})
	if spec.is_empty():
		return {}
	var local := to_local(far, _vec2(spec.centre))
	if local.length() < float(far.rayon_lieu) + float(spec.get("masque", 0.0)):
		return {}  # on est dessus : le lieu montre le repère de près
	var top := relief(far.region, _vec2(spec.centre)) + float(spec.get("hauteur", 100.0))
	var result := spec.duplicate(true)
	result["local"] = local
	result["sommet_y"] = top - float(far.altitude)
	result["distance"] = local.length()
	return result


## Bâtiments vus de loin (l'École…), sauf ceux du lieu lui-même (leur centre est dans le lieu
## ou trop près) : position locale et sol relatif au lieu.
static func distant_buildings(far: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for group: Dictionary in far.region.get("reperes_lieux", []):
		var local := to_local(far, _vec2(group.centre))
		# « distinct » : le groupe emprunte les matières du lieu, mais n'est pas le lieu.
		if far.get("lieu", "") == group.get("surfaces_de", "") and not bool(group.get("distinct", false)):
			continue
		if local.length() < float(far.rayon_lieu) + float(group.get("distance_min", 10.0)):
			continue
		var entry := group.duplicate(true)
		entry["local"] = local
		entry["sol_y"] = float(group.get("altitude", 0.0)) - float(far.altitude)
		entry["distance"] = local.length()
		result.append(entry)
	return result


static func _vec2(value: Variant) -> Vector2:
	var a: Array = value
	return Vector2(float(a[0]), float(a[1]))


## Bruit de valeur à deux octaves, entre -1 et 1 environ.
static func _fbm(p: Vector2, seed: int) -> float:
	return _value_noise(p, seed) * 0.7 + _value_noise(p * 2.3, seed + 17) * 0.3


static func _value_noise(p: Vector2, seed: int) -> float:
	var cell := Vector2i(floori(p.x), floori(p.y))
	var f := p - Vector2(cell)
	var u := f * f * (Vector2(3.0, 3.0) - 2.0 * f)
	var a := _lattice(cell.x, cell.y, seed)
	var b := _lattice(cell.x + 1, cell.y, seed)
	var c := _lattice(cell.x, cell.y + 1, seed)
	var d := _lattice(cell.x + 1, cell.y + 1, seed)
	return lerpf(lerpf(a, b, u.x), lerpf(c, d, u.x), u.y) * 2.0 - 1.0


static func _lattice(x: int, y: int, seed: int) -> float:
	return _hash(x * 73856093 ^ y * 19349663, seed)


## Nombre entre 0 et 1 tiré de [param n] et [param seed], le même à chaque fois.
static func _hash(n: int, seed: int) -> float:
	var h := (n ^ (seed * 83492791)) & 0x7fffffff
	h = ((h >> 13) ^ h) * 1274126177 & 0x7fffffff
	h = ((h >> 16) ^ h) & 0x7fffffff
	return float(h % 10007) / 10006.0
