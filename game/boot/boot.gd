extends Node
class_name Boot
## Point d'entrée : lit les options de lancement, règle les graphismes, puis montre l'écran
## titre (lancement normal) ou pose directement le lieu (`--depart`, `--bot`, `--recit`). Le bot,
## le bot des menus, les voyages entre lieux et la mesure de perf se branchent ici.

var options: LaunchOptions
var place: Place
var driver: BotDriver
## Voile noir des voyages entre lieux ([method travel]).
var veil: ColorRect
var menu_layer: MenuLayer
var backdrop: TitleBackdrop
var title: TitleScreen
## Cinématique en cours (intro d'une nouvelle partie), null sinon.
var cinematic: MotionPlayer
var warmup: ShaderWarmup
## Emplacement imposé (captures) ; vide = celui des options de lancement.
var slot_override: String = ""
## Options déjà choisies par un banc ; le lancement normal conserve son analyse de commande.
var options_override: LaunchOptions
var traveling: bool = false
var _queued_travel: Array[Dictionary] = []


func _ready() -> void:
	options = options_override if options_override != null else LaunchOptions.parse(launch_args())
	for arg in options.unknown:
		push_warning("Option de lancement inconnue : %s" % arg)
	Graphics.setup(options.graphics, options.graphics_overrides)
	if not options.language.is_empty():
		I18n.set_language(options.language)
	BattleScene.forced_difficulty = options.difficulty
	Settings.language_changed.connect(_on_language_changed)
	# Sous-titres des sons importants : la barre est au boot, elle survit aux voyages (sous le voile).
	SoundCaptionBar.attach(self)
	if not options.combat.is_empty():
		Saves.open("debug")
		_start_combat()
		return
	if options.bot.is_empty() and options.debug_start.is_empty() and options.story.is_empty():
		show_title()
		return
	if MenuBot.is_menu_route(options.bot):
		Saves.open(save_slot())
		Saves.reset(GameState.new())
		add_child(MenuBot.create(options.bot, self))
		show_title()
		return
	Saves.open(save_slot())
	if not options.debug_start.is_empty():
		Saves.reset(debug_state(options.debug_start))
		# Départ direct : on est déjà dans le chapitre, son carton ne s'impose pas.
		ChapterCards.mark_seen(Saves.state.flags)
	start_place()


func save_slot() -> String:
	return slot_override if not slot_override.is_empty() else options.save_slot()


## Écran titre sur la salle du trône ; la partie du joueur est ouverte pour « Continuer ».
func show_title() -> void:
	_clear()
	Saves.open(save_slot())
	backdrop = TitleBackdrop.create()
	add_child(backdrop)
	Graphics.apply_to_scene(backdrop)
	var layer := CanvasLayer.new()
	layer.name = "CoucheTitre"
	add_child(layer)
	var saved_place := RoomLayout.load_place(Saves.state.place) if Saves.open_status == OK else null
	var place_name := str(saved_place.data.get("nom", saved_place.id)) if saved_place != null else ""
	title = TitleScreen.create(TitleModel.build(Saves.open_status, Saves.state, place_name))
	title.continue_requested.connect(continue_game)
	title.new_game_requested.connect(func() -> void:
		Saves.reset(new_game_state())
		play_intro())
	layer.add_child(title)


## Nouvelle partie : la cinématique d'ouverture (`data/ui/titre.json`, « intro »), puis le
## prologue. Sans intro dans les données, le prologue part tout de suite.
func play_intro() -> void:
	var id := str(TitleModel.data().get("intro", ""))
	if id.is_empty():
		start_place()
		return
	_clear()
	var layer := CanvasLayer.new()
	layer.name = "CoucheCinematique"
	add_child(layer)
	cinematic = MotionPlayer.create(MotionReel.load_reel(id))
	cinematic.finished.connect(start_place, CONNECT_ONE_SHOT)
	layer.add_child(cinematic)


## « Continuer » : le lieu de la partie, avec le rappel de l'endroit où l'on en est.
func continue_game() -> void:
	start_place()
	if menu_layer != null:
		menu_layer.show_recap()


## Pose le lieu de la partie en cours, le menu du royaume, et (avec --bot) le bot du parcours.
func start_place() -> void:
	_clear()
	menu_layer = MenuLayer.create(null)
	menu_layer.title_requested.connect(show_title)
	add_child(menu_layer)
	if not _enter_place():
		get_tree().quit(1)
		return
	if not options.story.is_empty():
		place.story.play.call_deferred(options.story)
	if not options.bot.is_empty() and not MenuBot.is_menu_route(options.bot):
		driver = PadBot.new() if options.pad else BotDriver.new()
		driver.name = "Bot"
		driver.setup(options.bot, place)
		add_child(driver)
	if options.bot.is_empty() and DisplayServer.get_name() != "headless":
		# Shaders préparés derrière un voile (bug S24 : gels à la première apparition).
		warmup = ShaderWarmup.create(place)
		add_child(warmup)
		await warmup.finished
		warmup = null
	if options.perf_seconds > 0.0 and get_node_or_null("MesurePerf") == null:
		var probe := PerfProbe.new()
		probe.name = "MesurePerf"
		probe.duration = options.perf_seconds
		add_child(probe)


