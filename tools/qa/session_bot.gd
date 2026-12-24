extends BotDriver
## Conducteur de revue : mêmes trajets/combats que le bot, textes lus à vitesse humaine,
## cartons joués jusqu’au bout. Aucun changement de rythme dans le jeu livré.

var clock: float = 0.0
var reading_since: float = 0.0
var reading: Dictionary = {}
var presenter: StoryDirector
var events: Array[Dictionary] = []
var page := ""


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
