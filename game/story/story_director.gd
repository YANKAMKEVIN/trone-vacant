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
## Une réplique (« dit ») ou un choix est montré : la mise en scène 3D le filme ([DialogueStaging]).
signal line_presented(step: Dictionary)

## Titre du jeu, affiché par l'étape « evenement »: « titre » (traduit : I18n.t("Le Trône vacant")).
const GAME_TITLE: String = "Le Trône vacant"

## Lieu 3D (null dans le jeu 2D) ; le récit passe par [member host].
var place: Place
## Le lieu vu par le récit ([StoryHost]) : 3D ([PlaceStoryHost]) ou 2D ([Place2DStoryHost]).
var host: StoryHost
## Chapitres déjà achevés au début de la scène (le jingle ne sonne qu'à un nouvel achèvement).
var _chapters_done: Array = []
var catalog: StoryCatalog = StoryCatalog.shared()
var runner: StoryRunner
var log: StoryLog = StoryLog.new()
var picker: ContextTarget = ContextTarget.new()
var triggers: Array[Dictionary] = []
## Répliques en marchant du lieu ([WalkingLines], voie C, lot C4).
var walking: Array[Dictionary] = []
## Déclencheur offert par le bouton contextuel (index dans [member triggers], -1 = aucun).
var offered: int = -1

var layer: CanvasLayer
var bars: CinemaBars
var banner: StoryBanner
var panel: DialoguePanel
var choices: ChoiceCards
var button: ContextButton
var history: StoryHistory
var title: PlaceTitle
var combat: StoryBattle
var cast: StoryCast
var staging: DialogueStaging
var card: StoryCard
var dream: StoryDream
var subtitle: WalkingSubtitle
## Cinématique en motion design en cours ([CinematicGate]), null sinon.
var motion: MotionPlayer
var _wait: float = 0.0
var _waiting_event: bool = false
var _inside: Dictionary = {}


func setup(target: Place) -> void:
	place = target
	setup_host(PlaceStoryHost.new(target))


## Branche le récit sur un lieu quelconque ([StoryHost]) ; [param place_triggers] remplace les
## déclencheurs du lieu (le jeu 2D les replace sur ses cartes).
func setup_host(target: StoryHost, place_triggers: Variant = null) -> void:
	host = target
	if place_triggers is Array:
		triggers.assign(place_triggers)
	else:
		triggers = StoryCatalog.triggers(host.place_id())
	walking = WalkingLines.for_place(host.place_id())


## Ajoute un déclencheur sans scène : [param action] est appelé quand le joueur agit (cachettes,
## récolte) ; [param condition], s'il est donné, dit s'il est offert.
func add_action(id: String, at: Vector2, radius: float, verb: String, action: Callable,
		condition: Callable = Callable()) -> void:
	var trigger := {"id": id, "position": [at.x, at.y], "rayon": radius, "verbe": verb,
		"action": action}
	if condition.is_valid():
		trigger["si_action"] = condition
	triggers.append(trigger)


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
	panel.visibility_changed.connect(_duck_for_dialogue)
	choices = _add(ChoiceCards.new(), "Choix")
	choices.visible = false
	choices.chosen.connect(_on_chosen)
	history = _add(StoryHistory.new(), "Historique")
	DialogueAids.attach(self)
	title = _add(PlaceTitle.new(), "NomDuLieu")
	card = _add(StoryCard.new(), "Carton")
	dream = _add(StoryDream.new(), "Reve")
	subtitle = _add(WalkingSubtitle.new(), "EnMarchant")
	if host != null and host.casts_3d():
		cast = StoryCast.attach(self)
		staging = DialogueStaging.attach(self)
		preload("res://game/story/performance_face_cue.gd").attach(self)
	combat = StoryBattle.attach(self)
	_arrive.call_deferred()


## La musique et les ambiances s'effacent tant que la boîte de réplique est visible (`ducking.json`).
func _duck_for_dialogue() -> void:
	Audio.set_duck("dialogue", panel.is_visible_in_tree())


func _exit_tree() -> void:
	if Audio != null and Audio.duck != null:
		Audio.set_duck("dialogue", false)


