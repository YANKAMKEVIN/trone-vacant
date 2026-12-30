class_name BotDriver
extends Node
## Le bot : il joue un parcours ([BotJourney], un ou plusieurs lieux) avec les vraies commandes du
## joueur, lit les scènes et fait les choix prévus, se cache quand il le faut, vérifie les
## drapeaux attendus, sauvegarde, relit la sauvegarde depuis le disque et compare.
## En jeu (`--bot=<parcours>`), il quitte avec le code 0 (réussi) ou 1 (échec) : la CI s'en sert.

signal finished(report: Dictionary)

const REPORT_PATH: String = "user://bot_report.json"
## Écart toléré entre la position sauvegardée et la position relue (mètres).
const POSITION_TOLERANCE: float = 0.01
## Attente maximale d'un déclencheur ou d'un voyage une fois une étape finie (secondes).
const STORY_WAIT_S: float = 8.0

var journey: BotJourney
var route: BotRoute
var place: Place
var quit_on_finish: bool = true
var report: Dictionary = {}
var elapsed: float = 0.0
## Scènes jouées par le bot, dans l'ordre.
var scenes_played: Array[String] = []
## Lieux traversés, dans l'ordre.
var places_seen: Array[String] = []
var times_caught: int = 0
var caught_where: String = ""
## Cinématiques passées (cartons de chapitre, générique), par id.
var motions_skipped: Array[String] = []
## Gestes du foyer ou de la forge qui n'ont pas pu se faire.
var camp_problems: Array[String] = []
var _story_wait: float = 0.0
## Lieu (instance) de l'image précédente : un voyage dans le même lieu en recrée un.
var _last_place_id: int = 0


## Déplacement d'une image à l'autre au-delà duquel le héros n'a pas marché (m).
const JUMP_M: float = 12.0
var _last_at := Vector2.INF
var _story_controlled := false
var _before_story := Vector2.ZERO


func setup(route_id: String, target: Place) -> void:
	journey = BotJourney.load_journey(route_id)
	route = journey.current()
	place = target
	var field := _field()
	if field != null:
		field.autoplay = true


## Rencontres du lieu : pendant un combat, l'IA joue l'équipe et le parcours attend.
func _field() -> EncounterField:
	return place.get_node_or_null("Rencontres") as EncounterField


func _physics_process(delta: float) -> void:
	if route == null or not report.is_empty() or place == null or place.player == null:
		return
	_follow_place()
	if place.shots != null and place.shots.playing:
		_stop()
		return
	elapsed += delta
	if elapsed > journey.timeout_s:
		_finish("délai dépassé (%d s)" % journey.timeout_s)
		return
	var field := _field()
	if field != null and field.busy:
		return
	if not route.rest_planned() and BotCare.heal(place.state.party, place.state.flags):
		Saves.save_now()
	var before_story := Vector2(place.player.global_position.x, place.player.global_position.z)
	if _drive_story():
		if not _story_controlled: _before_story = before_story
		_story_controlled = true
		return
	var at := Vector2(place.player.global_position.x, place.player.global_position.z)
	if _story_controlled:
		route.after_scene(_before_story, at)
		_story_controlled = false
	# Racines-chemins : le héros est ailleurs dans le même lieu, la pause d'avant est finie.
	if _last_at != Vector2.INF and at.distance_to(_last_at) > JUMP_M:
		route.on_travel()
	_last_at = at
	var direction := route.steer(at, delta)
	_steer(BotRoute.to_stick(direction, place.camera_rig.yaw), route.run)
	if route.status == BotRoute.Status.RUNNING:
		return
	_stop()
	_story_wait += delta
	if route.status != BotRoute.Status.ARRIVED:
		_finish()
	elif route.acted_all() and not route.await_travel:
		_finish()
	elif _story_wait > STORY_WAIT_S:
		_finish("rien ne s'est passé à la fin de l'étape %s" % route.place)


## Suit les voyages : à l'arrivée dans un nouveau lieu, le bot passe à l'étape de ce lieu.
func _follow_place() -> void:
	var id := place.layout.id
	var fresh := _last_place_id != place.get_instance_id()
	if fresh:
		_last_at = Vector2.INF
	if _last_place_id != 0 and fresh and route.place == id:
		# Un voyage vers le même lieu (la cour au couronnement) : l'étape suivante s'il y en a une.
		if route.await_travel and route.at_end() and journey.arrive_next(id):
			route = journey.current()
			_story_wait = 0.0
		else:
			route.on_travel()
	_last_place_id = place.get_instance_id()
	# Chaque lieu chargé (même un retour dans le même lieu) : l'IA joue ses combats.
	if fresh:
		if _field() != null:
			_field().autoplay = true
		for field: StealthField in place.find_children("Discretion*", "StealthField", false, false):
			field.caught.connect(func() -> void:
				times_caught += 1
				caught_where += " %s" % field.caught_at)
	if places_seen.is_empty() or places_seen.back() != id:
		places_seen.append(id)
	if route.place != id and journey.arrive(id):
		route = journey.current()
		_story_wait = 0.0


