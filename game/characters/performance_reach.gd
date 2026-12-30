class_name PerformanceReach
extends RefCounted
## Contacts d'un bras avec une cible réelle, sans allonger les os. Le coude garde un pôle
## latéral ; une cible trop éloignée est bornée à la portée anatomique, jamais téléportée.


## [param tucked] : coude collé au corps (main posée sur son propre flanc) au lieu d'être sorti.
static func arm(skel: Skeleton3D, frame: Node3D, side: String, target: Vector3, weight: float, tucked: bool = false, elbow_pole: Vector3 = Vector3.INF) -> float:
	var ids: Array[int] = []
	for part: String in ["Arm", "ForeArm", "Hand"]:
		ids.append(DialoguePose.bone_of(skel, side + part))
	if ids.has(-1) or weight <= 0.0:
		return INF
	var a := point(skel, ids[0])
	var b := point(skel, ids[1])
	var c := point(skel, ids[2])
	var upper := a.distance_to(b)
	var lower := b.distance_to(c)
	if upper < 0.001 or lower < 0.001 or a.distance_to(target) < 0.001:
		return INF
	var forward := (target - a).normalized()
	var distance := clampf(a.distance_to(target), absf(upper - lower) + 0.001, upper + lower - 0.001)
	var out := -1.0 if side == "Left" else 1.0
	var pole := frame.global_basis.orthonormalized() * (Vector3(out * 0.2, -1.0, 0.35) if tucked else Vector3(out, -0.3, -0.15))
	if elbow_pole.is_finite() and elbow_pole.length_squared()>.001: pole=frame.global_basis.orthonormalized()*elbow_pole
	var bend := (pole - forward * pole.dot(forward)).normalized()
	if bend.length_squared() < 0.01:
		bend = forward.cross(Vector3.UP).normalized()
	var along := (upper * upper + distance * distance - lower * lower) / (2.0 * distance)
	var elbow := a + forward * along + bend * sqrt(maxf(0.0, upper * upper - along * along))
	var old_upper := skel.get_bone_pose_rotation(ids[0])
	var old_lower := skel.get_bone_pose_rotation(ids[1])
	turn_toward(skel, ids[0], b - a, elbow - a)
	b = point(skel, ids[1])
	c = point(skel, ids[2])
	turn_toward(skel, ids[1], c - b, (a + forward * distance) - b)
	var new_upper := skel.get_bone_pose_rotation(ids[0])
	var new_lower := skel.get_bone_pose_rotation(ids[1])
	skel.set_bone_pose_rotation(ids[0], old_upper.slerp(new_upper, weight))
	skel.set_bone_pose_rotation(ids[1], old_lower.slerp(new_lower, weight))
	return point(skel, ids[2]).distance_to(target)


## Deux paumes se rejoignent sans étirer les bras ; doigts parallèles pour une prise côte à côte.
static func hold_hand(skel: Skeleton3D, frame: Node3D, side: String, partner: Skeleton3D,
		hand: String, weight: float, parallel_fingers: bool = false, tucked: bool = false, surface_shift: Vector3 = Vector3.ZERO, elbow_pole: Vector3 = Vector3.INF) -> float:
	if weight <= 0.0 or not is_instance_valid(partner): return INF
	var own := palm(skel, side + "Hand", false)
	var other := palm(partner, hand)
	if own.is_empty() or other.is_empty(): return INF
	var bone := DialoguePose.bone_of(skel, side + "Hand")
	var own_frame: Basis = own.basis
	var other_frame: Basis = other.basis
	var desired := Basis(-other_frame.x, -other_frame.y, other_frame.z) if parallel_fingers else Basis(other_frame.x, -other_frame.y, -other_frame.z)
	var turn := desired * own_frame.inverse()
	var world := skel.global_basis
	var basis := turn * world * skel.get_bone_global_pose(bone).basis
	var goal: Vector3 = (other.center as Vector3) + surface_shift
	var wanted: Vector3 = goal - turn * (own.center - own.wrist)
	arm(skel, frame, side, wanted, weight, tucked, elbow_pole)
	var pose := skel.get_bone_global_pose(bone)
	var current := (world * pose.basis).orthonormalized().get_rotation_quaternion()
	pose.basis = world.inverse() * Basis(current.slerp(basis.orthonormalized().get_rotation_quaternion(), weight))
	skel.set_bone_global_pose(bone, pose)
	var actual := palm(skel, side + "Hand", false)
	return (actual.center as Vector3).distance_to(goal)


