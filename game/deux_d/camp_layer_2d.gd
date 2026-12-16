class_name CampLayer2D
extends CampLayer
## Le foyer et la forge d'un lieu peint : les écrans de la 3D ([CampLayer]) sur les mêmes étapes du
## récit. Sans eux, SE REPOSER ne faisait rien en 2D (trouvé le 14/12).

var lieu: Place2D


static func attach_2d(target: Place2D) -> CampLayer2D:
	var layer := CampLayer2D.new()
	layer.name = "Foyer"
	layer.layer = 6
	layer.lieu = target
	target.add_child(layer)
	target.story.story_event.connect(layer._on_story_event)
	return layer


## La scène reprend aussitôt sur un événement que la 2D ne met pas encore en scène.
func _on_story_event(event: String, step: Dictionary) -> void:
	if event in EVENTS:
		_on_event(event, step)
	elif event == "marche":
		CastWalk2D.run(lieu, step)
		story().resume.call_deferred()
	elif event in ArmyLayer.EVENTS or event == JourneyLayer.EVENT:
		pass  # conseil, bataille et table de la carte : [ArmyLayer] et [JourneyLayer2D] font reprendre la scène
	else:
		push_warning("Événement « %s » sans mise en scène 2D : la scène reprend." % event)
		story().resume.call_deferred()


func game_state() -> GameState:
	return lieu.state


func story() -> StoryDirector:
	return lieu.story


func place_name() -> String:
	return str(lieu.layout.place_data().get("nom", ""))


func moment() -> String:
	return str(PlaceSound2D.conditions(lieu.layout.id, lieu.state).get("moment", ""))


func _travel_here() -> void:
	var at := lieu.hero.meters()
	lieu.travel_requested.emit({"lieu": lieu.layout.id, "position": [at.x, at.y],
		"orientation": lieu.hero.facing, "moment": lieu.state.moment})
