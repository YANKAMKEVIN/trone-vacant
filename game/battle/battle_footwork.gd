class_name BattleFootwork
extends SkeletonModifier3D
## Deux appuis en coordonnées monde : le pied porteur ne suit jamais la translation du corps.

var last_feet: Array[Vector3] = []
var support: int = -1
var step_index: int = 0
var pelvis_drop: float = 0.0
var progress: float = 0.0
var _start: Array[Transform3D] = []
var _legs: Array[Vector3i] = []
var _delta: Vector3
var _steps: int = 2
var _lift: float = 0.08
var _lunge: bool = false
var _fade: Tween
var _frame: Node3D
var _guarded: bool = false
var _lead: int = 0
var _burst: bool = false
var _height_scale: float = 1.0


static func of(figure: Node3D) -> BattleFootwork:
	var sk := BattleEquipment.skeleton_of(figure)
	if sk == null:
		return null
	var old := sk.get_node_or_null("AppuisCombat") as BattleFootwork
	if old != null:
		return old
	var feet := BattleFootwork.new()
	feet.name = "AppuisCombat"
	feet._frame = figure.get_parent() as Node3D
	for side in ["Left", "Right"]:
		var ids := Vector3i(DialoguePose.bone_of(sk, side + "UpLeg"),
			DialoguePose.bone_of(sk, side + "Leg"), DialoguePose.bone_of(sk, side + "Foot"))
		if mini(ids.x, mini(ids.y, ids.z)) < 0:
			feet.free()
			return null
		feet._legs.append(ids)
	feet.active = false
	sk.add_child(feet)
	# Les tissus reçoivent les jambes corrigées, pas les jambes glissantes de la source.
	sk.move_child(feet, 0)
	return feet


static func stop(figure: Node3D) -> void:
	var sk := BattleEquipment.skeleton_of(figure)
	var feet := sk.get_node_or_null("AppuisCombat") as BattleFootwork if sk != null else null
	if feet == null:
		return
	if feet._fade != null and feet._fade.is_valid():
		feet._fade.kill()
	feet.active = false
	feet.influence = 0.0
	feet.last_feet.clear()


func begin(delta: Vector3, height: float, lunge: bool = false) -> void:
	_guarded = false
	_burst = false
	_height_scale = height / 1.7
	if _fade != null and _fade.is_valid():
		_fade.kill()
	var sk := get_skeleton()
	var previous := _start.duplicate()
	var keep := active and last_feet.size() == 2
	_start.clear()
	for side in 2:
		var pose := sk.global_transform * sk.get_bone_global_pose(_legs[side].z)
		if keep:
			pose.origin = last_feet[side]
			pose.basis = (previous[side] as Transform3D).basis
		else:
			pose.origin.y = sk.to_global(sk.get_bone_global_rest(_legs[side].z).origin).y
		_start.append(pose)
	_delta = _frame.global_basis * delta if _frame != null else delta
	_lunge = lunge
	var data: Dictionary = BattleMotions.data().appuis
	var stride := float(data.pas_m) * height / 1.7
	_steps = maxi(2, int(ceil(delta.length() / stride)))
	if _steps % 2 != 0:
		_steps += 1
	_lift = float(data.levee_m) * height / 1.7
	progress = 0.0
	influence = 1.0
	active = true


## Pas chassés : le pied du côté du déplacement part, l'autre rassemble sans le dépasser.
func begin_guarded(delta: Vector3, height: float) -> void:
	begin(delta, height)
	_guarded = true
	var data: Dictionary = BattleMotions.data().appuis.garde
	_steps = maxi(1, int(ceil(delta.length() / (float(data.pas_m) * height / 1.7)))) * 2
	_lift = float(data.levee_m) * height / 1.7
	_lead = 0 if (_start[0].origin as Vector3).dot(_delta) >= (_start[1].origin as Vector3).dot(_delta) else 1


func begin_burst(delta: Vector3, height: float) -> void:
	begin(delta, height)
	_burst = true


## La progression du bassin est lissée : sa pente maximale vaut 1,5, cadence comprise.
func travel_seconds(distance: float, pace: float) -> float:
	var seconds := 1.5 * distance / pace
	return maxf(seconds, 1.5 * _steps / float(BattleMotions.data().appuis.garde.cadence_max)) \
		if _guarded else seconds


func release(speed: float) -> void:
	_fade = create_tween()
	if not _lunge and not _guarded and not _burst and progress >= 1.0:
		_fade.tween_property(self, "progress", 1.0 + 1.0 / _steps,
			float(BattleMotions.data().appuis.rassembler_s) / speed)
	_fade.tween_property(self, "influence", 0.0,
		float(BattleMotions.data().appuis.fondu_s) / speed)
	_fade.tween_callback(func() -> void: active = false)


func wait_idle() -> void:
	while _fade != null and _fade.is_valid() and _fade.is_running():
		await get_tree().process_frame


