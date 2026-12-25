extends SkeletonModifier3D
## Après le jeu du corps : le coin du papier suit les doigts, sa surface reste lisible
## pour le porteur plutôt que de reprendre le roulis arbitraire du poignet Mixamo.
var frame: Node3D
var paper: Node3D
var hand: String
var width: float
var take: WeakRef
var fingers: Array

func _process_modification_with_delta(_delta: float) -> void:
	if not is_instance_valid(paper) or not is_instance_valid(frame): return
	var skeleton := get_skeleton()
	var performed := skeleton.get_node_or_null("JeuCorps") as PerformancePose
	var weight := performed.contact_weight if performed != null else 0.0
	var basis := frame.global_basis.orthonormalized() * Basis(Vector3.RIGHT, -.3)
	for side: String in ["LeftHand", "RightHand"]:
		var own := PerformanceReach.palm(skeleton, side, false)
		if own.is_empty(): continue
		var desired := Basis(basis.x, -basis.z, basis.y)
		var turn := desired * (own.basis as Basis).inverse()
		var id := DialoguePose.bone_of(skeleton, side)
		var pose := skeleton.get_bone_global_pose(id)
		var current := (skeleton.global_basis * pose.basis).orthonormalized().get_rotation_quaternion()
		var wanted := (turn * skeleton.global_basis * pose.basis).orthonormalized().get_rotation_quaternion()
		pose.basis = skeleton.global_basis.inverse() * Basis(current.slerp(wanted, weight))
		skeleton.set_bone_global_pose(id, pose)
	var palm := PerformanceReach.palm(skeleton, hand, false)
	if palm.is_empty(): return
	var bone := DialoguePose.bone_of(skeleton, hand)
	var wrist := skeleton.global_transform * skeleton.get_bone_global_pose(bone)
	var center: Vector3 = palm.center + basis * Vector3(width * .42, .045, .008)
	paper.transform = wrist.affine_inverse() * Transform3D(basis, center)
	if weight > .95:
		var target := center
		var owner_take: ScenePerformance = take.get_ref() if take != null else null
		if owner_take != null and not owner_take.playing:
			var director := owner_take.place.story
			if director.runner != null and director.runner.index >= 0 and str(director.runner.current().get("objet", "")) != "lettre":
				var partner := StagingCast.find(owner_take.place, director.cast, owner_take.place.player.hero)
				if not partner.is_empty(): target = StagingCast.face_of(partner, 1.48)
		PerformanceReach.look(skeleton, frame, target)
	var right := PerformanceReach.palm(skeleton, "RightHand", false)
	if not right.is_empty():
		var edge := center + basis * Vector3(width * .44, -.045, 0)
		var target: Vector3 = edge - ((right.center as Vector3) - (right.wrist as Vector3))
		var id := DialoguePose.bone_of(skeleton, "RightHand")
		var wanted := skeleton.global_basis * skeleton.get_bone_global_pose(id).basis
		PerformanceReach.arm(skeleton, frame, "Right", target, weight)
		var pose := skeleton.get_bone_global_pose(id)
		pose.basis = skeleton.global_basis.inverse() * wanted
		skeleton.set_bone_global_pose(id, pose)
		right = PerformanceReach.palm(skeleton, "RightHand", false)
		paper.set_meta("prises", {"gauche":palm.center, "droite":right.center, "cible_droite":edge, "centre":center})
	# Les phalanges se replient autour des bords au lieu de présenter deux paumes plates.
	for side: String in ["LeftHand", "RightHand"]:
		for finger: String in ["Index", "Middle", "Ring", "Pinky"]:
			for joint in mini(3, fingers.size()):
				var id := DialoguePose.bone_of(skeleton, side + finger + str(joint + 1))
				if id < 0: continue
				var pose := skeleton.get_bone_global_pose(id)
				var turn := Basis(basis.x, deg_to_rad(float(fingers[joint])) * weight)
				pose.basis = skeleton.global_basis.inverse() * turn * skeleton.global_basis * pose.basis
				skeleton.set_bone_global_pose(id, pose)
