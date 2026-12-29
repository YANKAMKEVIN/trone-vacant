extends RefCounted
## Une prise souple : flexion des phalanges vers la paume, après le contact du poignet.
## Les angles sont des degrés propres au geste ; les os absents ne sont pas inventés.
static func apply(skel: Skeleton3D, angles: Dictionary) -> Dictionary:
 var points := {}
 for side: String in ["Left", "Right"]:
  var curl: Array = angles.get("_prise_" + side, [])
  if curl.is_empty(): continue
  var palm := PerformanceReach.palm(skel, side + "Hand", false)
  if palm.is_empty(): continue
  var axis: Vector3 = (palm.basis as Basis).x
  for finger: String in ["Index", "Middle", "Ring", "Pinky"]:
   for joint in 3:
    var bone := DialoguePose.bone_of(skel, side + "Hand" + finger + str(joint + 1))
    if bone < 0: continue
    var parent := skel.get_bone_parent(bone)
    var basis := skel.global_basis * skel.get_bone_global_pose(parent).basis
    var local := (basis.inverse() * axis).normalized()
    skel.set_bone_pose_rotation(bone, Quaternion(local, deg_to_rad(float(curl[joint]))) * skel.get_bone_pose_rotation(bone))

  var tip := DialoguePose.bone_of(skel,side+"HandIndex4")
  if tip < 0:tip = DialoguePose.bone_of(skel,side+"HandIndex3")
  if tip >= 0:points[side] = PerformanceReach.point(skel,tip)
 return points