## Langue changée dans les réglages : la partie est sauvegardée, puis l'écran titre revient,
## reconstruit dans la nouvelle langue (les textes déjà affichés ne se traduisent pas sur place).
func _on_language_changed() -> void:
	if place != null:
		Saves.save_now()
	show_title.call_deferred()


## Retire l'écran en cours (titre ou lieu) ; la partie quittée a été sauvegardée avant.
func _clear() -> void:
	get_tree().paused = false
	Saves.capture = Callable()
	for node: Node in [warmup, place, menu_layer, backdrop, title.get_parent() if title != null else null,
			cinematic.get_parent() if cinematic != null and is_instance_valid(cinematic) else null]:
		if node != null and is_instance_valid(node):
			node.queue_free()
	place = null
	warmup = null
	menu_layer = null
	backdrop = null
	title = null
	cinematic = null


## Pose le lieu de la partie (Saves.state) et branche sauvegarde et voyages.
func _enter_place() -> bool:
	place = Place.create(Saves.state)
	if place == null:
		return false
	place.climate_override = options.climate
	# Plans du voyage pour une personne seulement : le bot et les débuts de débogage vont droit.
	place.shots_enabled = options.bot.is_empty() and DisplayServer.get_name() != "headless"
	add_child(place)
	Graphics.apply_to_scene(place)
	if not options.bot.is_empty():
		var field := place.get_node("Rencontres") as EncounterField
		field.bot_defense = options.defense if not options.defense.is_empty() else "parade"
	Saves.capture = place.capture
	place.flag_set.connect(func(_flag: String) -> void: Saves.save_now())
	place.travel_requested.connect(travel)
	if driver != null:
		driver.place = place
	if menu_layer != null:
		menu_layer.set_place(place)
	return true


## Voyage demandé par une scène (étape « lieu ») : fondu au noir, nouveau lieu, sauvegarde,
## fondu d'ouverture. L'éclairage (fête, nuit, aube) suit dans les drapeaux de la partie.
func travel(step: Dictionary) -> void:
	if traveling:
		_queued_travel.append(step.duplicate(true))
		return
	var state := Saves.state
	step = RegionStory.redirect(step, state.flags, state.place, state.moment)
	if step.get("a_pied", false):
		Saves.save_now()
		return
	if step.get("sur_place", false) and str(step["lieu"]) == state.place:
		await _slip(step)
		return
	traveling = true
	place.capture(state)
	var at: Array = step.get("position", [0.0, 0.0])
	var from_place := state.place
	state.place = str(step["lieu"])
	state.position = Vector3(float(at[0]), 0.0, float(at[1]))
	state.yaw = float(step.get("orientation", 0.0))
	if step.has("eclairage"):
		state.flags[Place.LIGHTING_FLAG] = str(step["eclairage"])
	if step.has("moment"):
		state.moment = str(step["moment"])
	# Destination et fin du récit forment le même point de reprise, avant toute attente.
	# Le callback reste valide pour les notifications de mise en arrière-plan.
	Saves.capture = func(_target: GameState) -> void: pass
	Saves.save_now()
	place.story.set_physics_process(false)
	place.stick.set_enabled(false)
	place.player.forced_input = Vector2.ZERO
	menu_layer.visible = false
	place.get_node("Rencontres").set_physics_process(false)
	# Seuil : on regarde là où l'on va avant le fondu (voie C, lot C3).
	await place.shots.play_threshold(str(step["lieu"]))
	SoundCues.play_door(from_place, state.place, "ouvrir")
	place.fade_out_sounds(UiTokens.duration("fondu_voyage"))
	await _fade(1.0)
	var old := place
	remove_child(old)
	old.queue_free()
	if not _enter_place():
		push_error("Voyage impossible vers %s" % state.place)
		return
	Saves.save_now()
	await _fade(0.0)
	SoundCues.play_door(from_place, state.place, "fermer")
	traveling = false
	menu_layer.visible = true
	if not _queued_travel.is_empty():
		travel.call_deferred(_queued_travel.pop_front())


