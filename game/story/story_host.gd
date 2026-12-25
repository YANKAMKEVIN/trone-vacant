class_name StoryHost
extends RefCounted
## Ce que le récit ([StoryDirector]) demande au lieu où il se joue. Le lieu 3D ([Place],
## [PlaceStoryHost]) et le lieu 2D ([Place2D], [Place2DStoryHost]) le fournissent : la même
## mise en scène, les mêmes scènes et les mêmes déclencheurs servent aux deux jeux.
## Positions sur le plan, en mètres ; orientation en radians (convention de
## [method PlayerMotor.facing_yaw] : 0 regarde vers −z, c'est-à-dire le haut de l'écran en 2D).

## Partie en cours (drapeaux, équipe).
var state: GameState


## Identifiant du lieu (celui de `data/recit/declencheurs/<id>.json`).
func place_id() -> String:
	return ""


## Données du lieu (nom, contexte…).
func place_data() -> Dictionary:
	return {}


## Nœud du lieu (combats, distribution).
func root() -> Node:
	return null


func has_player() -> bool:
	return false


## Position du héros sur le plan, en mètres.
func player_at() -> Vector2:
	return Vector2.ZERO


func player_facing() -> float:
	return 0.0


## Tourne le héros vers [param spot] (mètres).
func face(_spot: Vector2) -> void:
	pass


## Exploration ([param on]) ou scène : joystick, héros et caméra.
func set_exploring(_on: bool) -> void:
	pass


## Une scène envoie le héros ailleurs (étape « lieu »).
func travel(_step: Dictionary) -> void:
	pass


## Un drapeau de fin de scène est posé : la partie est sauvegardée.
func flag_set(_flag: String) -> void:
	pass


## Une entrée ou un départ dans l’équipe prend effet sans changer de lieu.
func party_changed() -> void:
	pass


## Ouverture filmée de la scène [param _scene_id] ([SceneOpening]) ; [param _then] est appelé à la fin.
## Faux : rien à filmer, la scène commence.
func play_opening(_scene_id: String, _then: Callable) -> bool:
	return false


## Plan de découverte à l'arrivée (coroutine ; rien par défaut).
func play_arrival() -> void:
	pass


## Vrai si les personnages des scènes sont posés en 3D ([StoryCast]).
func casts_3d() -> bool:
	return false