func target(side: int) -> Vector3:
	if _burst:
		var phase := BattleBurstTravel.phases(clampf(progress, 0.0, 1.0))
		var spec := BattleBurstTravel.data()
		var split := _delta.normalized() * float(spec.ecart_pieds_m) * (1 if side == 0 else -1)
		return _start[side].origin + _delta * float(phase.avance) \
			+ (Vector3.UP * float(spec.levee_m) + split) * float(phase.vol) * _height_scale
	if _guarded:
		return _guard_target(side)
	var k := clampf(progress, 0.0, 1.0 if _lunge else 1.0 + 1.0 / _steps)
	if _lunge:
		# Le pied arrière pousse ; le pied avant se pose avant l'instant du contact.
		support = 1
		var swing := clampf(k / float(BattleMotions.data().appuis.pose_avant), 0.0, 1.0)
		return _start[side].origin if side == 1 else _start[side].origin \
			+ _delta * smoothstep(0, 1, swing) + Vector3.UP * _lift * sin(PI * swing)
	var phase := k * _steps
	step_index = mini(_steps, int(phase))
	var swing_side := step_index % 2
	support = 1 - swing_side
	var previous := step_index - 1 if side != swing_side else step_index - 2
	var before := 0.0 if previous < 0 else minf(1.0, float(previous + 1.5) / _steps)
	if side != swing_side:
		return _start[side].origin + _delta * before
	var after := minf(1.0, float(step_index + 1.5) / _steps)
	var swing := clampf(phase - step_index, 0.0, 1.0)
	return _start[side].origin + _delta * lerpf(before, after, smoothstep(0, 1, swing)) \
		+ Vector3.UP * _lift * sin(PI * swing)


func _guard_target(side: int) -> Vector3:
	var phase := clampf(progress, 0.0, 1.0) * _steps
	step_index = mini(_steps, int(phase))
	var swing_side := (step_index + _lead) % 2
	support = 1 - swing_side
	var offset := 0 if side == _lead else 1
	var completed := floorf(float(step_index + 1 - offset) / 2.0)
	var part := completed / float(_steps / 2)
	var swing := 0.0
	if side == swing_side and step_index < _steps:
		swing = phase - step_index
		part += smoothstep(0.0, 1.0, swing) / float(_steps / 2)
	return _start[side].origin + _delta * part + Vector3.UP * _lift * sin(PI * swing)


func gait_phase() -> float:
	return fposmod(progress * _steps * 0.5, 1.0)


func _process_modification_with_delta(_seconds: float) -> void:
	var sk := get_skeleton()
	var goals: Array[Vector3] = [target(0), target(1)]
	pelvis_drop = 0.0
	for side in 2:
		var ids := _legs[side]
		var hip := sk.to_global(sk.get_bone_global_pose(ids.x).origin)
		var knee := sk.to_global(sk.get_bone_global_pose(ids.y).origin)
		var ankle := sk.to_global(sk.get_bone_global_pose(ids.z).origin)
		var reach := hip.distance_to(knee) + knee.distance_to(ankle) - 0.002
		var horizontal := Vector2(hip.x - goals[side].x, hip.z - goals[side].z).length()
		pelvis_drop = maxf(pelvis_drop, hip.y - goals[side].y \
			- sqrt(maxf(0.0, reach * reach - horizontal * horizontal)))
	pelvis_drop = clampf(pelvis_drop, 0.0, float(BattleMotions.data().appuis.flexion_max_m))
	var hips := DialoguePose.bone_of(sk, "Hips")
	if hips >= 0:
		var pose := sk.get_bone_global_pose(hips)
		pose.origin -= sk.global_basis.inverse() * Vector3.UP * pelvis_drop
		sk.set_bone_global_pose(hips, pose)
	last_feet.clear()
	for side in 2:
		_solve(sk, _legs[side], sk.to_local(goals[side]), _start[side].basis)
		last_feet.append(sk.to_global(sk.get_bone_global_pose(_legs[side].z).origin))


func _solve(sk: Skeleton3D, ids: Vector3i, goal: Vector3, world_basis: Basis) -> void:
	var a := sk.get_bone_global_pose(ids.x)
	var b := sk.get_bone_global_pose(ids.y)
	var c := sk.get_bone_global_pose(ids.z)
	var upper := a.origin.distance_to(b.origin)
	var lower := b.origin.distance_to(c.origin)
	var direction := (goal - a.origin).normalized()
	var length := clampf(a.origin.distance_to(goal), absf(upper - lower) + 0.001,
		upper + lower - 0.001)
	var cosine := clampf((upper * upper + length * length - lower * lower) \
		/ (2 * upper * length), -1, 1)
	var pole := Vector3.BACK
	var bend := (pole - direction * pole.dot(direction)).normalized()
	var knee := a.origin + direction * upper * cosine \
		+ bend * upper * sqrt(1 - cosine * cosine)
	a.basis = Basis(Quaternion((b.origin - a.origin).normalized(),
		(knee - a.origin).normalized())) * a.basis
	sk.set_bone_global_pose(ids.x, a)
	b = sk.get_bone_global_pose(ids.y)
	c = sk.get_bone_global_pose(ids.z)
	b.basis = Basis(Quaternion((c.origin - b.origin).normalized(),
		(goal - b.origin).normalized())) * b.basis
	sk.set_bone_global_pose(ids.y, b)
	c = sk.get_bone_global_pose(ids.z)
	c.basis = sk.global_basis.inverse() * world_basis
	sk.set_bone_global_pose(ids.z, c)