## Passage à l'intérieur du même lieu (Racines-chemins) : fondu, le héros est de l'autre côté.
func _slip(step: Dictionary) -> void:
	traveling = true
	place.player.forced_input = Vector2.ZERO
	place.stick.set_enabled(false)
	await _fade(1.0)
	place.put_hero(Vector2(step.position[0], step.position[1]), float(step.get("orientation", 0.0)))
	Saves.save_now()
	await _fade(0.0)
	place.stick.set_enabled(true)
	traveling = false


func _fade(alpha: float) -> void:
	if veil == null:
		var layer := CanvasLayer.new()
		layer.name = "Voile"
		layer.layer = 20
		add_child(layer)
		veil = ColorRect.new()
		veil.color = Color(0, 0, 0, 0)
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veil.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		layer.add_child(veil)
	veil.size = get_viewport().get_visible_rect().size
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(veil, "color:a", alpha, UiTokens.duration("fondu_voyage"))
	await tween.finished


## Partie neuve : le début du prologue (`data/ui/titre.json`, « nouvelle_partie_depart »).
static func new_game_state() -> GameState:
	var start := str(TitleModel.data().get("nouvelle_partie_depart", ""))
	return debug_state(start) if not start.is_empty() else GameState.new()


## Fichier d'options déposé sur le téléphone par `tools/profile_device.sh` (APK debug seulement).
const LAUNCH_FILE: String = "user://lancement.txt"


## Arguments utiles : ceux après `--` (ordinateur), ceux du moteur qui sont à nous, et, dans un
## APK debug, ceux de [constant LAUNCH_FILE].
static func launch_args() -> PackedStringArray:
	var args := OS.get_cmdline_user_args()
	var extra := Array(OS.get_cmdline_args())
	if OS.is_debug_build() and FileAccess.file_exists(LAUNCH_FILE):
		extra.append_array(FileAccess.get_file_as_string(LAUNCH_FILE).split(" ", false))
	for arg: String in extra:
		arg = arg.strip_edges()
		if LaunchOptions.is_ours(arg) and not args.has(arg):
			args.append(arg)
	return args


## Partie neuve d'un départ direct (`data/debug_start/<nom>.json`).
static func debug_state(start_name: String) -> GameState:
	var data := DataFile.load_dict("res://data/debug_start/%s.json" % start_name)
	return GameState.from_dict(data)


## Bilan des défenses du bot (« , 5 parades parfaites… ») pour le journal de la CI.
func _defense_summary(results: Dictionary) -> String:
	var counts := {}
	for d: Dictionary in results.get("decisions", []):
		if d.has("defense"):
			counts[d["defense"]] = int(counts.get(d["defense"], 0)) + 1
	return "" if counts.is_empty() else " ; défenses %s" % JSON.stringify(counts)


## Jalon combat : la rencontre demandée, rejouée à chaque fin (validation sur téléphone).
## Avec --bot, l'IA joue l'équipe et le jeu quitte à la fin (0 si le combat s'est terminé).
func _start_combat() -> void:
	if not BattleCatalog.shared().encounters.has(options.combat):
		push_error("Rencontre inconnue : %s" % options.combat)
		get_tree().quit(1)
		return
	var bot := not options.bot.is_empty()
	# À la manette, le combat se joue comme par une personne ([PadCombatBot]) : pas d'IA d'équipe.
	var measuring := options.perf_seconds > 0.0 and not bot
	var autoplay := (bot and not options.pad) or measuring
	var scene := BattleScene.create(options.combat, randi() if not bot else 1, "normal",
		autoplay, 4.0 if autoplay and not measuring else 1.0)
	scene.bot_defense = options.defense if autoplay else ""
	var pad_bot: PadCombatBot = PadCombatBot.create(scene) if bot and options.pad else null
	scene.finished.connect(func(results: Dictionary) -> void:
		if bot:
			print("Combat %s : %s en %d tours%s%s ; difficulté %s" % [options.combat, results["resultat"],
				results["tours"], _defense_summary(results), pad_bot.summary() if pad_bot != null else "",
				results.get("difficulte", "")])
			get_tree().quit(0 if results["resultat"] in ["victoire", "defaite"] else 1)
			return
		scene.queue_free()
		_start_combat())
	add_child(scene)
	if pad_bot != null:
		add_child(pad_bot)
	# Mesure de fluidité d'un combat (tools/profile_device.sh --combat) : l'IA joue l'équipe à
	# vitesse normale, la mesure commence avec l'affrontement (cuisson des gestes comprise).
	if measuring and get_node_or_null("MesurePerf") == null:
		var probe := PerfProbe.new()
		probe.name = "MesurePerf"
		probe.duration = options.perf_seconds
		probe.warmup = 0.0
		add_child(probe)
