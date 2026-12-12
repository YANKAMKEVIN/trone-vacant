class_name FaunaMind
extends RefCounted
## Comportement d'une bête de la faune ambiante, sans écran : elle pâture autour de chez elle
## (pauses et petits pas), fuit Kamé quand il approche à moins de sa distance de fuite, se
## calme, puis revient. Une bête d'eau plonge au lieu de fuir et remonte quand Kamé est loin.
## Sans hasard : la graine fixe chaque pause et chaque pas.

enum State { GRAZE, FLEE, CALM, DIVE }

## Pause entre deux pas en pâture, en secondes [D].
const PAUSE: Vector2 = Vector2(2.5, 7.0)
## Distance de la fuite, en mètres (bornée autour de chez elle) [D].
const FLEE_REACH: float = 9.0
## Calme après une fuite avant de revenir, en secondes [D].
const CALM_TIME: float = 5.0
## Kamé doit rester au-delà de la distance de fuite × ce facteur pour qu'une bête d'eau
## remonte, pendant [constant SURFACE_WAIT] secondes [D].
const SAFE_FACTOR: float = 1.5
const SURFACE_WAIT: float = 4.0
## Vitesse de plongée et de remontée (part de la plongée par seconde) [D].
const DIVE_RATE: float = 0.8
## Virage maximal, en radians par seconde [D].
const TURN_RATE: float = 3.5

var home: Vector2
var position: Vector2
var target: Vector2
var heading: float = 0.0
var state: State = State.GRAZE
## Part de la plongée (0 = en surface, 1 = sous l'eau).
var depth: float = 0.0
var aquatic: bool = false
var flee_range: float = 6.0
var roam: float = 2.0
var walk_speed: float = 0.5
var run_speed: float = 3.0
var speed: float = 0.0
var _timer: float = 0.0
var _rng := RandomNumberGenerator.new()


static func create(at: Vector2, def: Dictionary, seed: int) -> FaunaMind:
	var mind := FaunaMind.new()
	mind.home = at
	mind.position = at
	mind.target = at
	mind.aquatic = String(def.get("milieu", "sol")) == "eau"
	mind.flee_range = float(def.get("fuite", 6.0))
	mind.roam = float(def.get("pature", 2.0))
	var speeds: Array = def.get("vitesse", [0.5, 3.0])
	mind.walk_speed = float(speeds[0])
	mind.run_speed = float(speeds[speeds.size() - 1])
	mind._rng.seed = seed
	mind.heading = mind._rng.randf() * TAU
	mind._timer = mind._rng.randf_range(0.0, PAUSE.y)
	return mind


## Avance de [param delta] secondes, Kamé étant en [param player].
func step(delta: float, player: Vector2) -> void:
	var near := position.distance_to(player) < flee_range
	match state:
		State.GRAZE, State.CALM:
			if near:
				_startle(player)
			elif state == State.CALM:
				_timer -= delta
				speed = 0.0
				if _timer <= 0.0:
					state = State.GRAZE
					_pick_step()
			else:
				_graze(delta)
		State.FLEE:
			speed = run_speed
			if position.distance_to(target) < 0.3:
				state = State.CALM
				_timer = CALM_TIME
				speed = 0.0
		State.DIVE:
			speed = 0.0
			var safe := position.distance_to(player) > flee_range * SAFE_FACTOR
			_timer = _timer - delta if safe else SURFACE_WAIT
			if _timer <= 0.0:
				state = State.GRAZE
				_timer = PAUSE.x
	_move(delta)
	var diving := state == State.DIVE
	depth = clampf(depth + (DIVE_RATE if diving else -DIVE_RATE) * delta, 0.0, 1.0)


## Usage d'animation du moment : idle, walk ou run.
func usage() -> String:
	if speed <= 0.01:
		return "idle"
	return "run" if speed > (walk_speed + run_speed) / 2.0 else "walk"


func _startle(player: Vector2) -> void:
	if aquatic:
		state = State.DIVE
		_timer = SURFACE_WAIT
		return
	state = State.FLEE
	speed = run_speed
	var away := (position - player).normalized()
	if away == Vector2.ZERO:
		away = Vector2.from_angle(heading)
	var wanted := position + away * FLEE_REACH
	# Bornée autour de chez elle : la bête ne quitte pas le lieu.
	var from_home := wanted - home
	target = home + from_home.limit_length(FLEE_REACH * 1.2)


func _graze(delta: float) -> void:
	if position.distance_to(target) > 0.15:
		speed = walk_speed
		return
	speed = 0.0
	_timer -= delta
	if _timer <= 0.0:
		_pick_step()


func _pick_step() -> void:
	_timer = _rng.randf_range(PAUSE.x, PAUSE.y)
	var angle := _rng.randf() * TAU
	target = home + Vector2.from_angle(angle) * _rng.randf_range(0.3, roam)


func _move(delta: float) -> void:
	if speed <= 0.0:
		return
	var to := target - position
	var dist := to.length()
	if dist < 0.001:
		return
	var wanted := atan2(to.x, to.y)
	heading = rotate_toward(heading, wanted, TURN_RATE * delta)
	position += to / dist * minf(dist, speed * delta)
