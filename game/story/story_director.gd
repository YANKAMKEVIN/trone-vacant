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

## Titre du jeu, affiché par l'étape « evenement »: « titre » (fin du prologue).
## Titre du jeu (traduit à l'affichage ; la table `_code.json` le garde : I18n.t("Le Trône vacant")).
const GAME_TITLE: String = "Le Trône vacant"

## Lieu 3D (null dans le jeu 2D) ; le récit passe par [member host].
var place: Place
## Le lieu vu par le récit ([StoryHost]) : 3D ([PlaceStoryHost]) ou 2D ([Place2DStoryHost]).
var host: StoryHost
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
	panel.history_requested.connect(_open_history)
	choices = _add(ChoiceCards.new(), "Choix")
	choices.visible = false
	choices.chosen.connect(_on_chosen)
	history = _add(StoryHistory.new(), "Historique")
	title = _add(PlaceTitle.new(), "NomDuLieu")
	card = _add(StoryCard.new(), "Carton")
	dream = _add(StoryDream.new(), "Reve")
	subtitle = _add(WalkingSubtitle.new(), "EnMarchant")
	if host != null and host.casts_3d():
		cast = StoryCast.attach(self)
	combat = StoryBattle.attach(self)
	_arrive.call_deferred()


## À l'arrivée : plan de découverte à la première venue, nom du lieu (bible UI/UX), puis la
## scène d'arrivée s'il y en a une.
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
		if catalog.scene(scene_id).place in ["", host.place_id()]:
			play(scene_id)
			return
	for trigger in triggers:
		if trigger.get("arrivee", false) and available(trigger):
			play(str(trigger.recit))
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
	runner = StoryRunner.new(catalog.scene(scene_id), host.state.flags, log, true)
	subtitle.hide_now()
	_set_exploring(false)
	scene_started.emit(scene_id)
	var first := runner.start()
	bars.set_shown(runner.cinematic)
	_present(first)
	return true


## Reprend la scène après une étape « evenement ».
func resume() -> void:
	if _waiting_event:
		_waiting_event = false
		_next()


func _resume_later() -> void:
	runner.checkpoint_after_event()
	resume.call_deferred()


func _next() -> void:
	if runner != null and runner.current_kind() != "choix":
		_present(runner.advance())


func _on_chosen(option: int) -> void:
	if runner != null:
		_present(runner.choose(option))


func _present(step: Dictionary) -> void:
	panel.visible = false
	if StoryScene.kind_of(step) == "lieu":
		# La scène est finie ; Kamé part pour le lieu suivant (voyage mené par le jeu).
		_end(false)
		host.travel(step)
		return
	if runner.finished:
		_end()
		return
	match StoryScene.kind_of(step):
		"dit":
			panel.show_line(catalog.display_name(str(step["dit"])),
				StoryText.fill(str(step.get("texte", "")), host.state.flags,
					func(id: String) -> String: return StoryText.person(id, catalog)))
		"choix":
			panel.visible = true
			choices.set_bottom(panel.box.position.y)
			choices.show_choices(step["choix"], bool(step.get("serment", false)))
		"objectif":
			banner.announce_objective(I18n.shown(str(step["objectif"])))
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
			_on_event(str(step["evenement"]), step)


## Étape « evenement » : « titre » affiche le titre du jeu, « combat » joue le combat du lieu
## ([StoryBattle]), « carton » un carton au noir ([StoryCard]), « motion » une cinématique en
## motion design (`id` : data/cinematiques/, [CinematicGate]), « foyer » rend leurs PV à toute
## l'équipe et fait revenir la récolte ([Hearth] ; la fin de la scène sauvegarde), « reve » un
## rêve ou un fragment de mémoire ([StoryDream]), « niveau » monte toute l'équipe au niveau
## donné (le saut de 7 ans, dossier 02) ; « rejoint », « quitte » et « experience » changent
## l'équipe ([PartyEvents]) ; « acte », « indice », « serment » et « choix_frere » l'Allégeance d'une province
## ([ProvinceEvents]) ; les autres
## vont à qui s'y branche (« feu » et « forge » : [CampLayer]). Sans personne pour la prendre,
## la scène reprend aussitôt.
func _on_event(event: String, step: Dictionary) -> void:
	if event == "titre":
		title.show_place(I18n.t(GAME_TITLE), "")
		resume()
		return
	if event == "combat":
		combat.start(step)
		return
	if event == "carton":
		await card.play(str(step.get("texte", "")), float(step.get("duree", StoryCard.DEFAULT_S)))
		resume()
		return
	if event == "motion":
		await CinematicGate.play(self, MotionReel.load_reel(str(step.get("id", ""))))
		resume()
		return
	if event == "foyer":
		Hearth.rest(host.state)
		_resume_later()
		return
	if event == "reve":
		_dream(step)
		return
	if event == "niveau":
		PartyProgress.new().raise_to(host.state.party, int(step.get("niveau", 1)))
		_resume_later()
		return
	if ProvinceEvents.handles(event):
		ProvinceEvents.apply(host.state.flags, event, step)
		_resume_later()
		return
	if ArmyEvents.handles(event):
		ArmyEvents.apply(host.state, event, step)
		_resume_later()
		return
	if PartyEvents.handles(event):
		PartyEvents.apply(host.state.party, event, step)
		_resume_later()
		return
	if story_event.get_connections().is_empty():
		push_warning("Événement « %s » sans mise en scène : la scène reprend." % event)
		_resume_later()
		return
	story_event.emit(event, step)


## Rêve partagé ou fragment de mémoire ([StoryDream]) ; un fragment pose `fragment.<n>`.
func _dream(step: Dictionary) -> void:
	var voice := str(step.get("voix", ""))
	if not voice.is_empty():
		voice = str((catalog.characters.get(voice, {}) as Dictionary).get("nom", voice))
	await dream.play(step.get("lignes", []), voice)
	if step.has("fragment"):
		host.state.flags["fragment.%d" % int(step["fragment"])] = true
	resume()


func _end(save: bool = true) -> void:
	var finished_id := runner.scene.id
	runner = null
	panel.visible = false
	choices.visible = false
	if bars.shown:
		bars.set_shown(false)
	_set_exploring(true)
	if save:
		host.flag_set(runner_flag(finished_id))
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


func _open_history() -> void:
	history.open(log, catalog.display_name)
