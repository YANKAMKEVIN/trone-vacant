extends BotDriver
## Conducteur de revue : mêmes trajets/combats que le bot, textes lus à vitesse humaine,
## cartons joués jusqu’au bout. Aucun changement de rythme dans le jeu livré.

var clock: float = 0.0
var reading_since: float = 0.0
var reading: Dictionary = {}
var presenter: StoryDirector
var events: Array[Dictionary] = []
var page := ""
var adjustments: Array[Dictionary] = []


## Une égalité d'allégeance du départ debug encode un gain précis, pas les choix antérieurs.
## Garder ce gain sans réinitialiser la relation accumulée dans la vraie sauvegarde.
static func rebase(journey: BotJourney, id: String, entry: Dictionary) -> Array[Dictionary]:
	var reference: Dictionary = DataFile.load_dict("res://data/debug_start/%s.json" % id).get("flags", {})
	var changes: Array[Dictionary] = []
	for i in journey.expect_flags.size():
		var parts := journey.expect_flags[i].split("=")
		if parts.size() != 2 or not parts[0].begins_with("allegeance.") or not parts[1].is_valid_int(): continue
		var key := str(parts[0])
		# Sans valeur de départ explicite, le chapitre peut initialiser cette relation
		# dans sa scène d'arrivée, déjà jouée avant la fin du parcours précédent.
		if not reference.has(key): continue
		var delta := int(entry.get(key, 0)) - int(reference.get(key, 0))
		if delta == 0: continue
		var expected := int(parts[1]) + delta
		journey.expect_flags[i] = key + "=" + str(expected)
		changes.append({"parcours": id, "cle": key, "entree": entry.get(key, 0),
			"reference_debug": reference.get(key, 0), "gain_attendu": int(parts[1]) - int(reference.get(key, 0)),
			"attendu_continu": expected})
	return changes


static func resume_problem(slot: String, debug_start: bool) -> String:
	if slot.is_empty(): return ""
	if not slot.begins_with("qa_session_") or not slot.is_valid_identifier():
		return "La reprise est réservée à un emplacement qa_session_"
	return "Ne pas réinitialiser un départ debug pendant une reprise" if debug_start else ""


static func resume_options(args: PackedStringArray) -> LaunchOptions:
	var game_args := PackedStringArray()
	for arg in args:
		if LaunchOptions.is_ours(arg): game_args.append(arg)
	var options := LaunchOptions.parse(game_args)
	options.debug_start = ""  # --bot seul prend normalement son propre départ debug.
	return options


static func bridge(journey: BotJourney, id: String, flags: Dictionary, place_id: String) -> void:
	var entry: Dictionary = DataFile.load_dict("res://data/qa/transitions_campagne.json").get(id, {})
	if entry.is_empty() or str(entry.route.place) != place_id or not StoryScene.holds(str(entry.si), flags): return
	journey.legs.push_front(BotRoute.from_data(entry.route))


func _physics_process(delta: float) -> void:
	clock += delta
	super._physics_process(delta)


func _drive_story() -> bool:
	var story := place.story
	if story != presenter:
		presenter = story
		if story != null:
			story.line_presented.connect(_line)
			if story.is_playing(): _line(story.runner.current())
	if story != null and story.motion != null:
		_stop()
		return true  # aucune cinématique passée pour la revue
	if story != null and story.is_playing():
		if story.choices.visible and story.choices.confirm != null:
			_stop()
			if clock - reading_since < 4.0: return true
		elif story.panel.visible:
			_stop()
			if page != story.panel.text_label.text:
				page = story.panel.text_label.text
				reading_since = clock
			var seconds := clampf(1.8 + page.length() / 17.0, 3.0, 13.0)
			if clock - reading_since < seconds or not story.panel.is_waiting(): return true
	return super._drive_story()


func _line(step: Dictionary) -> void:
	reading = step
	reading_since = clock
	page = ""
	events.append({"seconde": snappedf(clock, 0.01), "image": Engine.get_process_frames(),
		"lieu": place.layout.id, "scene": presenter.runner.scene.id,
		"qui": step.get("dit", "choix"), "texte": step.get("texte", ""),
		"choix": step.get("choix", [])})
