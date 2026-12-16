class_name CampLayer
extends CanvasLayer
## Le foyer et la forge d'un lieu : ouvre l'écran du foyer ([FoyerScreen]) sur l'étape
## `{"evenement": "feu"}` d'une scène, celui de la forge ([ForgeScreen]) sur
## `{"evenement": "forge", "rang": n}`, et reprend la scène à la fermeture. ATTENDRE refait le
## lieu sous le moment suivant (même voyage qu'une étape « lieu », sur place).
## Pose aussi les points de récolte du lieu ([HarvestSpots]). Le jeu 2D redéfinit ce qui lit le
## lieu ([CampLayer2D]).

const EVENTS: Array[String] = ["feu", "forge"]

var place: Place
## Écran ouvert (null = aucun).
var screen: Control
var harvest: HarvestSpots


static func attach(target: Place) -> CampLayer:
	var layer := CampLayer.new()
	layer.name = "Foyer"
	layer.layer = 6
	layer.place = target
	target.add_child(layer)
	layer.harvest = HarvestSpots.create(target)
	target.add_child(layer.harvest)
	target.story.story_event.connect(layer._on_event)
	return layer


func is_open() -> bool:
	return screen != null


func _on_event(event: String, step: Dictionary) -> void:
	if event == "marche":  # mise en scène du jeu 2D ([CastWalk2D]) : la 3D n'a rien à jouer, la scène reprend
		story().resume.call_deferred()
		return
	if not event in EVENTS or screen != null:
		return
	var name_text := place_name()
	if event == "feu":
		screen = FoyerScreen.create(game_state(), name_text, moment())
	else:
		screen = ForgeScreen.create(game_state(), name_text, int(step.get("rang", 1)))
	screen.closed.connect(_on_closed, CONNECT_ONE_SHOT)
	add_child(screen)
	Audio.play_sound("ui_menu_ouvrir")


func _on_closed(result: String) -> void:
	var wait := result == "attendre"
	if wait:
		await get_tree().create_timer(0.9).timeout
	screen.queue_free()
	screen = null
	story().resume()
	if wait:
		_travel_here.call_deferred()


## Le lieu se refait sous le moment que [Hearth] vient de poser (fondu, sauvegarde).
func _travel_here() -> void:
	var at := place.player.global_position
	place.travel_requested.emit({"lieu": place.layout.id, "position": [at.x, at.z],
		"orientation": place.player.facing, "moment": place.state.moment})


func game_state() -> GameState:
	return place.state


func story() -> StoryDirector:
	return place.story


func place_name() -> String:
	return str(place.layout.data.get("nom", ""))


func moment() -> String:
	return str(place.climate.get("moment", ""))
