class_name Boot2D
extends Node
## Démarrage du Trône vacant 2D (`game/deux_d/boot_2d.tscn`, scène principale de l'appli 2D par
## la fonction d'export `deux_d`). Même partie que le jeu 3D (format, enveloppe, migrations),
## dans son propre emplacement : la 2D n'écrase jamais une partie 3D.
## Lancement normal : l'écran titre ([TitleScreen] sur [TitleBackdrop2D]) ; « Continuer » reprend
## la partie 2D, « Nouvelle partie » joue l'intro puis le prologue. Le menu du royaume ramène au
## titre. Options : `--depart=<data/debug_start>`, `--bot=<data/deux_d/bot>`, `--langue=en`.

## Images dessinées sous le noir avant de montrer un lieu [D].
const SETTLE_FRAMES: int = 4
## Images du lieu d'arrivée attendues au plus pendant le noir du voyage (puis on construit quand même).
const PRELOAD_MAX_FRAMES: int = 180
const SLOT: String = "partie_2d"
## Réglages de rendu propres à la 2D (60 images/s dès le niveau moyen, corps toujours nets).
const GRAPHICS: String = "res://data/deux_d/graphismes.json"

var options: LaunchOptions
var place: Place2D
var bot: Bot2D
var veil: ColorRect
var traveling: bool = false
var menu_layer: MenuLayer
var backdrop: TitleBackdrop2D
var title: TitleScreen
var title_layer: CanvasLayer
var cinematic: MotionPlayer
## Emplacement imposé (tests) ; vide = celui des options de lancement.
var slot_override: String = ""


func _ready() -> void:
	add_to_group("edition_2d")
	options = LaunchOptions.parse(Boot.launch_args())
	Graphics.tiers.change(DataFile.load_dict(GRAPHICS).get("tiers", {}))
	Graphics.setup(options.graphics, options.graphics_overrides)
	if not options.language.is_empty():
		I18n.set_language(options.language)
	Settings.language_changed.connect(_on_language_changed)
	# Sous-titres des sons importants : ils survivent au changement de lieu (porte du voyage).
	SoundCaptionBar.attach(self)
	if options.bot.is_empty() and options.debug_start.is_empty():
		show_title()
		return
	Saves.open(save_slot())
	if not options.bot.is_empty():
		var route := Bot2D.load_route(options.bot)
		Saves.reset(Boot.debug_state(str(route.get("depart", "prologue"))))
		# Le départ de debug est en mètres du lieu 3D : un parcours 2D peut poser le héros ailleurs.
		var start: Array = route.get("position", [])
		if start.size() == 2:
			Saves.state.position = Vector3(float(start[0]), 0.0, float(start[1]))
	else:
		Saves.reset(Boot.debug_state(options.debug_start))
		ChapterCards.mark_seen(Saves.state.flags)
	start_place()
	if options.perf_seconds > 0.0:
		var log_2d := PerfLog2D.new()
		log_2d.name = "MesurePerf"
		log_2d.boot = self
		log_2d.duration = options.perf_seconds
		add_child(log_2d)


## Écran titre : la partie 2D est ouverte pour « Continuer » (son lieu et son temps sur la carte).
func show_title() -> void:
	_clear()
	Saves.open(save_slot())
	title_layer = CanvasLayer.new()
	title_layer.name = "CoucheTitre"
	add_child(title_layer)
	backdrop = TitleBackdrop2D.create()
	title_layer.add_child(backdrop)
	var saved := MapLayout2D.load_place(Saves.state.place) if Saves.open_status == OK else null
	var place_name := ""
	if saved != null and not saved.id.is_empty():
		place_name = str(saved.place_data().get("nom", ""))
		place_name = saved.id if place_name.is_empty() else place_name
	title = TitleScreen.create(TitleModel.build(Saves.open_status, Saves.state, place_name))
	title.continue_requested.connect(continue_game)
	title.new_game_requested.connect(func() -> void:
		Saves.reset(Boot.new_game_state())
		play_intro())
	title_layer.add_child(title)


## Nouvelle partie : la cinématique d'ouverture du jeu (peinte, la même qu'en 3D), puis le prologue.
func play_intro() -> void:
	var id := str(TitleModel.data().get("intro", ""))
	if id.is_empty():
		start_place()
		return
	_clear()
	title_layer = CanvasLayer.new()
	title_layer.name = "CoucheCinematique"
	add_child(title_layer)
	cinematic = MotionPlayer.create(MotionReel.load_reel(id))
	cinematic.finished.connect(start_place, CONNECT_ONE_SHOT)
	title_layer.add_child(cinematic)


