class_name PadBot
extends BotDriver
## Le bot à la manette (`--bot=<parcours> --manette`, docs/tech/manette.md) : le même parcours que
## [BotDriver], mais chaque geste est un événement de manette ([PadPresses]) : stick gauche pour
## marcher, A sur le bouton d'action et sur les répliques, croix puis A sur les cartes de choix,
## A pour montrer puis passer un carton. Il ne pose jamais [member Player.forced_input] : Kamé
## lit le stick comme une vraie manette. Les écrans du foyer, de l'armée et du voyage gardent les
## gestes de [BotDriver] (le parcours de la salle du trône n'en a pas).

var pad: PadPresses = PadPresses.new()
## Boutons pressés, pour le rapport.
var presses: Dictionary = {}


func _physics_process(delta: float) -> void:
	if pad.busy():
		elapsed += delta
		pad.step()
		return
	super(delta)


func _steer(stick: Vector2, _run: bool) -> void:
	place.player.forced_input = Vector2.INF
	pad.left_stick(stick)


func _stop() -> void:
	place.player.forced_input = Vector2.INF
	pad.left_stick(Vector2.ZERO)


func _act() -> void:
	_tap("a")


func _advance_line() -> void:
	_tap("a")


## La première carte est tenue d'emblée : la croix descend jusqu'à [param option], A l'allume,
## A la valide.
func _choose(option: int) -> void:
	for i in option:
		_tap("bas")
	_tap("a")
	_tap("a")


func _skip_motion(motion: MotionPlayer) -> void:
	if motion.skip_button.visible or not motion.done:
		_tap("a")


func _tap(button: String) -> void:
	presses[button] = int(presses.get(button, 0)) + 1
	pad.tap(button)


func _finish(reason: String = "") -> void:
	pad.release_all()
	print("BOT MANETTE boutons %s ; appareil %s" % [JSON.stringify(presses), Manette.device.kind])
	if not Manette.is_pad() and reason.is_empty():
		reason = "la manette n'a jamais été reconnue"
	super(reason)
