class_name PlayerSwim
extends RefCounted
## La nage du joueur ([SwimRules] décide) : là où l'eau du lieu recouvre le sol assez
## profond, le corps flotte sous la surface et avance au joystick, plus lentement ; contre une
## berge assez basse, il sort de l'eau par le geste « sortir » (sans bouton). [KameModel] joue
## la nage (clips `nage` et `sur_place_eau`).

## Sonde du sol : départ au-dessus du corps, longueur (m).
const PROBE_UP: float = 2.0
const PROBE_DOWN: float = 12.0

var rules: SwimRules = SwimRules.load_default()
var swimming: bool = false
var _gestures: GestureMotion


## Un pas de nage du joueur [param player] ; faux s'il ne nage pas (le pas normal suit).
## [param raw] : joystick, [param fast] : course tenue.
func step(player: Player, raw: Vector2, fast: bool, delta: float) -> bool:
	if not rules.has_water():
		return false
	if not swimming and player.model.swim_weight > 0.0:
		player.model.swim(0.0, 0.0, 1.0, delta)  # la nage s'efface en sortant de l'eau
	var at := Vector2(player.global_position.x, player.global_position.z)
	var surface := rules.surface_at(at)
	var floor_y := floor_at(player, at)
	var deep := rules.swims(floor_y, surface)
	var shaped := player.motor.shape_input(raw)
	var dir := PlayerMotor.world_direction(shaped, player.camera_yaw)
	if not swimming:
		# Il entre dans l'eau quand le sol se dérobe et que ses pieds passent sous la surface.
		if not (deep and player.global_position.y <= surface):
			# Dans l'eau jusqu'aux genoux contre un quai : il s'y hisse aussi.
			if not is_nan(surface) and player.global_position.y < surface - 0.2:
				_try_climb_out(player, dir, surface)
			return false
		swimming = true
		player.splash.puff_at(Vector3(player.global_position.x, surface, player.global_position.z), 2.0)
	elif not deep:
		swimming = false
		player.model.swim(0.0, 0.0, 1.0, delta)
		return false
	var goal := dir.normalized() * rules.speed(shaped.length(), fast) if dir.length() > 0.01 else Vector2.ZERO
	var flat := Vector2(player.velocity.x, player.velocity.z).move_toward(goal,
		float(rules.data.get("acceleration", 4.0)) * delta)
	var y_goal := rules.body_y(surface)
	player.velocity = Vector3(flat.x, (y_goal - player.global_position.y) * 6.0, flat.y)
	player.move_and_slide()
	if flat.length() > 0.05:
		var turn := float(rules.data.get("virage", 5.0))
		var yaw := PlayerMotor.facing_yaw(flat)
		player.set_facing(player.facing + clampf(wrapf(yaw - player.facing, -PI, PI), -turn * delta, turn * delta))
	var v := flat.length()
	player.splash.enabled = Graphics.tier != "bas"
	player.splash.feed(Vector3(player.global_position.x, surface, player.global_position.z), v, false, true, delta)
	player.model.animate(0.0, 0.0, delta)
	player.model.swim(1.0, clampf(v / maxf(0.1, rules.speed(1.0, false)), 0.0, 1.0),
		rules.clip_rate(v), delta)
	_try_climb_out(player, dir, surface)
	return true


## Contre une berge assez basse, poussé vers elle : sort de l'eau (geste « sortir »).
func _try_climb_out(player: Player, dir: Vector2, surface: float) -> void:
	if dir.length() < 0.3 or not player.is_on_wall():
		return
	var reach := float(rules.data.get("sortie_regard_m", 0.7))
	var at := Vector2(player.global_position.x, player.global_position.z) + dir.normalized() * reach
	var ahead := floor_at(player, at)
	if not rules.can_climb_out(ahead, surface) or ahead - player.global_position.y < 0.3:
		return
	if _gestures == null:
		_gestures = GestureMotion.load_default()
	if player.perform("sortir", Vector3(at.x, ahead, at.y), _gestures):
		swimming = false
		player.model.swim(0.0, 0.0, 1.0, 0.0)


## Hauteur du sol sous [param at] (x, z) : rayon vers le bas, sans le joueur.
static func floor_at(player: Player, at: Vector2) -> float:
	var space := player.get_world_3d().direct_space_state
	var top := player.global_position.y + PROBE_UP
	var query := PhysicsRayQueryParameters3D.create(Vector3(at.x, top, at.y),
		Vector3(at.x, top - PROBE_DOWN, at.y))
	query.exclude = [player.get_rid()]
	var hit := space.intersect_ray(query)
	return float((hit.position as Vector3).y) if not hit.is_empty() else -INF
