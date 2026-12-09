extends Node
class_name Boot
## Point d'entrée : lit les options de lancement, règle les graphismes, ouvre la sauvegarde
## et pose le lieu de la partie. Le bot et la mesure de perf se branchent ici.

var options: LaunchOptions
var place: Place


func _ready() -> void:
	options = LaunchOptions.parse(launch_args())
	for arg in options.unknown:
		push_warning("Option de lancement inconnue : %s" % arg)
	Graphics.setup(options.graphics)
	if not options.combat.is_empty():
		Saves.open("debug")
		_start_combat()
		return
	Saves.open(options.save_slot())
	if not options.debug_start.is_empty():
		Saves.reset(debug_state(options.debug_start))
	place = Place.create(Saves.state)
	if place == null:
		get_tree().quit(1)
		return
	add_child(place)
	Graphics.apply_to_scene(place)
	Saves.capture = place.capture
	place.flag_set.connect(func(_flag: String) -> void: Saves.save_now())
	if not options.story.is_empty():
		place.story.play.call_deferred(options.story)
	if not options.bot.is_empty():
		var driver := BotDriver.new()
		driver.name = "Bot"
		driver.setup(options.bot, place)
		add_child(driver)
	if options.bot.is_empty() and DisplayServer.get_name() != "headless":
		# Shaders préparés derrière un voile (bug S24 : gels à la première apparition).
		var warmup := ShaderWarmup.create(place)
		add_child(warmup)
		await warmup.finished
	if options.perf_seconds > 0.0:
		var probe := PerfProbe.new()
		probe.name = "MesurePerf"
		probe.duration = options.perf_seconds
		add_child(probe)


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


## Jalon combat : la rencontre demandée, rejouée à chaque fin (validation sur téléphone).
## Avec --bot, l'IA joue l'équipe et le jeu quitte à la fin (0 si le combat s'est terminé).
func _start_combat() -> void:
	if not BattleCatalog.shared().encounters.has(options.combat):
		push_error("Rencontre inconnue : %s" % options.combat)
		get_tree().quit(1)
		return
	var autoplay := not options.bot.is_empty()
	var scene := BattleScene.create(options.combat, randi() if not autoplay else 1, "normal",
		autoplay, 4.0 if autoplay else 1.0)
	scene.finished.connect(func(results: Dictionary) -> void:
		if autoplay:
			print("Combat %s : %s en %d tours" % [options.combat, results["resultat"], results["tours"]])
			get_tree().quit(0 if results["resultat"] in ["victoire", "defaite"] else 1)
			return
		scene.queue_free()
		_start_combat())
	add_child(scene)
