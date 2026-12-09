class_name MenuBot
extends Node
## Bot des menus (`--bot=menus`, `data/bot/menus.json`) : il traverse l'écran titre, le menu
## du royaume et les Réglages avec de **vrais touchers** (événements d'écran injectés au centre
## des boutons, donc les zones tactiles et l'ordre des calques sont testés), attend la fin des
## animations, puis vérifie l'effet de chaque étape. Il quitte avec 0 (réussi) ou 1 (échec) et
## écrit « BOT RÉUSSI » / « BOT ÉCHEC » comme le bot des parcours (`tools/bot.sh`).

signal finished(report: Dictionary)

const SETTINGS_PATH: String = "user://reglages_bot.json"
## Images entre l'appui et le relâchement d'un toucher.
const HOLD_FRAMES: int = 3

var boot: Boot
var steps: Array = []
var timeout_s: float = 90.0
var quit_on_finish: bool = true
var report: Dictionary = {}
var index: int = 0
var problems: Array[String] = []
var _elapsed: float = 0.0
var _phase: String = "act"
var _wait_s: float = 0.0


static func is_menu_route(route_id: String) -> bool:
	if route_id.is_empty() or not FileAccess.file_exists("res://data/bot/%s.json" % route_id):
		return false
	return DataFile.load_dict("res://data/bot/%s.json" % route_id).get("kind", "") == "menus"


static func create(route_id: String, target: Boot) -> MenuBot:
	var bot := MenuBot.new()
	bot.name = "BotMenus"
	bot.boot = target
	var data := DataFile.load_dict("res://data/bot/%s.json" % route_id)
	bot.steps = data.get("steps", [])
	bot.timeout_s = float(data.get("timeout_s", 90.0))
	DirAccess.remove_absolute(SETTINGS_PATH)
	Settings.open(SETTINGS_PATH)
	return bot


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if not report.is_empty():
		return
	_elapsed += delta
	if _elapsed > timeout_s:
		problems.append("délai dépassé à l'étape %d (%s)" % [index, _phase])
		_finish()
		return
	if index >= steps.size():
		_finish()
		return
	if _phase != "touching" and _read_story():
		return
	var step: Dictionary = steps[index]
	match _phase:
		"act":
			var target: String = step.get("toucher", "")
			if target.is_empty():
				_phase = "wait"
			else:
				var control := MenuBotTargets.find(boot, target)
				if control == null:
					return
				_phase = "touching"
				MenuBotTargets.reveal(control)
				_touch(control)
		"wait":
			if MenuBotTargets.reached(boot, str(step.get("attendre", ""))):
				_wait_s += delta
				if _wait_s >= 0.1:
					_check(str(step.get("verifier", "")))
					index += 1
					_phase = "act"
					_wait_s = 0.0


## Une scène du récit joue (arrivée dans le prologue) : le bot lit chaque réplique et prend le
## premier choix, comme le bot des parcours ; le bouton du menu revient ensuite.
func _read_story() -> bool:
	var place := boot.place
	if place == null or not is_instance_valid(place) or place.story == null or not place.story.is_playing():
		return false
	var story := place.story
	if story.choices.visible and story.choices.confirm != null:
		story.choices.tap(0)
		story.choices.tap(0)
	elif story.panel.visible:
		story.panel.tap()
	return true


func _touch(control: Control) -> void:
	for i in 2:
		await get_tree().process_frame
	var at := control.get_viewport().get_final_transform() * (control.get_global_transform_with_canvas() * (control.size / 2.0))
	var down := InputEventScreenTouch.new()
	down.position = at
	down.pressed = true
	Input.parse_input_event(down)
	for i in HOLD_FRAMES:
		await get_tree().process_frame
	var up := InputEventScreenTouch.new()
	up.position = at
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().process_frame
	_phase = "wait"


func _check(rule: String) -> void:
	if rule.is_empty():
		return
	var problem := MenuBotTargets.check(boot, rule)
	if not problem.is_empty():
		problems.append("étape %d : %s" % [index, problem])


func _finish() -> void:
	report = {
		"ok": problems.is_empty() and index >= steps.size(),
		"route": "menus",
		"steps": index,
		"seconds": snappedf(_elapsed, 0.01),
		"problems": problems,
	}
	print(("BOT RÉUSSI " if report.ok else "BOT ÉCHEC ") + JSON.stringify(report))
	finished.emit(report)
	if quit_on_finish:
		get_tree().paused = false
		get_tree().quit(0 if report.ok else 1)
