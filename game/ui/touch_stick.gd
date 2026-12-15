class_name TouchStick
extends Control
## Commandes tactiles du socle : joystick flottant sous le pouce gauche (moitié gauche de
## l'écran), rotation de la caméra en glissant le pouce droit (moitié droite) ou au stick droit
## de la manette ([Manette]) ; à la manette, l'anneau de repos disparaît.
## Au repos, un anneau discret en bas à gauche montre où poser le pouce [D]. Tailles et couleurs :
## jetons de la bible UI/UX ([UiTokens]) ; le dessin final (laiton gravé,
## effacement de 400 ms) viendra en phase 2 ; le pouce fantôme du premier lancement est une aide
## des premières minutes ([CoachHint]).

const CAMERA_SPEED: float = 0.006

## Inclinaison du joystick, longueur ≤ 1 (y vers le haut de l'écran = vers l'avant).
var vector: Vector2 = Vector2.ZERO
var camera: FollowCamera
var _stick_finger: int = -1
var _origin: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO
var _camera_finger: int = -1
## Boutons posés sur l'écran (bouton du menu…) : un doigt qui s'y pose ne pilote ni le
## joystick ni la caméra.
var blockers: Array[Control] = []
## Rotation de caméra donnée au pouce depuis le début, en radians (premières minutes : [CoachLayer]).
var camera_turned: float = 0.0
## Vue 2D (pas de caméra tournante) : déplacement du pouce droit depuis sa pose, en pixels d'écran,
## pour regarder plus loin ; revient à zéro au relâchement ([Place2D]).
var look_offset: Vector2 = Vector2.ZERO
const LOOK_MAX: float = 220.0
var _look_origin: Vector2 = Vector2.ZERO


## Rayon de l'anneau, en pixels de la référence 1080 p.
var radius: float = UiTokens.size("joystick_anneau") / 2.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fit()
	get_viewport().size_changed.connect(_fit)
	Manette.device_changed.connect(func(_kind: String) -> void: queue_redraw())


## Stick droit de la manette : la caméra tourne comme sous le pouce droit.
func _process(delta: float) -> void:
	if camera == null or not is_processing_input():
		return
	var look := Manette.look_delta(delta)
	if look == Vector2.ZERO:
		return
	camera.rotate_by(look.x)
	camera.tilt_by(look.y)
	camera_turned += absf(look.x)


## Couvre tout l'écran. Sous un CanvasLayer, les ancres ne suivent pas la fenêtre : sans cette
## taille explicite, le contrôle reste à 0 × 0 et tous les doigts partent à la caméra (bug S24
## du 9 décembre, test_touch_controls).
func _fit() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size
	queue_redraw()


## Active ou coupe les commandes (coupées pendant un dialogue : bible UI/UX, le joystick
## disparaît). Couper relâche le pouce : Kamé ne repart pas tout seul à la reprise.
func set_enabled(on: bool) -> void:
	set_process_input(on)
	visible = on
	if not on:
		_stick_finger = -1
		_camera_finger = -1
		vector = Vector2.ZERO
		look_offset = Vector2.ZERO
	queue_redraw()


## Centre du joystick au repos, en bas à gauche, quand aucun pouce n'est posé.
func rest_center() -> Vector2:
	var margin := radius + UiTokens.size("marge_ecran")
	return Vector2(margin, size.y - margin)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _blocked(touch.position):
			return
		if touch.pressed and touch.position.x < size.x / 2 and _stick_finger == -1:
			_stick_finger = touch.index
			_origin = touch.position
			_knob = touch.position
		elif touch.pressed and touch.position.x >= size.x / 2 and _camera_finger == -1:
			_camera_finger = touch.index
			_look_origin = touch.position
		elif not touch.pressed and touch.index == _stick_finger:
			_stick_finger = -1
			vector = Vector2.ZERO
		elif not touch.pressed and touch.index == _camera_finger:
			_camera_finger = -1
			look_offset = Vector2.ZERO
		queue_redraw()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _stick_finger:
			var offset := (drag.position - _origin).limit_length(radius)
			_knob = _origin + offset
			vector = Vector2(offset.x, -offset.y) / radius
			queue_redraw()
		elif drag.index == _camera_finger and camera == null:
			look_offset = (drag.position - _look_origin).limit_length(LOOK_MAX)
			camera_turned += drag.relative.length() * CAMERA_SPEED
		elif drag.index == _camera_finger and camera != null:
			camera.rotate_by(-drag.relative.x * CAMERA_SPEED)
			camera_turned += absf(drag.relative.x * CAMERA_SPEED)
			# Glisser vers le haut : regarder plus haut [D].
			camera.tilt_by(-drag.relative.y * CAMERA_SPEED)


func _blocked(at: Vector2) -> bool:
	for b in blockers:
		if is_instance_valid(b) and b.is_visible_in_tree() and b.get_global_rect().has_point(at):
			return true
	return false


## Lâche les doigts (le jeu se fige sous un menu : leurs relâchements n'arriveront pas ici).
func release_all() -> void:
	_stick_finger = -1
	_camera_finger = -1
	vector = Vector2.ZERO
	look_offset = Vector2.ZERO
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_UNPAUSED:
		release_all()


func _draw() -> void:
	if _stick_finger == -1 and Manette.is_pad():
		return
	if _stick_finger == -1:
		var ghost := UiTokens.color("LAITON")
		ghost.a = 0.35
		draw_arc(rest_center(), radius, 0.0, TAU, 64, ghost, UiTokens.size("filet") * 2.0, true)
		var knob := UiTokens.color("LUEUR")
		knob.a = 0.35
		draw_circle(rest_center(), UiTokens.size("joystick_pastille") / 2.0, knob)
		return
	draw_arc(_origin, radius, 0.0, TAU, 64, UiTokens.color("LAITON"), UiTokens.size("filet") * 2.0, true)
	draw_circle(_knob, UiTokens.size("joystick_pastille") / 2.0, UiTokens.color("LUEUR"))