## Le récit : agit sur les déclencheurs prévus (pendant une pause ou au bout de l'étape), lit
## chaque réplique et fait les choix du parcours, avec les mêmes écrans que le joueur.
## Rend vrai tant qu'il a la main.
func _drive_story() -> bool:
	var story := place.story
	if story == null:
		return false
	if story.motion != null:
		# Carton de chapitre ou générique : un toucher montre PASSER, puis le bot le touche.
		_stop()
		if story.motion.skip_button.visible:
			motions_skipped.append(story.motion.reel.id)
		_skip_motion(story.motion)
		return true
	if story.is_playing():
		_stop()
		if place.camp != null and place.camp.is_open():
			_drive_camp(place.camp.screen)
		elif place.army != null and place.army.is_open():
			for command in route.next_army():
				place.army.drive(command)
			place.army.confirm()
		elif place.journey != null and place.journey.is_open():
			if not place.journey.choose(route.next_destination()):
				place.journey.screen.back_requested.emit()
		elif story.choices.visible and story.choices.confirm != null:
			_choose(route.next_choice())
		elif story.panel.visible:
			_advance_line()
		return true
	var ready_to_act := route.is_holding() or route.status != BotRoute.Status.RUNNING
	if ready_to_act and story.offered != -1 and route.should_act(story.offered_id()):
		_stop()
		scenes_played.append(str(story.triggers[story.offered].get("recit", story.offered_id())))
		_act()
		return true
	return false


# Les gestes du bot. Le bot tactile passe par les mêmes fonctions que les écrans ; [PadBot] les
# remplace par des événements de manette.

## Pousse le joystick de [param stick] (repère de l'écran), en courant si [param run].
func _steer(stick: Vector2, run: bool) -> void:
	place.player.forced_run = run
	place.player.forced_input = stick


func _stop() -> void:
	place.player.forced_input = Vector2.ZERO


## Le bouton d'action sur le déclencheur offert.
func _act() -> void:
	place.story.act()


## Réplique suivante.
func _advance_line() -> void:
	place.story.panel.tap()


## Choix [param option] (premier toucher allume, second valide).
func _choose(option: int) -> void:
	place.story.choices.tap(option)
	place.story.choices.tap(option)


## Carton ou générique : montre PASSER, puis le touche.
func _skip_motion(motion: MotionPlayer) -> void:
	if motion.skip_button.visible:
		motion.skip_button.pressed.emit()
	else:
		motion.reveal_skip()


## Un geste dans l'écran du foyer ou de la forge, avec ses vrais boutons (un par image).
func _drive_camp(screen: Control) -> void:
	if screen.is_queued_for_deletion():
		return
	var parts := route.next_camp().split(":")
	var button: Button = null
	match parts[0]:
		"reposer":
			button = screen.get("rest_button")
		"attendre":
			button = screen.get("wait_button")
		"fabriquer":
			button = (screen.get("recipe_buttons") as Dictionary).get(parts[1]) if screen is FoyerScreen else null
		"forger":
			button = (screen.get("forge_buttons") as Dictionary).get("%s:%s" % [parts[1], parts[2]]) \
				if screen is ForgeScreen and parts.size() == 3 else null
		_:
			button = screen.get("leave_button")
	if button == null or button.disabled:
		camp_problems.append("geste impossible : %s" % ":".join(parts))
		button = screen.get("leave_button")
	button.pressed.emit()


func _finish(reason: String = "") -> void:
	var problems: Array[String] = []
	if not reason.is_empty():
		problems.append(reason)
	if route.status != BotRoute.Status.ARRIVED:
		problems.append("parcours %s au point %d de %s" % [route.status_name(), route.index, route.place])
	if not route.acted_all() or not journey.is_last():
		problems.append("parcours inachevé : étape %d sur %d (%s)" % [journey.index + 1,
			journey.legs.size(), route.place])
	if times_caught > 0:
		problems.append("vu %d fois par un garde%s" % [times_caught, caught_where])
	problems.append_array(camp_problems)
	problems.append_array(journey.party_problems(place.state.party))
	for flag in journey.expect_flags + route.expect_flags:
		if not StoryScene.holds(flag, place.state.flags):
			problems.append("drapeau absent : %s" % flag)
	var saved := Saves.save_now()
	if saved != OK:
		problems.append("sauvegarde : %s" % error_string(saved))
	var reread := SaveSystem.new(Saves.system.path, Saves.system.fs).read()
	var reloaded := GameState.from_dict(reread)
	if reread.is_empty():
		problems.append("relecture impossible")
	elif reloaded.position.distance_to(Saves.state.position) > POSITION_TOLERANCE:
		problems.append("position relue %s ≠ %s" % [reloaded.position, Saves.state.position])
	elif reloaded.place != Saves.state.place:
		problems.append("lieu relu %s ≠ %s" % [reloaded.place, Saves.state.place])
	elif reloaded.place == place.layout.id \
			and reloaded.position.distance_to(place.player.global_position) > POSITION_TOLERANCE:
		# Hors voyage engagé, la sauvegarde doit aussi dire où se tient vraiment le héros.
		problems.append("position sauvée %s ≠ héros %s" % [reloaded.position, place.player.global_position])
	report = {
		"ok": problems.is_empty(),
		"route": route.place,
		"status": route.status_name(),
		"seconds": snappedf(elapsed, 0.01),
		"position": [place.player.global_position.x, place.player.global_position.z],
		"heros": place.player.hero,
		"modele": place.player.model.model_path,
		"places": places_seen,
		"flags": place.state.flags.keys(),
		"scenes": scenes_played,
		"cinematiques": motions_skipped,
		"problems": problems,
	}
	var file := FileAccess.open(REPORT_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "\t"))
	print(("BOT RÉUSSI " if report.ok else "BOT ÉCHEC ") + JSON.stringify(report))
	finished.emit(report)
	if quit_on_finish:
		get_tree().quit(0 if report.ok else 1)
