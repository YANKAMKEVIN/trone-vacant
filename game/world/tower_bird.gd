class_name TowerBird
extends Node3D
## Le voilier : grand oiseau qui niche dans les tours à voiles. Posé sur un perchoir, il s'envole quand
## le héros approche, tourne au-dessus de la région, puis revient se poser quand la place est libre.

enum State { PERCHED, LEAVING, CIRCLING, RETURNING }

## Distance à plat où il s'envole, temps de vol avant de penser à revenir, vitesse (m/s) [D].
const ALARM: float = 24.0
const CALM: float = 34.0
const LAP: float = 22.0
const SPEED: float = 9.5

var perches: Array[Vector3] = []
var hero: Node3D
var state: State = State.PERCHED
var perch: Vector3
var piece: LivingPiece
var speed_now: float = 0.0
var _heading: Vector3 = Vector3.FORWARD
var _time: float = 0.0
var _folded: float = 1.0
var _flap: float = 0.0
var _voice: AudioStreamPlayer3D


static func create(spots: Array[Vector3], target: Node3D, seed_value: int) -> TowerBird:
	var bird := TowerBird.new()
	bird.name = "Voilier_%d" % absi(seed_value)
	bird.perches = spots
	bird.hero = target
	bird.perch = spots[absi(seed_value) % spots.size()]
	bird.position = bird.perch
	bird.piece = LivingPiece.create("voilier", seed_value)
	bird.add_child(bird.piece)
	return bird


func _ready() -> void:
	_voice = Audio.make_player_3d("village_voilier")
	if _voice != null:
		add_child(_voice)


func _process(delta: float) -> void:
	advance(delta, hero.global_position if hero != null else Vector3.INF)


## Fait vivre l'oiseau [param delta] secondes, le héros étant en [param threat].
func advance(delta: float, threat: Vector3) -> void:
	_time += delta
	var away := Vector2(threat.x - perch.x, threat.z - perch.z).length()
	match state:
		State.PERCHED:
			_folded = move_toward(_folded, 1.0, delta * 1.4)
			_flap = move_toward(_flap, 0.0, delta * 2.0)
			position = perch
			if away < ALARM:
				_enter(State.LEAVING)
				if _voice != null and is_inside_tree():
					_voice.play()
		State.LEAVING:
			_flap = 1.0
			_steer(delta, perch + Vector3(_heading.x, 0, _heading.z).normalized() * 16.0 + Vector3.UP * 11.0)
			if _time > 2.6:
				_enter(State.CIRCLING)
		State.CIRCLING:
			var turn := _time * 0.34 + float(name.hash() % 628) / 100.0
			_steer(delta, perch + Vector3(cos(turn) * 24.0, 12.0 + 3.0 * sin(turn * 0.7), sin(turn) * 24.0))
			_flap = move_toward(_flap, 1.0 if sin(_time * 0.9) > 0.72 else 0.0, delta * 1.5)
			if _time > LAP:
				perch = _free_perch(threat)
				if Vector2(threat.x - perch.x, threat.z - perch.z).length() > CALM:
					_enter(State.RETURNING)
				else:
					_time = LAP * 0.5
		State.RETURNING:
			_steer(delta, perch + Vector3.UP * clampf(position.distance_to(perch) * 0.25, 0.0, 5.0))
			_flap = move_toward(_flap, 0.6 if position.distance_to(perch) < 9.0 else 0.1, delta)
			if position.distance_to(perch) < 1.2:
				_enter(State.PERCHED)
			elif _time > 40.0:
				_enter(State.CIRCLING)
	if state != State.PERCHED:
		_folded = move_toward(_folded, 0.0, delta * 2.2)
	piece.fly(delta, _flap, _folded)


func _enter(next: State) -> void:
	state = next
	_time = 0.0


## Le perchoir le plus loin du héros parmi les siens.
func _free_perch(threat: Vector3) -> Vector3:
	var best := perches[0]
	for p in perches:
		if p.distance_squared_to(threat) > best.distance_squared_to(threat):
			best = p
	return best


func _steer(delta: float, goal: Vector3) -> void:
	var wish := (goal - position).normalized()
	_heading = _heading.slerp(wish, clampf(delta * 1.5, 0.0, 1.0)).normalized() \
		if _heading.dot(wish) > -0.98 else (_heading + Vector3(0.1, 0.05, 0.1)).normalized()
	var near := clampf(position.distance_to(goal) / 6.0, 0.35, 1.0)
	speed_now = move_toward(speed_now, SPEED * near, delta * 8.0)
	position += _heading * speed_now * delta
	var bank := clampf(_heading.cross(wish).y * 1.6, -0.6, 0.6)
	basis = Basis.looking_at(_heading, Vector3.UP) * Basis(Vector3.BACK, bank)
