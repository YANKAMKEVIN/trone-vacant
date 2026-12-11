class_name JourneyLayer
extends CanvasLayer
## La table de la carte (dossier 11, chapitre 12) : l'étape `{"evenement": "carte"}` d'une scène
## ouvre l'écran de la carte ([JourneyScreen]) avec PARTIR ; RETOUR reprend la scène, PARTIR
## la finit puis envoie l'équipe à la destination choisie (même voyage qu'une étape « lieu »).

const EVENT: String = "carte"

var place: Place
## Écran ouvert (null = aucun).
var screen: JourneyScreen


static func attach(target: Place) -> JourneyLayer:
	var layer := JourneyLayer.new()
	layer.name = "Voyage"
	layer.layer = 6
	layer.place = target
	target.add_child(layer)
	target.story.story_event.connect(layer._on_event)
	return layer


func is_open() -> bool:
	return screen != null


func _on_event(event: String, _step: Dictionary) -> void:
	if event != EVENT or screen != null:
		return
	screen = JourneyScreen.create(place.state, true)
	screen.destination_chosen.connect(_on_chosen, CONNECT_ONE_SHOT)
	screen.back_requested.connect(_close.bind(""), CONNECT_ONE_SHOT)
	add_child(screen)
	Audio.play_sound("ui_menu_ouvrir")


## Le bot choisit comme le joueur : la destination, puis PARTIR.
func choose(id: String) -> bool:
	if screen == null or not screen.can_go(id):
		return false
	screen.choose(id)
	screen.depart()
	return true


func _on_chosen(id: String) -> void:
	_close(id)


func _close(destination: String) -> void:
	if screen == null:
		return
	screen.queue_free()
	screen = null
	Audio.play_sound("ui_menu_fermer")
	place.story.resume()
	if not destination.is_empty():
		_travel.call_deferred(destination)


func _travel(destination: String) -> void:
	var step := Journey.travel_step(destination)
	if not step.is_empty():
		place.state.flags.merge(QuestDeadlines.on_travel(place.state.flags, destination), true)
		place.travel_requested.emit(step)
