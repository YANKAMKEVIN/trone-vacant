class_name FaunaPaths
extends RefCounted
## Trajets de la faune qui ne marche pas, sans écran : rapaces qui planent en cercle, grands
## oiseaux qui traversent le lieu et reviennent, chauves-souris qui volettent ; insectes et
## poissons écartés par Kamé. Fonctions pures du temps : rien ne dérive d'une image à l'autre.


## Position d'un oiseau en vol au temps [param t] (secondes) sur le trajet [param path]
## (cercle, traversee, volette) autour de [param centre], de rayon [param radius], à la hauteur
## [param height] au-dessus du centre, à [param speed] mètres par seconde ; [param phase] décale
## chaque oiseau sur son trajet.
static func flier(path: String, t: float, centre: Vector3, radius: float, height: float,
		speed: float, phase: float) -> Vector3:
	var r := maxf(radius, 0.5)
	var w := speed / r
	var a := t * w + phase
	match path:
		"traversee":
			# Une longue ellipse : il passe au-dessus du lieu, va loin, et revient de l'autre côté.
			return centre + Vector3(cos(a) * r, height + sin(a * 2.0) * 0.8, sin(a) * r * 0.35)
		"volette":
			# Boucles serrées et irrégulières, mais sans hasard (deux fréquences qui se mêlent).
			var wobble := Vector3(sin(a * 2.7) * 1.5, sin(a * 3.3) * 1.0, cos(a * 2.1) * 1.5)
			return centre + Vector3(cos(a) * r, height, sin(a * 1.3) * r) + wobble
		_:
			return centre + Vector3(cos(a) * r, height + sin(a * 0.5) * 1.2, sin(a) * r)


## Cap (radians, autour de y, 0 = vers +z) d'un oiseau qui va de [param from] à [param to].
static func heading(from: Vector3, to: Vector3) -> float:
	var d := to - from
	return atan2(d.x, d.z) if Vector2(d.x, d.z).length_squared() > 0.000001 else 0.0


## Inclinaison d'un oiseau en virage (radians, roulis) : plus le virage est serré, plus il penche.
static func bank(heading_before: float, heading_now: float, delta: float) -> float:
	if delta <= 0.0:
		return 0.0
	var turn := wrapf(heading_now - heading_before, -PI, PI) / delta
	return clampf(-turn * 0.35, -0.6, 0.6)


## Décalage d'un insecte ou d'un poisson autour de son foyer au temps [param t] : une boucle
## lente (deux fréquences propres à chacun, tirées de [param seed_phase]) dans un rayon
## [param radius] ; [param lift] : amplitude verticale.
static func wander(t: float, radius: float, lift: float, seed_phase: float, rate: float) -> Vector3:
	var a := t * rate + seed_phase
	return Vector3(sin(a) * radius, sin(a * 1.7 + seed_phase) * lift,
		cos(a * 0.83 + seed_phase * 2.0) * radius)


## Poussée qui écarte de Kamé un petit animal en [param at] : nulle au-delà de [param reach]
## mètres, jusqu'à [param reach] mètres de recul quand il est dessus (plan horizontal).
static func repel(at: Vector3, player: Vector3, reach: float) -> Vector3:
	var flat := Vector2(at.x - player.x, at.z - player.z)
	var d := flat.length()
	if d >= reach or reach <= 0.0:
		return Vector3.ZERO
	var dir := flat / d if d > 0.001 else Vector2.RIGHT
	var push := (reach - d) / reach
	return Vector3(dir.x, 0.0, dir.y) * push * push * reach
