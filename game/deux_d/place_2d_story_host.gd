class_name Place2DStoryHost
extends StoryHost
## Le lieu 2D ([Place2D]) vu par le récit ([StoryHost]) : positions converties en mètres par
## le plan de la carte ([MapLayout2D]).

var place: Place2D


func _init(target: Place2D) -> void:
	place = target
	state = target.state


func place_id() -> String:
	return place.layout.id


func place_data() -> Dictionary:
	return place.layout.place_data()


func root() -> Node:
	return place


func has_player() -> bool:
	return place.hero != null


func player_at() -> Vector2:
	return place.hero.meters()


func player_facing() -> float:
	return place.hero.facing


func face(spot: Vector2) -> void:
	var at := player_at()
	if at.distance_to(spot) > 0.05:
		place.hero.set_facing(PlayerMotor.facing_yaw(spot - at))


func set_exploring(on: bool) -> void:
	if place.stick != null:
		place.stick.set_enabled(on)
	if place.hero != null:
		place.hero.forced_input = Vector2.INF if on else Vector2.ZERO


func travel(step: Dictionary) -> void:
	place.travel_requested.emit(step)


func flag_set(flag: String) -> void:
	place.flag_set.emit(flag)