## « Continuer » : le lieu de la partie, avec le rappel de l'endroit où l'on en est.
func continue_game() -> void:
	start_place()
	if menu_layer != null:
		menu_layer.show_recap()


## Pose le lieu de la partie, le menu du royaume et (avec --bot) le bot du parcours.
func start_place() -> void:
	_clear()
	if not _enter_place():
		_missing_place()
		return
	menu_layer = MenuLayer.create(place)
	menu_layer.title_requested.connect(show_title)
	add_child(menu_layer)
	_reveal()
	if not options.bot.is_empty():
		ChapterCards.mark_seen(Saves.state.flags)
		bot = Bot2D.new()
		bot.name = "Bot2D"
		bot.setup(options.bot, self)
		add_child(bot)


## La partie renvoie à un lieu sans carte 2D (partie d'une autre édition, donnée absente) : un
## message clair sur l'écran titre au lieu d'un écran noir ; la partie n'est ni modifiée ni écrasée.
func _missing_place() -> void:
	var missing := Saves.state.place
	push_warning("Lieu 2D absent : %s" % missing)
	show_title()
	var note := Label.new()
	note.name = "LieuIntrouvable"
	note.text = I18n.t("Cette partie est à un endroit que cette version ne connaît pas : « %s ». Elle est gardée intacte.") % missing
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	note.offset_top = -120.0
	note.offset_bottom = -40.0
	note.add_theme_font_size_override("font_size", 28)
	note.add_theme_color_override("font_color", Color(1.0, 0.85, 0.6))
	note.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	note.add_theme_constant_override("outline_size", 8)
	title_layer.add_child(note)
	Saves.capture = Callable()


## Langue changée dans les réglages : la partie est gardée, le titre revient dans la langue.
func _on_language_changed() -> void:
	if place != null:
		Saves.save_now()
	show_title.call_deferred()


## Retire l'écran en cours (titre, cinématique ou lieu) ; la partie quittée a été sauvegardée.
func _clear() -> void:
	get_tree().paused = false
	Saves.capture = Callable()
	for node: Node in [place, menu_layer, title_layer]:
		if node != null and is_instance_valid(node):
			node.queue_free()
	place = null
	menu_layer = null
	title_layer = null
	title = null
	backdrop = null
	cinematic = null


func save_slot() -> String:
	if not slot_override.is_empty():
		return slot_override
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
	var early := PlacePreload2D.start(map)  # les peintures du lieu se chargent pendant le fondu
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
	var leaving := place.get_node_or_null("Sons") as PlaceSound2D
	if leaving != null:
		leaving.fade_out(UiTokens.duration("fondu_voyage"))
	var tension := place.get_node_or_null("Tension") as TensionLayer2D
	if tension != null:
		tension.fade_out(UiTokens.duration("fondu_voyage"))
	SoundCues.play_door(from, target, "ouvrir")
	await _fade(1.0)
	var waited := 0
	while not early.poll() and waited < PRELOAD_MAX_FRAMES:
		waited += 1
		await get_tree().process_frame
	place.queue_free()
	remove_child(place)
	_enter_place()
	if menu_layer != null:
		menu_layer.set_place(place)
	Saves.save_now()
	await _reveal()
	SoundCues.play_door(from, target, "fermer")
	traveling = false


## Montre le lieu neuf : il se dessine d'abord sous le noir (l'image longue de sa construction ne
## se voit pas), puis la caméra s'ouvre pendant le fondu.
func _reveal() -> void:
	_veil_node().color.a = 1.0
	for i in SETTLE_FRAMES:
		await get_tree().process_frame
	if place != null and is_instance_valid(place):
		place.scenes.arrive()
	await _fade(0.0)


func _veil_node() -> ColorRect:
	if veil == null:
		var layer := CanvasLayer.new()
		layer.layer = 20
		add_child(layer)
		veil = ColorRect.new()
		veil.color = Color(0, 0, 0, 0)
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(veil)
	veil.size = get_viewport().get_visible_rect().size
	return veil


func _fade(alpha: float) -> void:
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_veil_node(), "color:a", alpha, UiTokens.duration("fondu_voyage"))
	await tween.finished
