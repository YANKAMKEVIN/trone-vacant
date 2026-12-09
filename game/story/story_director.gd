class_name StoryDirector
extends Node
## Met en scène le récit dans un lieu : joue une [StoryScene] avec un [StoryRunner] et les écrans
## de la bible UI/UX (panneau de dialogue, choix, bandes de cinéma, bannières, historique), et
## offre le bouton contextuel près des déclencheurs du lieu (`data/recit/declencheurs/`).
##
## Pendant une scène : joystick, bouton contextuel et Kamé s'arrêtent, la caméra passe en plan
## sur l'épaule. À la fin : drapeau posé et sauvegarde ([signal scene_finished]).

signal scene_started(scene_id: String)
signal scene_finished(scene_id: String)
## Étape « evenement » : la mise en scène d'un lieu s'y branche ; la scène attend [method resume].
signal story_event(name: String, step: Dictionary)

var place: Place
var catalog: StoryCatalog = StoryCatalog.shared()
var runner: StoryRunner
var log: StoryLog = StoryLog.new()
var picker: ContextTarget = ContextTarget.new()
var triggers: Array[Dictionary] = []
## Déclencheur offert par le bouton contextuel (index dans [member triggers], -1 = aucun).
var offered: int = -1

var layer: CanvasLayer
var bars: CinemaBars
var banner: StoryBanner
var panel: DialoguePanel
var choices: ChoiceCards
var button: ContextButton
var history: StoryHistory
var _wait: float = 0.0
var _waiting_event: bool = false
var _inside: Dictionary = {}


func setup(target: Place) -> void:
	place = target
	triggers = StoryCatalog.triggers(place.layout.id)


func _ready() -> void:
	layer = CanvasLayer.new()
	layer.name = "Recit"
	layer.layer = 5
	add_child(layer)
	bars = _add(CinemaBars.new(), "Bandes")
	banner = _add(StoryBanner.new(), "Bannieres")
	button = _add(ContextButton.new(), "BoutonContextuel")
	button.pressed.connect(_on_button)
	panel = _add(DialoguePanel.new(), "Dialogue")
	panel.visible = false
	panel.advanced.connect(_next)
	panel.history_requested.connect(_open_history)
	choices = _add(ChoiceCards.new(), "Choix")
	choices.visible = false
	choices.chosen.connect(_on_chosen)
	history = _add(StoryHistory.new(), "Historique")


func _add(control: Control, node_name: String) -> Control:
	control.name = node_name
	layer.add_child(control)
	return control


func is_playing() -> bool:
	return runner != null


## Joue la scène [param scene_id] ; rend faux si elle est inconnue ou si une scène est en cours.
func play(scene_id: String) -> bool:
	if is_playing() or not catalog.has_scene(scene_id):
		if not catalog.has_scene(scene_id):
			push_error("Scène inconnue : %s" % scene_id)
		return false
	runner = StoryRunner.new(catalog.scene(scene_id), place.state.flags, log)
	_set_exploring(false)
	scene_started.emit(scene_id)
	_present(runner.start())
	return true


## Reprend la scène après une étape « evenement ».
func resume() -> void:
	if _waiting_event:
		_waiting_event = false
		_next()


func _next() -> void:
	if runner != null and runner.current_kind() != "choix":
		_present(runner.advance())


func _on_chosen(option: int) -> void:
	if runner != null:
		_present(runner.choose(option))


func _present(step: Dictionary) -> void:
	panel.visible = false
	if runner.finished:
		_end()
		return
	match StoryScene.kind_of(step):
		"dit":
			panel.show_line(catalog.display_name(str(step["dit"])), str(step.get("texte", "")))
		"choix":
			panel.visible = true
			choices.set_bottom(panel.box.position.y)
			choices.show_choices(step["choix"], bool(step.get("serment", false)))
		"objectif":
			banner.announce_objective(str(step["objectif"]))
			_next()
		"notification":
			banner.notify(str(step["notification"]), str(step.get("ton", "info")))
			_next()
		"cinematique":
			bars.set_shown(bool(step["cinematique"]))
			_next()
		"attendre":
			_wait = float(step["attendre"])
		"evenement":
			_waiting_event = true
			story_event.emit(str(step["evenement"]), step)


func _end() -> void:
	var finished_id := runner.scene.id
	runner = null
	panel.visible = false
	choices.visible = false
	if bars.shown:
		bars.set_shown(false)
	_set_exploring(true)
	place.flag_set.emit(runner_flag(finished_id))
	scene_finished.emit(finished_id)


static func runner_flag(scene_id: String) -> String:
	return "recit." + scene_id


## Exploration ([param on]) ou scène : commandes, Kamé, bannières et caméra.
func _set_exploring(on: bool) -> void:
	banner.paused = not on
	if place.stick != null:
		place.stick.set_enabled(on)
	if place.player != null:
		place.player.forced_input = Vector2.INF if on else Vector2.ZERO
	if place.camera_rig != null:
		place.camera_rig.set_dialogue(not on)
	if not on:
		offered = -1
		button.offer("")


func _process(delta: float) -> void:
	if _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_wait = 0.0
			_next()


func _physics_process(_delta: float) -> void:
	if is_playing() or place == null or place.player == null:
		return
	var at := Vector2(place.player.global_position.x, place.player.global_position.z)
	var positions: Array[Vector2] = []
	var radii: Array[float] = []
	var indices: Array[int] = []
	for i in triggers.size():
		var trigger := triggers[i]
		if not available(trigger):
			continue
		var spot := Vector2(trigger.position[0], trigger.position[1])
		var radius := float(trigger.get("rayon", 0.0))
		if trigger.get("auto", false):
			var inside := at.distance_to(spot) <= radius
			if inside and not _inside.get(i, false):
				_inside[i] = true
				play(str(trigger.recit))
				return
			_inside[i] = inside
			continue
		positions.append(spot)
		radii.append(radius)
		indices.append(i)
	var pick := picker.pick(at, place.player.facing, positions, radii)
	offered = indices[pick] if pick != -1 else -1
	button.offer(str(triggers[offered].get("verbe", "")) if offered != -1 else "")


## Vrai si le déclencheur [param trigger] peut servir (condition tenue, scène pas déjà vue).
func available(trigger: Dictionary) -> bool:
	var scene_id := str(trigger.get("recit", ""))
	if not catalog.has_scene(scene_id):
		return false
	if catalog.scene(scene_id).once and place.state.flags.get(runner_flag(scene_id), false):
		return false
	return StoryScene.holds(str(trigger.get("si", "")), place.state.flags)


## Agit sur le déclencheur offert (bouton contextuel, ou le bot).
func act() -> bool:
	if offered == -1 or is_playing():
		return false
	var trigger := triggers[offered]
	if place.player != null:
		var spot := Vector2(trigger.position[0], trigger.position[1])
		var at := Vector2(place.player.global_position.x, place.player.global_position.z)
		if at.distance_to(spot) > 0.05:
			place.player.set_facing(PlayerMotor.facing_yaw(spot - at))
	return play(str(trigger.recit))


## Identifiant du déclencheur offert ("" = aucun).
func offered_id() -> String:
	return str(triggers[offered].get("id", "")) if offered != -1 else ""


func _on_button() -> void:
	act()


func _open_history() -> void:
	history.open(log, catalog.display_name)
