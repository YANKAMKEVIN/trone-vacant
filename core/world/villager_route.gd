class_name VillagerRoute
extends RefCounted
## Journée d'un habitant dans son lieu : il va d'un point à l'autre, s'arrête, repart, en boucle ou en
## aller-retour. Position et regard sont une fonction du temps : même heure, même endroit, sans hasard
## et sans rien sauvegarder. Logique pure.

## Points (x, z) et arrêt à chaque point (s).
var points: PackedVector2Array = PackedVector2Array()
var pauses: PackedFloat32Array = PackedFloat32Array()
var speed: float = 1.1
var length_s: float = 0.0
## Début de chaque étape (s) : marche vers le point suivant, puis arrêt.
var _starts: PackedFloat32Array = PackedFloat32Array()


## [param spec] : `trajet` [[x, z, arrêt], …], `allure` (m/s).
static func create(spec: Dictionary) -> VillagerRoute:
	var route := VillagerRoute.new()
	route.speed = maxf(0.1, float(spec.get("allure", 1.1)))
	for p: Array in spec.get("trajet", []):
		route.points.append(Vector2(p[0], p[1]))
		route.pauses.append(float(p[2]) if p.size() > 2 else 0.0)
	for i in route.points.size():
		route._starts.append(route.length_s)
		route.length_s += route.pauses[i] + route.points[i].distance_to(route.points[(i + 1) % route.points.size()]) / route.speed
	return route


## Où il en est au temps [param t] : {position, direction (nulle à l'arrêt), marche}.
func sample(t: float) -> Dictionary:
	if points.size() < 2 or length_s <= 0.0:
		return {"position": points[0] if points.size() == 1 else Vector2.ZERO, "direction": Vector2.ZERO, "marche": false}
	var now := fposmod(t, length_s)
	var i := _starts.size() - 1
	while i > 0 and _starts[i] > now:
		i -= 1
	var inside := now - _starts[i]
	var a := points[i]
	var b := points[(i + 1) % points.size()]
	if inside < pauses[i]:
		return {"position": a, "direction": Vector2.ZERO, "marche": false}
	var share := clampf((inside - pauses[i]) * speed / maxf(a.distance_to(b), 0.01), 0.0, 1.0)
	return {"position": a.lerp(b, share), "direction": (b - a).normalized(), "marche": true}
