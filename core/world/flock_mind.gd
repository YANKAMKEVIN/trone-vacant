class_name FlockMind
extends RefCounted
## Vol de petits oiseaux posés, sans écran : posés, ils picorent ; quand Kamé approche à moins
## de leur distance de fuite, ils s'envolent, tournent au-dessus du lieu, puis se posent à
## l'endroit le plus éloigné de lui parmi leurs endroits. Sans hasard.

enum State { PERCHED, FLYING, LANDING }

## Montée à l'envol et descente à l'atterrissage, en secondes [D].
const RISE_TIME: float = 1.6
## Durée du vol en cercle avant de se poser, en secondes [D].
const FLIGHT_TIME: float = 9.0
## Hauteur et rayon du cercle de vol, en mètres [D].
const ALTITUDE: float = 8.0
const CIRCLE: float = 7.0
## Vitesse angulaire du cercle, en radians par seconde [D].
const CIRCLE_RATE: float = 0.9

var spots: Array[Vector3] = []
var spot: int = 0
var state: State = State.PERCHED
var flee_range: float = 5.0
## Centre du vol (au sol quand il est posé).
var centre: Vector3
## Part du vol (0 = posé, 1 = en plein vol).
var lift: float = 0.0
var angle: float = 0.0
var _timer: float = 0.0
var _from: Vector3
var _to: Vector3


static func create(flock_spots: Array[Vector3], def: Dictionary) -> FlockMind:
	var mind := FlockMind.new()
	mind.spots = flock_spots
	mind.flee_range = float(def.get("fuite", 5.0))
	mind.centre = flock_spots[0] if not flock_spots.is_empty() else Vector3.ZERO
	return mind


## Avance de [param delta] secondes, Kamé étant en [param player] (x, z).
func step(delta: float, player: Vector2) -> void:
	match state:
		State.PERCHED:
			lift = 0.0
			if Vector2(centre.x, centre.z).distance_to(player) < flee_range:
				state = State.FLYING
				_timer = FLIGHT_TIME
				_from = centre
				angle = atan2(centre.z - player.y, centre.x - player.x)
		State.FLYING:
			lift = minf(1.0, lift + delta / RISE_TIME)
			angle += CIRCLE_RATE * delta
			_timer -= delta
			var over := _from + Vector3(cos(angle), 0.0, sin(angle)) * CIRCLE * lift
			centre = over + Vector3.UP * ALTITUDE * _ease(lift)
			if _timer <= 0.0:
				spot = farthest(player)
				_to = spots[spot] if not spots.is_empty() else _from
				_from = centre
				state = State.LANDING
				_timer = RISE_TIME * 2.0
		State.LANDING:
			_timer -= delta
			var t := clampf(1.0 - _timer / (RISE_TIME * 2.0), 0.0, 1.0)
			lift = 1.0 - t
			centre = _from.lerp(_to, _ease(t))
			if t >= 1.0:
				centre = _to
				state = State.PERCHED


## Endroit le plus éloigné de [param player] (un autre que celui d'où ils viennent, s'il y en a).
func farthest(player: Vector2) -> int:
	var best := spot
	var best_d := -1.0
	for i in spots.size():
		if i == spot and spots.size() > 1:
			continue
		var d := Vector2(spots[i].x, spots[i].z).distance_to(player)
		if d > best_d:
			best_d = d
			best = i
	return best


static func _ease(t: float) -> float:
	return t * t * (3.0 - 2.0 * t)