## À l'arrivée : plan de découverte, nom du lieu (bible UI/UX, gardé pendant la scène), scène d'arrivée.
func _arrive() -> void:
	if host == null:
		return
	await CinematicGate.play_chapter_card(self)
	if not is_inside_tree():
		return
	# Première venue : la caméra découvre le paysage avant le nom du lieu (voie C, lot C3).
	await host.play_arrival()
	if not is_inside_tree():
		return
	var name_text := str(host.place_data().get("nom", ""))
	if not name_text.is_empty():
		title.show_place(name_text, str(host.place_data().get("contexte", "")))
	var pending: Variant = host.state.flags.get(StoryRunner.RESUME_FLAG, {})
	if pending is Dictionary and catalog.has_scene(str(pending.get("scene", ""))):
		var scene_id := str(pending.scene)
		if RegionStory.stands_for(host.place_id(), catalog.scene(scene_id).place):
			play(scene_id)
			return
	for trigger in triggers:
		if trigger.get("arrivee", false) and available(trigger):
			play(str(trigger.recit))
			title.keep_until(scene_finished)
			return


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
	_chapters_done = MusicCues.finished_ids(host.state.flags)
	runner = StoryRunner.new(catalog.scene(scene_id), host.state.flags, log, true)
	subtitle.hide_now()
	_set_exploring(false)
	set_meta("prises_vues", {})
	scene_started.emit(scene_id)
	var first := runner.start()
	preload("res://game/story/scene_moment_3d.gd").restore(self)
	ScenePerformance.restore(self, scene_id)
	CastWalk3D.restore(self, scene_id)
	bars.set_shown(runner.cinematic)
	_waiting_event = host.play_opening(scene_id, _open.bind(first))
	if not _waiting_event:
		_present(first)
	return true


## Première réplique, après l'ouverture filmée.
func _open(first: Dictionary) -> void:
	_waiting_event = false
	if runner != null:
		_present(first)


## Reprend la scène après une étape « evenement ».
func resume() -> void:
	if _waiting_event:
		_waiting_event = false
		_next()


## Une vision montre la didascalie suivante. Le runner la consigne dans l'historique, sans
## l'afficher une deuxième fois sur le village. La 2D et les mouvements réduits la lisent normalement.
func resume_visualized(spoken_only: bool = false) -> void:
	if not _waiting_event or runner == null:
		return
	_waiting_event = false
	var step := runner.advance()
	if StoryScene.kind_of(step) == "dit" and StageDirection.covers(str(step.get("texte", ""))):
		step = runner.advance()
	elif spoken_only and StoryScene.kind_of(step) == "dit":
		step = step.duplicate(true)
		step["texte_visible"] = StageDirection.after_leading_action(str(step.get("texte", "")))
	_present(step)


## Reprend la scène à la prochaine image, après un point de reprise (utilisé par [StoryEventRouter]).
func resume_later() -> void:
	runner.checkpoint_after_event()
	resume.call_deferred()


func _next() -> void:
	if runner != null and not _waiting_event and runner.current_kind() != "choix":
		_present(runner.advance())


func _on_chosen(option: int) -> void:
	if runner != null:
		_present(runner.choose(option))


func _present(step: Dictionary) -> void:
	var shown: Dictionary = get_meta("prises_vues", {})
	if host.casts_3d() and shown.has(str(step.get("action_montree_par", ""))) and not StageDirection.covers(str(step.get("texte", ""))):
		step = step.duplicate(true)
		step["texte_visible"] = StageDirection.after_leading_action(str(step.get("texte", "")))
	panel.visible = false
	if StoryScene.kind_of(step) == "lieu":
		# La scène est finie ; Kamé part pour le lieu suivant (voyage mené par le jeu).
		_end(false)
		host.travel(step)
		return
	if runner.finished:
		_end()
		return
	if StoryScene.kind_of(step) in ["dit", "choix"]:
		line_presented.emit(step)
	match StoryScene.kind_of(step):
		"dit":
			panel.show_line(catalog.display_name(str(step["dit"])),
				StoryText.fill(str(step.get("texte_visible", step.get("texte", ""))), host.state.flags,
					func(id: String) -> String: return StoryText.person(id, catalog)))
		"choix":
			panel.visible = not bool(step.get("sans_panneau", false))
			choices.set_bottom(panel.box.position.y)
			choices.show_choices(step["choix"], bool(step.get("serment", false)))
		"objectif":
			banner.announce_objective(I18n.shown(str(step["objectif"])))
			_next()
		"notification":
			var text := StoryText.fill(str(step["notification"]), host.state.flags,
				func(id: String) -> String: return StoryText.person(id, catalog))
			banner.notify(text, str(step.get("ton", "info")))
			_next()
		"cinematique":
			bars.set_shown(bool(step["cinematique"]))
			_next()
		"attendre":
			_wait = float(step["attendre"])
		"evenement":
			_waiting_event = true
			_on_event(str(step["evenement"]), step)


