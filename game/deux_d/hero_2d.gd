class_name Hero2D
extends CharacterBody2D
## Le héros du jeu 2D : marche libre au joystick (ou au clavier), en mètres par seconde sur le
## plan du récit, convertis par l'échelle de la carte (vue de trois quarts : on avance moins
## vite en pixels vers le haut que de côté). Entrée : [member forced_input] (bot, scènes),
## sinon le joystick, sinon le clavier.

## Vitesses [D] (m/s), marche baissée d'un quart le 15 décembre (retour de Kevin : « trop vite ») ; la course ne change pas : le minutage des poursuites en dépend : la course reste lisible avec un pas dessiné court.
const WALK_M_S: float = 1.5
const RUN_M_S: float = 3.4
## Accélération (m/s²) [D] : le corps prend et perd son élan en un dixième de seconde environ.
const ACCEL_M_S2: float = 24.0
## Rayon du corps (px) pour les murs.
const BODY_RADIUS: float = 20.0

var layout: MapLayout2D
var stick: TouchStick
var figure: Figure2D
## Entrée imposée (Vector2.INF = aucune) ; y vers le haut de l'écran.
var forced_input: Vector2 = Vector2.INF
var forced_run: bool = false
## Orientation (radians, convention du récit).
var facing: float = 0.0


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 2
	collision_mask = 1
	var shape := CircleShape2D.new()
	shape.radius = BODY_RADIUS
	var collider := CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)


func input_vector() -> Vector2:
	if forced_input != Vector2.INF:
		return forced_input
	if stick != null and stick.vector != Vector2.ZERO:
		return stick.vector
	return Input.get_vector("move_left", "move_right", "move_back", "move_forward")


func running() -> bool:
	if forced_input != Vector2.INF:
		return forced_run
	return Input.is_action_pressed("run") or (stick != null and stick.vector.length() > 0.95)


func _physics_process(delta: float) -> void:
	var wish := input_vector().limit_length(1.0)
	var screen := Vector2(wish.x, -wish.y)
	var run := running()
	var target := screen * (RUN_M_S if run else WALK_M_S)
	var meters_v := velocity / layout.scale
	meters_v = meters_v.move_toward(target, ACCEL_M_S2 * delta)
	velocity = meters_v * layout.scale
	var before := position
	move_and_slide()
	# La planche avance au sol réellement parcouru : contre un mur, Kamé ne piétine pas.
	var moved := ((position - before) / layout.scale).length()
	var moving := screen.length() > 0.05 and moved > 0.0005
	if screen.length() > 0.05:
		facing = PlayerMotor.facing_yaw(Vector2(screen.x, screen.y))
	if figure != null:
		figure.set_motion(screen, moving)
		if moving:
			figure.advance(moved, run)


## Regarde dans l'orientation [param yaw] du récit.
func set_facing(yaw: float) -> void:
	facing = yaw
	if figure != null:
		figure.set_motion(Vector2(-sin(yaw), -cos(yaw)), false)


## Position sur le plan du récit, en mètres.
func meters() -> Vector2:
	return layout.to_m(position)
