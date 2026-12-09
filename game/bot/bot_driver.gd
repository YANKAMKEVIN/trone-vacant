class_name BotDriver
extends Node
## Le bot squelette : il joue un parcours ([BotRoute]) avec les vraies commandes du joueur,
## vérifie les drapeaux attendus, sauvegarde, relit la sauvegarde depuis le disque et compare.
## En jeu (`--bot=<parcours>`), il quitte avec le code 0 (réussi) ou 1 (échec) : la CI s'en sert.

signal finished(report: Dictionary)

const REPORT_PATH: String = "user://bot_report.json"
## Écart toléré entre la position sauvegardée et la position relue (mètres).
const POSITION_TOLERANCE: float = 0.01
## Attente maximale d'un déclencheur du récit une fois le parcours fini (secondes).
const STORY_WAIT_S: float = 5.0

var route: BotRoute
var place: Place
var quit_on_finish: bool = true
var report: Dictionary = {}
var _story_wait: float = 0.0
## Scènes jouées par le bot, dans l'ordre.
var scenes_played: Array[String] = []


func setup(route_id: String, target: Place) -> void:
	route = BotRoute.load_route(route_id)
	place = target
	var field := _field()
	if field != null:
		field.autoplay = true


## Rencontres du lieu : pendant un combat, l'IA joue l'équipe et le parcours attend.
func _field() -> EncounterField:
	return place.get_node_or_null("Rencontres") as EncounterField


func _physics_process(delta: float) -> void:
	if route == null or not report.is_empty() or place.player == null:
		return
	var field := _field()
	if field != null and field.busy:
		return
	if _drive_story():
		return
	var at := Vector2(place.player.global_position.x, place.player.global_position.z)
	var direction := route.steer(at, delta)
	place.player.forced_run = route.run
	place.player.forced_input = BotRoute.to_stick(direction, place.camera_rig.yaw)
	if route.status != BotRoute.Status.RUNNING:
		place.player.forced_input = Vector2.ZERO
		_story_wait += delta
		if route.status != BotRoute.Status.ARRIVED or route.acted_all() or _story_wait > STORY_WAIT_S:
			_finish()


## Le récit : agit sur les déclencheurs prévus, lit chaque réplique et fait les choix du
## parcours, avec les mêmes écrans que le joueur. Rend vrai tant qu'il a la main.
func _drive_story() -> bool:
	var story := place.story
	if story == null:
		return false
	if story.is_playing():
		place.player.forced_input = Vector2.ZERO
		if story.choices.visible and story.choices.confirm != null:
			var option := route.next_choice()
			story.choices.tap(option)
			story.choices.tap(option)
		elif story.panel.visible:
			story.panel.tap()
		return true
	if story.offered != -1 and route.should_act(story.offered_id()):
		place.player.forced_input = Vector2.ZERO
		scenes_played.append(str(story.triggers[story.offered].recit))
		story.act()
		return true
	return false


func _finish() -> void:
	var problems: Array[String] = []
	if route.status != BotRoute.Status.ARRIVED:
		problems.append("parcours %s au point %d" % [route.status_name(), route.index])
	if not route.acted_all():
		problems.append("déclencheurs du récit non joués : %s" % str(route.act_on))
	for flag in route.expect_flags:
		if not place.state.flags.get(flag, false):
			problems.append("drapeau absent : %s" % flag)
	var saved := Saves.save_now()
	if saved != OK:
		problems.append("sauvegarde : %s" % error_string(saved))
	var reread := SaveSystem.new(Saves.system.path, Saves.system.fs).read()
	var reloaded := GameState.from_dict(reread)
	if reread.is_empty():
		problems.append("relecture impossible")
	elif reloaded.position.distance_to(place.player.global_position) > POSITION_TOLERANCE:
		problems.append("position relue %s ≠ %s" % [reloaded.position, place.player.global_position])
	report = {
		"ok": problems.is_empty(),
		"route": route.place,
		"status": route.status_name(),
		"seconds": snappedf(route.elapsed, 0.01),
		"position": [place.player.global_position.x, place.player.global_position.z],
		"flags": place.state.flags.keys(),
		"scenes": scenes_played,
		"problems": problems,
	}
	var file := FileAccess.open(REPORT_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "\t"))
	print(("BOT RÉUSSI " if report.ok else "BOT ÉCHEC ") + JSON.stringify(report))
	finished.emit(report)
	if quit_on_finish:
		get_tree().quit(0 if report.ok else 1)
