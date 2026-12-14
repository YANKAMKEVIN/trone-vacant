class_name Flock2D
extends RefCounted
## Petit vol d'oiseaux d'un lieu peint : posés ils picorent ; quand Kamé approche, ils s'envolent
## l'un après l'autre et se posent à l'endroit le plus éloigné de lui. Logique pure (px de la carte).

const STAGGER_S: float = 0.45
const PECK_S: float = 0.5

var spots: Array[Vector2] = []
var spot: int = 0
## Distance de fuite (px), vitesse de vol (px/s), hauteur du vol (px), étalement au sol (px).
var flee: float = 300.0
var speed: float = 420.0
var rise: float = 150.0
var spread: float = 60.0
## Un oiseau : {at, height, from, to, t (s, négatif : attend), span (s), seed, facing}.
var birds: Array[Dictionary] = []
var _time: float = 0.0


static func create(places: Array[Vector2], count: int, px_per_m: float, random_seed: int) -> Flock2D:
	var flock := Flock2D.new()
	flock.spots = places
	flock.flee = px_per_m * 2.6
	flock.speed = px_per_m * 4.5
	flock.rise = px_per_m * 1.7
	flock.spread = px_per_m * 0.95
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	for i in count:
		var bird := {"seed": rng.randf(), "facing": 1.0 if rng.randf() > 0.5 else -1.0, "span": 0.0, "t": 0.0, "height": 0.0}
		bird.at = flock.seat(0, i)
		bird.from = bird.at
		bird.to = bird.at
		flock.birds.append(bird)
	return flock


## Place au sol de l'oiseau [param index] autour de l'endroit [param place_index].
func seat(place_index: int, index: int) -> Vector2:
	var turn := index * 2.4 + place_index
	return spots[place_index] + Vector2(cos(turn), sin(turn) * 0.6) * spread * sqrt((index + 0.6) / 4.0)


func flying() -> bool:
	return birds.any(func(b: Dictionary) -> bool: return float(b.span) > 0.0)


## Avance de [param delta] s avec Kamé en [param hero]. Vrai à l'instant de l'envol.
func advance(delta: float, hero: Vector2) -> bool:
	_time += delta
	var took_off := false
	if not flying() and spots.size() > 1 and hero.distance_to(spots[spot]) < flee:
		spot = farthest(hero)
		took_off = true
		for i in birds.size():
			var b := birds[i]
			b.from = b.at
			b.to = seat(spot, i)
			b.t = -STAGGER_S * float(b.seed)
			b.span = maxf(0.6, (b.from as Vector2).distance_to(b.to) / speed * (0.9 + 0.25 * float(b.seed)))
	for b in birds:
		if float(b.span) <= 0.0:
			continue
		b.t = float(b.t) + delta
		var part := clampf(float(b.t) / float(b.span), 0.0, 1.0)
		b.at = (b.from as Vector2).lerp(b.to, part)
		b.height = rise * (0.75 + 0.5 * float(b.seed)) * pow(sin(part * PI), 0.6) if part > 0.0 else 0.0
		if absf((b.to as Vector2).x - (b.from as Vector2).x) > 4.0 and part > 0.0:
			b.facing = signf((b.to as Vector2).x - (b.from as Vector2).x)
		if part >= 1.0:
			b.span = 0.0
			b.height = 0.0
	return took_off


func farthest(hero: Vector2) -> int:
	var best := 0
	for i in spots.size():
		if spots[i].distance_to(hero) > spots[best].distance_to(hero):
			best = i
	return best


func in_air(bird: Dictionary) -> bool:
	return float(bird.span) > 0.0 and float(bird.t) > 0.0


## Tête baissée pour picorer (0 à 1) : par petits coups, chacun à son moment.
func peck(bird: Dictionary) -> float:
	var cycle := fposmod(_time * 0.45 + float(bird.seed) * 7.0, 1.0)
	return absf(sin(cycle * PI / PECK_S * 2.0)) if cycle < PECK_S else 0.0
