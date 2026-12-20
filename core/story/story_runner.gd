class_name StoryRunner
extends RefCounted
## Déroule une [StoryScene] sur les drapeaux de la partie. Logique pure : la mise en scène
## ([StoryDirector]) lit [method current], montre l'étape, puis appelle [method advance] ou
## [method choose]. Les étapes sans écran (pose, aller, etiquette) passent toutes seules.
##
## Les drapeaux sont ceux de [GameState] (même dictionnaire) : un choix ou un objectif est donc
## sauvegardé avec la partie, sans changer le format de sauvegarde.

## Drapeau qui garde l'objectif en cours (lu par le menu du royaume et les Chroniques).
const OBJECTIVE_FLAG: String = "objectif"
## Garde-fou contre une boucle de sauts sans étape visible.
const MAX_SILENT_STEPS: int = 1000
const RESUME_FLAG: String = "recit.reprise"

var resumable: bool = false
var cinematic: bool = false

var scene: StoryScene
var flags: Dictionary
## Journal des dernières répliques (appui long sur le panneau).
var log: StoryLog
var index: int = -1
var finished: bool = false
## Choix faits dans cette scène, dans l'ordre (index dans chaque étape de choix).
var choices_made: Array[int] = []


func _init(story: StoryScene, game_flags: Dictionary, story_log: StoryLog = null, resume_scene: bool = false) -> void:
	resumable = resume_scene
	scene = story
	flags = game_flags
	log = story_log if story_log != null else StoryLog.new()


## Commence la scène ; rend la première étape à montrer.
func start() -> Dictionary:
	index = -1
	finished = false
	choices_made.clear()
	var saved: Variant = flags.get(RESUME_FLAG, {}) if resumable else {}
	if saved is Dictionary and saved.get("scene", "") == scene.id:
		var at := int(saved.get("index", -1))
		if at >= 0 and at <= scene.steps.size():
			cinematic = bool(saved.get("cinematique", false))
			return _settle(at)
	return _settle(0)


## Étape à montrer ({} une fois la scène finie, sauf le voyage qui l'a terminée).
func current() -> Dictionary:
	if index >= 0 and index < scene.steps.size() and StoryScene.kind_of(scene.steps[index]) == "lieu":
		return scene.steps[index]
	if finished or index < 0 or index >= scene.steps.size():
		return {}
	return scene.steps[index]


func current_kind() -> String:
	return StoryScene.kind_of(current())


## Passe à l'étape suivante (après une réplique, une attente, une bannière…).
func advance() -> Dictionary:
	if finished:
		return {}
	if current_kind() == "choix":
		push_error("%s : un choix attend choose(), pas advance()" % scene.id)
		return current()
	return _settle(index + 1)


## Saute les répliques (« dit ») à partir de l'étape en cours, en les gardant dans l'historique ;
## rend la première étape qui n'en est pas une (choix, événement, objectif, voyage…) ou {} si la
## scène se termine. Offert pour une scène déjà vue ([DialogueAids]).
func skip_lines() -> Dictionary:
	var step := current()
	while not finished and StoryScene.kind_of(step) == "dit":
		step = advance()
	return step


## Choisit l'option [param option] de l'étape de choix en cours.
func choose(option: int) -> Dictionary:
	var step := current()
	if StoryScene.kind_of(step) != "choix":
		push_error("%s : aucun choix en cours" % scene.id)
		return step
	var options: Array = step["choix"]
	if option < 0 or option >= options.size():
		push_error("%s : choix %d hors limites" % [scene.id, option])
		return step
	var picked: Dictionary = options[option]
	choices_made.append(option)
	log.add("", str(picked.get("texte", "")))
	_apply(picked.get("pose", {}))
	if picked.has("aller"):
		return _settle(int(scene.labels[str(picked["aller"])]))
	return _settle(index + 1)


## Saute les étapes sans écran à partir de [param from] et s'arrête sur la première à montrer.
func _settle(from: int) -> Dictionary:
	index = from
	for _guard in MAX_SILENT_STEPS:
		if index >= scene.steps.size():
			_finish()
			return {}
		var step := scene.steps[index]
		if step.has("cinematique"):
			cinematic = bool(step.cinematique)
		if resumable:
			flags[RESUME_FLAG] = {"scene": scene.id, "index": index,
				"cinematique": cinematic}
		match StoryScene.kind_of(step):
			"pose":
				_apply(step["pose"])
			"ajoute":
				for key: String in step["ajoute"]:
					flags[key] = int(flags.get(key, 0)) + int(step["ajoute"][key])
			"etiquette":
				pass
			"aller":
				if StoryScene.holds(str(step.get("si", "")), flags):
					index = int(scene.labels[str(step["aller"])])
					continue
			"fin":
				_finish()
				return {}
			"objectif":
				flags[OBJECTIVE_FLAG] = str(step["objectif"])
				return step
			"lieu":
				# Un voyage termine la scène : le lieu suivant prend la suite.
				_finish()
				return step
			"dit":
				log.add(str(step["dit"]), str(step.get("texte", "")))
				return step
			_:
				return step
		index += 1
	push_error("%s : boucle de sauts sans fin" % scene.id)
	_finish()
	return {}


## L'effet d'un événement est appliqué ; sa reprise différée ne doit pas le rejouer.
func checkpoint_after_event() -> void:
	if resumable:
		flags[RESUME_FLAG] = {"scene": scene.id, "index": index + 1,
			"cinematique": cinematic}


func _apply(changes: Variant) -> void:
	if changes is Dictionary:
		for key: String in changes:
			flags[key] = changes[key]


func _finish() -> void:
	finished = true
	if resumable:
		flags.erase(RESUME_FLAG)
	if scene.once:
		flags[scene.done_flag()] = true
