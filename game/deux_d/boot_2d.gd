class_name Boot2D
extends Node
## Démarrage du Trône vacant 2D (`game/deux_d/boot_2d.tscn`, scène principale de l'appli 2D par
## la fonction d'export `deux_d`). Même partie que le jeu 3D (format, enveloppe, migrations),
## dans son propre emplacement : la 2D n'écrase jamais une partie 3D.
## Options : `--depart=<data/debug_start>`, `--bot=<data/deux_d/bot>`, `--langue=en`.

const SLOT: String = "partie_2d"

var options: LaunchOptions
var place: Place2D
var bot: Bot2D
var veil: ColorRect
var traveling: bool = false


func _ready() -> void:
	options = LaunchOptions.parse(Boot.launch_args())
	Graphics.setup(options.graphics, options.graphics_overrides)
	if not options.language.is_empty():
		I18n.set_language(options.language)
	Saves.open(save_slot())
	if not options.bot.is_empty():
		var route := Bot2D.load_route(options.bot)
		Saves.reset(Boot.debug_state(str(route.get("depart", "prologue"))))
	elif not options.debug_start.is_empty():
		Saves.reset(Boot.debug_state(options.debug_start))
		ChapterCards.mark_seen(Saves.state.flags)
	elif not Saves.has_game():
		Saves.reset(Boot.new_game_state())
	if not _enter_place():
		push_error("Lieu 2D absent : %s" % Saves.state.place)
		return
	if not options.bot.is_empty():
		ChapterCards.mark_seen(Saves.state.flags)
		bot = Bot2D.new()
		bot.name = "Bot2D"
		bot.setup(options.bot, self)
		add_child(bot)


func save_slot() -> String:
	if not options.bot.is_empty():
		return "bot_2d"
	if not options.debug_start.is_empty():
		return "debug_2d"
	return SLOT


func _enter_place() -> bool:
	place = Place2D.create(Saves.state)
	if place == null:
		return false
	add_child(place)
	Saves.capture = place.capture
	place.flag_set.connect(func(_flag: String) -> void: Saves.save_now())
	place.travel_requested.connect(travel)
	return true


## Voyage demandé par une scène (étape « lieu ») : fondu, carte suivante, sauvegarde.
## Un lieu sans carte 2D arrête le voyage (la tranche jouable s'arrête là).
func travel(step: Dictionary) -> void:
	if traveling:
		return
	var target := str(step.get("lieu", ""))
	if not MapLayout2D.exists(target):
		push_warning("Pas encore de carte 2D pour %s : fin de la tranche jouable." % target)
		Saves.save_now()
		return
	traveling = true
	var state := Saves.state
	var from := place.layout.id
	place.capture(state)
	var map := MapLayout2D.load_place(target)
	var at := map.to_m(map.arrival(from, step.get("position")))
	state.place = target
	state.position = Vector3(at.x, 0.0, at.y)
	state.yaw = float(step.get("orientation", 0.0))
	if step.has("eclairage"):
		state.flags[Place.LIGHTING_FLAG] = str(step["eclairage"])
	if step.has("moment"):
		state.moment = str(step["moment"])
	Saves.capture = func(_target: GameState) -> void: pass
	Saves.save_now()
	place.story.set_physics_process(false)
	await _fade(1.0)
	place.queue_free()
	remove_child(place)
	_enter_place()
	Saves.save_now()
	await _fade(0.0)
	traveling = false


func _fade(alpha: float) -> void:
	if veil == null:
		var layer := CanvasLayer.new()
		layer.layer = 20
		add_child(layer)
		veil = ColorRect.new()
		veil.color = Color(0, 0, 0, 0)
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(veil)
	veil.size = get_viewport().get_visible_rect().size
	var tween := create_tween()
	tween.tween_property(veil, "color:a", alpha, UiTokens.duration("fondu_voyage"))
	await tween.finished