## Poser la paume sur une dalle, sans tirer le bras ni faire traverser la pierre aux doigts.
static func touch_surface(skel: Skeleton3D, frame: Node3D, side: String,
		target: Vector3, weight: float, straight_fingers: bool = false, surface_normal: Vector3 = Vector3.UP,
		finger_direction: Vector3 = Vector3.INF, elbow_pole: Vector3 = Vector3.INF, straight_blend: float = 1.) -> float:
	if weight <= 0.0: return INF
	var digit_weight:=weight*clampf(straight_blend,0.,1.)
	if straight_fingers:
		for finger: String in ["Index", "Middle", "Ring", "Pinky"]:
			for joint in range(1, 4):
				var digit := DialoguePose.bone_of(skel, side + "Hand" + finger + str(joint))
				if digit >= 0:
					skel.set_bone_pose_rotation(digit, skel.get_bone_pose_rotation(digit).slerp(skel.get_bone_rest(digit).basis.get_rotation_quaternion(), digit_weight))
	var own := palm(skel, side + "Hand", false)
	if own.is_empty(): return INF
	var normal := surface_normal.normalized()
	if normal.length_squared() < .5: return INF
	var forward := finger_direction if finger_direction.is_finite() else -frame.global_basis.z
	forward -= normal * forward.dot(normal)
	if forward.length_squared() < .01:
		forward = Vector3.DOWN - normal * Vector3.DOWN.dot(normal)
	if forward.length() < .001: return INF
	forward = forward.normalized()
	var desired := Basis(normal.cross(forward), normal, forward)
	var turn := desired * (own.basis as Basis).inverse()
	var wanted := target - turn * ((own.center as Vector3) - (own.wrist as Vector3))
	var bone := DialoguePose.bone_of(skel, side + "Hand")
	var world := skel.global_basis
	var basis := turn * world * skel.get_bone_global_pose(bone).basis
	arm(skel, frame, side, wanted, weight, false, elbow_pole)
	var pose := skel.get_bone_global_pose(bone)
	var current := (world * pose.basis).orthonormalized().get_rotation_quaternion()
	pose.basis = world.inverse() * Basis(current.slerp(basis.orthonormalized().get_rotation_quaternion(), weight))
	skel.set_bone_global_pose(bone, pose)
	if straight_fingers: preload("res://game/characters/performance_palm.gd").lift_thumb(skel, side, digit_weight)
	var actual := palm(skel, side + "Hand", false)
	return (actual.center as Vector3).distance_to(target)


## Présentation d'un petit objet : la paume s'ouvre vers le haut avant le contact.
static func offer(skel: Skeleton3D, frame: Node3D, side: String) -> void:
	var own := palm(skel, side + "Hand", false)
	if own.is_empty(): return
	var forward := -frame.global_basis.z
	forward.y = 0.0
	if forward.length() < .001: return
	forward = forward.normalized()
	var desired := Basis(Vector3.UP.cross(forward), Vector3.UP, forward)
	var bone := DialoguePose.bone_of(skel, side + "Hand")
	var pose := skel.get_bone_global_pose(bone)
	pose.basis = skel.global_basis.inverse() * desired * (own.basis as Basis).inverse() * skel.global_basis * pose.basis
	skel.set_bone_global_pose(bone, pose)


