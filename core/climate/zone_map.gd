class_name ZoneMap
extends RefCounted
## Zones de déplacement posées dans un lieu (`zones_climat` de `data/lieux/<id>.json`) :
## rectangles (centre, taille, sur le plan x, z) ou disques (centre, rayon). Un point peut être
## dans plusieurs zones ; les effets se combinent dans [ClimateMovement].

## Chaque entrée : {zone, centre: Vector2, taille: Vector2 (rectangle) ou rayon: float (disque)}.
var areas: Array[Dictionary] = []
## Tracé du lieu ([TrailLayout]) : la zone de la voie sous les pieds (`zone`) et les hautes
## herbes (`hautes_herbes`) s'ajoutent aux zones posées.
var trail: TrailLayout
## Zones du tracé : recalculées quand le point a bougé de plus de [constant TRAIL_REFRESH] m.
const TRAIL_REFRESH: float = 0.25
const GRASS_ZONE: String = "hautes_herbes"
var _trail_at: Vector2 = Vector2.INF
var _trail_zones: Array[String] = []


static func from_data(entries: Array) -> ZoneMap:
	var map := ZoneMap.new()
	for raw: Dictionary in entries:
		var centre: Array = raw.get("centre", [0.0, 0.0])
		var area := {"zone": String(raw.get("zone", "")),
			"centre": Vector2(float(centre[0]), float(centre[1]))}
		if raw.has("rayon"):
			area["rayon"] = float(raw["rayon"])
		else:
			var size: Array = raw.get("taille", [1.0, 1.0])
			area["taille"] = Vector2(float(size[0]), float(size[1]))
		map.areas.append(area)
	return map


## Zones qui contiennent [param point] (sans doublon, dans l'ordre des données).
func zones_at(point: Vector2) -> Array[String]:
	var out: Array[String] = []
	for area in areas:
		var offset: Vector2 = point - (area.centre as Vector2)
		var inside := false
		if area.has("rayon"):
			inside = offset.length() <= float(area.rayon)
		else:
			var half: Vector2 = (area.taille as Vector2) / 2.0
			inside = absf(offset.x) <= half.x and absf(offset.y) <= half.y
		if inside and not String(area.zone) in out:
			out.append(String(area.zone))
	if trail != null:
		for zone in _trail_zones_at(point):
			if not zone in out:
				out.append(zone)
	return out


func _trail_zones_at(point: Vector2) -> Array[String]:
	if _trail_at.distance_to(point) < TRAIL_REFRESH:
		return _trail_zones
	_trail_at = point
	_trail_zones = []
	var p := trail.probe(point)
	if float(p.f) <= 0.0 and not str(p.zone).is_empty():
		# Sur la voie elle-même (chemin peint), pas sur l'accotement.
		if float(p.axe) <= float(p.get("largeur", 0.0)) / 2.0 + 0.3:
			_trail_zones.append(str(p.zone))
	if trail.in_grass(point):
		_trail_zones.append(GRASS_ZONE)
	return _trail_zones
