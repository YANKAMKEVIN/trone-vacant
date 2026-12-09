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
	if not options.bot.is_empty():
		var driver := BotDriver.new()
		driver.name = "Bot"
		driver.setup(options.bot, place)
		add_child(driver)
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