## Étape « evenement » : aiguillée vers son spécialiste ([StoryEventRouter]).
func _on_event(event: String, step: Dictionary) -> void:
	StoryEventRouter.route(self, event, step)


func _end(save: bool = true) -> void:
	set_meta("prises_vues", {})
	var finished_id := runner.scene.id
	ScenePerformance.forget(self, finished_id)
	CastWalk3D.forget(self, finished_id)
	runner = null
	panel.visible = false
	choices.visible = false
	if bars.shown:
		bars.set_shown(false)
	SceneReturn.apply(self, finished_id)
	_set_exploring(true)
	if save:
		host.flag_set(runner_flag(finished_id))
	if not MusicCues.just_finished(_chapters_done, host.state.flags).is_empty():
		MusicCues.play_jingle()  # un chapitre vient de s'achever dans cette scène
	scene_finished.emit(finished_id)


static func runner_flag(scene_id: String) -> String:
	return "recit." + scene_id


## Exploration ([param on]) ou scène : commandes, Kamé, bannières et caméra.
func _set_exploring(on: bool) -> void:
	banner.paused = not on
	if host != null:
		host.set_exploring(on)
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
	if is_playing() or host == null or not host.has_player():
		return
	var at := host.player_at()
	_walk(at)
	var positions: Array[Vector2] = []
	var radii: Array[float] = []
	var indices: Array[int] = []
	for i in triggers.size():
		var trigger := triggers[i]
		if not available(trigger):
			continue
		var spot := Vector2(trigger.position[0], trigger.position[1])
		var radius := float(trigger.get("rayon", 0.0))
		if trigger.get("arrivee", false):
			continue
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
	var pick := picker.pick(at, host.player_facing(), positions, radii)
	offered = indices[pick] if pick != -1 else -1
	button.offer(str(triggers[offered].get("verbe", "")) if offered != -1 else "")


## Réplique en marchant près de [param at], une à la fois, gardée dans l'historique.
func _walk(at: Vector2) -> void:
	if walking.is_empty() or subtitle.is_showing():
		return
	var line := WalkingLines.next_line(walking, at, host.state.flags)
	if line.is_empty():
		return
	host.state.flags[WalkingLines.said_flag(String(line.id))] = true
	var speaker := catalog.display_name(String(line.get("dit", "kame")))
	log.add(speaker, String(line.texte))
	subtitle.say(speaker, String(line.texte), WalkingLines.duration(line))


## Vrai si le déclencheur [param trigger] peut servir (condition tenue, scène pas déjà vue).
func available(trigger: Dictionary) -> bool:
	if trigger.has("action"):
		return (trigger.get("si_action", Callable()) as Callable).call() if trigger.has("si_action") else true
	var scene_id := str(trigger.get("recit", ""))
	if not catalog.has_scene(scene_id):
		return false
	if catalog.scene(scene_id).once and host.state.flags.get(runner_flag(scene_id), false):
		return false
	return StoryScene.holds(str(trigger.get("si", "")), host.state.flags)


## Agit sur le déclencheur offert (bouton contextuel, ou le bot).
func act() -> bool:
	if offered == -1 or is_playing():
		return false
	var trigger := triggers[offered]
	if host.has_player() and not trigger.has("action"):
		host.face(Vector2(trigger.position[0], trigger.position[1]))
	if trigger.has("action"):
		(trigger.action as Callable).call()
		return true
	return play(str(trigger.recit))


## Identifiant du déclencheur offert ("" = aucun).
func offered_id() -> String:
	return str(triggers[offered].get("id", "")) if offered != -1 else ""


func _on_button() -> void:
	act()

