extends RefCounted
## Raccorde une prise au vrai point de départ. Le contournement optionnel conserve un côté
## du mentor ou de la borne jusqu’à l’avoir dépassé.

static func prepare(place: Place, spec: Dictionary) -> void:
	place.player.velocity = Vector3.ZERO
	place.player.running = false
	place.player.moves.cancel_for_scene(place.player.model)
	if not bool(spec.get("debut_heros_courant", false)): return
	var frames: Array = spec.heros[place.player.hero]
	var first: Dictionary = frames[0]
	first.position = [place.player.position.x, place.player.position.z]
	first.yaw = rad_to_deg(place.player.facing)
	var origin := Vector2(first.position[0], first.position[1])
	var destination: Array = frames.back().position
	var end := Vector2(destination[0], destination[1])
	var bearing := _bearing(end - origin, float(first.yaw))
	for frame: Dictionary in frames:
		if bool(frame.get("depuis_joueur", false)): frame.position = first.position.duplicate()
		if bool(frame.get("vers_deplacement", false)): frame.yaw = bearing
		var target := str(frame.get("vers_acteur", ""))
		if not target.is_empty():
			var body := StagingCast.find(place,place.story.cast,target)
			if not body.is_empty():
				var point := place.to_local((body.frame as Node3D).global_position)
				frame.yaw = _bearing(Vector2(point.x-float(frame.position[0]),point.z-float(frame.position[1])),float(frame.yaw))
	preload("res://game/story/performance_walk_timing.gd").prepare(spec, frames)
	if spec.has("contourne_zone"):
		preload("res://game/story/performance_zone_cast.gd").prepare(place,spec)
		preload("res://game/story/performance_zone_path.gd").prepare(spec,frames)
		preload("res://game/story/performance_approach_timing.gd").prepare(spec,frames)
		return
	var around: Dictionary = spec.get("contourne_heros", spec.get("contourne_decor", {}))
	if around.is_empty(): return
	var body := StagingCast.find(place, place.story.cast, str(around.get("acteur", "")))
	var obstacle: Node3D
	if around.has("decor"): obstacle = place.get_node_or_null("Salle/Batisses/" + str(around.decor)) as Node3D
	if body.is_empty() and obstacle == null: return
	var point := place.to_local(obstacle.global_position if obstacle != null else (body.frame as Node3D).global_position)
	if around.has("arrivee"):
		var arrival: Array = around.arrivee
		end = Vector2(arrival[0], arrival[1])
	var side := 1.0 if origin.x >= point.x else -1.0
	var lateral := Vector2(point.x + side * maxf(.7, float(around.get("distance", 1.25))), origin.y)
	var behind := Vector2(lateral.x, minf(origin.y, point.z - maxf(.7, float(around.get("arriere", 1.3)))))
	var approach := Vector2(lateral.x, end.y + maxf(0.0, float(around.get("marge_finale", 0.15))))
	for frame: Dictionary in frames:
		if bool(frame.get("point_approche", false)): frame.position = [approach.x, approach.y]
		if bool(frame.get("cap_approche", false)): frame.yaw = _bearing(approach - behind, bearing)
		if bool(frame.get("cap_final", false)): frame.yaw = _bearing(end - approach, bearing)
		if bool(frame.get("point_lateral", false)): frame.position = [lateral.x, lateral.y]
		if bool(frame.get("point_derriere", false)): frame.position = [behind.x, behind.y]
		if bool(frame.get("cap_lateral", false)): frame.yaw = _bearing(lateral - origin, bearing)
		if bool(frame.get("cap_derriere", false)): frame.yaw = _bearing(behind - lateral, bearing)
		if bool(frame.get("cap_arrivee", false)): frame.yaw = _bearing(end - behind, bearing)

	preload("res://game/story/performance_approach_timing.gd").prepare(spec,frames)

static func _bearing(direction: Vector2, fallback: float) -> float:
	return rad_to_deg(atan2(-direction.x, -direction.y)) if direction.length() > .01 else fallback
