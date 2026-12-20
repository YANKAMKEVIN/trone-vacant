class_name DialogueAids
extends RefCounted
## Aides à la lecture du dialogue (confort, points 43 de `docs/tech/feuille_route_2d_19sur20.md`) :
## le bouton HISTORIQUE (les répliques passées, sans appui long à deviner) et le bouton PASSER,
## offert seulement pour une scène déjà vue : il saute les répliques jusqu'au prochain choix,
## événement ou voyage, sans rien changer à ce que la scène décide (choix, combats, objectifs).

var director: StoryDirector


## Branche les aides sur [param target] (son panneau, son historique, ses scènes).
static func attach(target: StoryDirector) -> DialogueAids:
	var aids := DialogueAids.new()
	aids.director = target
	target.panel.history_requested.connect(aids.open_history)
	target.panel.skip_requested.connect(aids.skip)
	target.scene_started.connect(aids._on_started)
	target.scene_finished.connect(func(_id: String) -> void: target.panel.skippable = false)
	target.set_meta("aides_dialogue", aids)  # garde l'objet en vie tant que le récit l'est
	return aids


## Une scène déjà jouée jusqu'au bout peut être passée.
static func seen(flags: Dictionary, scene_id: String) -> bool:
	return bool(flags.get(StoryDirector.runner_flag(scene_id), false))


func open_history() -> void:
	director.history.open(director.log, director.catalog.display_name)


func skip() -> void:
	if director.runner == null or not director.panel.skippable:
		return
	director._present(director.runner.skip_lines())


func _on_started(scene_id: String) -> void:
	director.panel.skippable = seen(director.host.state.flags, scene_id)
