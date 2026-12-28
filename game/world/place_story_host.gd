class_name PlaceStoryHost
extends StoryHost
## Le lieu 3D ([Place]) vu par le récit ([StoryHost]).

var place: Place


func _init(target: Place) -> void:
	place = target
	state = target.state


func place_id() -> String:
	return place.layout.id


func place_data() -> Dictionary:
	return place.layout.data


func root() -> Node:
	return place


func has_player() -> bool:
	return place.player != null


func player_at() -> Vector2:
	return Vector2(place.player.global_position.x, place.player.global_position.z)


func player_facing() -> float:
	return place.player.facing


func face(spot: Vector2) -> void:
	var at := player_at()
	if at.distance_to(spot) > 0.05:
		place.player.set_facing(PlayerMotor.facing_yaw(spot - at))


func set_exploring(on: bool) -> void:
	if place.stick != null:
		place.stick.set_enabled(on)
	if place.player != null:
		place.player.forced_input = Vector2.INF if on else Vector2.ZERO
	if place.camera_rig != null:
		var instant := on and place.story != null and place.story.staging != null and place.story.staging.cut_return
		place.camera_rig.set_dialogue(not on, instant)


func travel(step: Dictionary) -> void:
	place.travel_requested.emit(step)


func flag_set(flag: String) -> void:
	place.flag_set.emit(flag)


func party_changed() -> void:
	PartyFollowers.refresh_in(place)


func play_opening(scene_id: String, then: Callable) -> bool:
	return SceneOpening.play(place, scene_id, then)


func play_arrival() -> void:
	if place.shots != null:
		await place.shots.play_arrival()


func casts_3d() -> bool:
	return true
