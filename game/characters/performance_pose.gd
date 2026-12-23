class_name PerformancePose
extends SkeletonModifier3D
## Poses de jeu par-dessus le repos, dans le repère du corps. Les pieds gardent leur hauteur :
## la flexion des jambes abaisse le bassin, plutôt que d'enfoncer le personnage dans le sol.

var frame: Node3D
var angles: Dictionary = {}
var breath: float = 0.0
var clock: float = 0.0
var last_foot_error: float = 0.0
var last_hip_drop: float = 0.0
var last_face: Vector3 = Vector3.INF
var last_hands: Dictionary = {}
var contacts: Dictionary = {}
var contact_weight: float = 0.0
var focus: Dictionary = {}
var focus_point: Vector3 = Vector3.INF
var last_contact_error: Dictionary = {}
var last_gaze_error: float = INF


static func attach(model: CharacterModel) -> PerformancePose:
	if model == null or model.skeleton == null:
		return null
	var pose := PerformancePose.new()
	pose.name = "JeuCorps"
	pose.frame = model
	model.skeleton.add_child(pose)
	return pose


func _process_modification_with_delta(delta: float) -> void:
	var skel := get_skeleton()
	if skel == null or not is_instance_valid(frame):
		return
	clock += delta
	var hips := DialoguePose.bone_of(skel, "Hips")
	var feet := [DialoguePose.bone_of(skel, "LeftFoot"), DialoguePose.bone_of(skel, "RightFoot")]
	if hips < 0 or feet[0] < 0 or feet[1] < 0:
		return
	var height := _feet_y(skel, feet)
	var to_skel := skel.global_basis.orthonormalized().inverse() * frame.global_basis.orthonormalized()
	# Prendre tous les repères avant les retouches : sinon une rotation du buste entraîne
	# deux fois celle des bras dans les chaînes hiérarchiques.
	var turns: Array = []
	for name_: String in angles:
		var bone := DialoguePose.bone_of(skel, name_)
		if bone < 0:
			continue
		var parent := skel.get_bone_parent(bone)
		var basis := skel.get_bone_global_pose(parent).basis.orthonormalized() if parent >= 0 else Basis()
		var a := Vector3(angles[name_][0], angles[name_][1], angles[name_][2])
		if name_ == "Spine2":
			a.x += sin(clock * TAU / 2.8) * breath
		turns.append([bone, basis, a])
	for turn: Array in turns:
		skel.set_bone_pose_rotation(turn[0], DialoguePose.local_turn(
			skel.get_bone_pose_rotation(turn[0]), turn[1], to_skel, turn[2]))
	var lift := _feet_y(skel, feet) - height
	last_hip_drop = lift
	var parent := skel.get_bone_parent(hips)
	var parent_basis := skel.global_basis * (skel.get_bone_global_pose(parent).basis if parent >= 0 else Basis())
	skel.set_bone_pose_position(hips, skel.get_bone_pose_position(hips) - parent_basis.inverse() * Vector3.UP * lift)
	last_foot_error = absf(_feet_y(skel, feet) - height)
	for side: String in contacts:
		var target := _target(contacts[side])
		if target != Vector3.INF:
			last_contact_error[side] = PerformanceReach.arm(skel, frame, side, target, contact_weight)
	var wanted := _target(focus)
	if wanted != Vector3.INF:
		focus_point = wanted if focus_point == Vector3.INF else focus_point.lerp(wanted, 1.0 - exp(-5.0 * delta))
		last_gaze_error = PerformanceReach.look(skel, frame, focus_point)
	var head := DialoguePose.bone_of(skel, "Head")
	if head >= 0:
		last_face = skel.global_transform * skel.get_bone_global_pose(head).origin + Vector3.UP * 0.08
	for side: String in ["Left", "Right"]:
		var hand := DialoguePose.bone_of(skel, side + "Hand")
		if hand >= 0:
			last_hands[side] = frame.to_local(skel.global_transform * skel.get_bone_global_pose(hand).origin)


func _feet_y(skel: Skeleton3D, feet: Array) -> float:
	var left := skel.global_transform * skel.get_bone_global_pose(feet[0]).origin
	var right := skel.global_transform * skel.get_bone_global_pose(feet[1]).origin
	return minf(left.y, right.y)


func _target(binding: Dictionary) -> Vector3:
	var skel := binding.get("skeleton") as Skeleton3D
	if not is_instance_valid(skel):
		return Vector3.INF
	var bone := DialoguePose.bone_of(skel, str(binding.get("os", "Head")))
	if bone < 0:
		return Vector3.INF
	var performed := skel.get_node_or_null("JeuCorps") as PerformancePose
	if str(binding.get("os", "Head")) == "Head" and performed != null and performed.last_face != Vector3.INF:
		return performed.last_face + (binding.get("decalage", Vector3.ZERO) as Vector3)
	return PerformanceReach.point(skel, bone) + (binding.get("decalage", Vector3.ZERO) as Vector3)