## Repère mesuré entre poignet, base de l'index et base du pouce.
static func palm(skel: Skeleton3D, hand: String, exported: bool = true) -> Dictionary:
	var measured := preload("res://game/characters/performance_palm.gd").measured(skel, hand, exported)
	if not measured.is_empty(): return measured
	var points: Array[Vector3] = []
	var performed := skel.get_node_or_null("JeuCorps") as PerformancePose
	for suffix: String in ["", "Index1"]:
		var name_ := hand + suffix
		var bone := DialoguePose.bone_of(skel, name_)
		if bone < 0: return {}
		points.append(performed.last_points.get(name_, point(skel, bone)) if exported and performed != null else point(skel, bone))
	var forward := points[1] - points[0]
	var thumb := DialoguePose.bone_of(skel, hand + "Thumb1")
	var lateral: Vector3
	if thumb >= 0:
		var thumb_point: Vector3 = performed.last_points.get(hand+"Thumb1",point(skel,thumb)) if exported and performed != null else point(skel,thumb)
		lateral = (thumb_point-points[0]) * (-1.0 if hand.begins_with("Left") else 1.0)
	else:
		# Certains rigs n'ont que le poignet et l'index. Le repos en T donne alors le plan de paume.
		var wrist := DialoguePose.bone_of(skel,hand)
		var index := DialoguePose.bone_of(skel,hand+"Index1")
		var rest := skel.get_bone_global_rest(wrist)
		var along := skel.get_bone_global_rest(index).origin-rest.origin
		var across := Vector3.DOWN.cross(along).normalized()
		lateral = skel.global_basis * skel.get_bone_global_pose(wrist).basis * rest.basis.inverse() * across
	if forward.length() < .001: return {}
	forward = forward.normalized()
	lateral = lateral - forward * lateral.dot(forward)
	if lateral.length() < .001: return {}
	lateral = lateral.normalized()
	return {"wrist":points[0], "center":points[0].lerp(points[1], .5),
		"basis":Basis(lateral, forward.cross(lateral).normalized(), forward)}


static func point(skel: Skeleton3D, bone: int) -> Vector3:
	return skel.global_transform * skel.get_bone_global_pose(bone).origin


static func turn_toward(skel: Skeleton3D, bone: int, from: Vector3, to: Vector3) -> void:
	if from.length_squared() < 0.000001 or to.length_squared() < 0.000001:
		return
	var pose := skel.get_bone_global_pose(bone)
	var world := skel.global_basis
	var rotation := Basis(Quaternion(from.normalized(), to.normalized()))
	pose.basis = world.inverse() * rotation * world * pose.basis
	skel.set_bone_global_pose(bone, pose)


## Le repère de face vient du repos du rig : indépendant de l'axe propre de l'os Mixamo.
static func look(skel: Skeleton3D, frame: Node3D, target: Vector3, maximum_degrees: float = 38.0) -> float:
	var head := DialoguePose.bone_of(skel, "Head")
	if head < 0:
		return INF
	var rest := skel.global_basis * skel.get_bone_global_rest(head).basis
	var local_forward := rest.inverse() * -frame.global_basis.z
	var current := (skel.global_basis * skel.get_bone_global_pose(head).basis * local_forward).normalized()
	var toward := (target - point(skel, head)).normalized()
	var rotation := Quaternion(current, toward)
	var angle := rotation.get_angle()
	var limit := deg_to_rad(clampf(maximum_degrees,0.0,38.0))
	if angle > limit:
		rotation = Quaternion.IDENTITY.slerp(rotation, limit / angle)
	var pose := skel.get_bone_global_pose(head)
	pose.basis = skel.global_basis.inverse() * Basis(rotation) * skel.global_basis * pose.basis
	skel.set_bone_global_pose(head, pose)
	var final := (skel.global_basis * pose.basis * local_forward).normalized()
	return rad_to_deg(final.angle_to(toward))
