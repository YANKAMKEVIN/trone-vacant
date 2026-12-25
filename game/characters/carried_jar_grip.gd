extends SkeletonModifier3D
## Deux contacts sur la vraie jarre, après l'animation des jambes ; les os ne s'allongent pas.
var frame: Node3D
var jar: Node3D
var settings: Dictionary
var weight: float = 1.0
var lean: float = 24.0
var last_errors: Dictionary = {}
var last_palms: Dictionary = {}

func _process_modification_with_delta(_delta: float) -> void:
 last_errors.clear()
 last_palms.clear()
 var skel := get_skeleton()
 if skel == null or not is_instance_valid(frame) or not is_instance_valid(jar) or weight <= 0.0: return
 if lean > 0.0: _lean(skel)
 for side: String in ["Left", "Right"]:
  var offset: Array = settings["main_gauche" if side == "Left" else "main_droite"]
  var local := Vector3(offset[0], offset[1], offset[2])
  var basis := frame.global_basis.orthonormalized()
  var target := jar.global_position + basis * local
  var normal := basis * Vector3(local.x, 0, local.z).normalized()
  var desired := Basis(normal.cross(Vector3.UP), normal, Vector3.UP).orthonormalized()
  var palm := PerformanceReach.palm(skel, side + "Hand", false)
  if palm.is_empty(): continue
  var turn := desired * (palm.basis as Basis).inverse()
  var wrist: Vector3 = target - turn * ((palm.center as Vector3) - (palm.wrist as Vector3))
  var bone := DialoguePose.bone_of(skel, side + "Hand")
  var world := skel.global_basis
  var wanted := turn * world * skel.get_bone_global_pose(bone).basis
  PerformanceReach.arm(skel, frame, side, wrist, weight)
  var pose := skel.get_bone_global_pose(bone)
  var current := (world * pose.basis).orthonormalized().get_rotation_quaternion()
  pose.basis = world.inverse() * Basis(current.slerp(wanted.orthonormalized().get_rotation_quaternion(), weight))
  skel.set_bone_global_pose(bone, pose)
  _fingers(skel, side, desired.x)
  palm = PerformanceReach.palm(skel, side + "Hand", false)
  last_errors[side] = (palm.center as Vector3).distance_to(target)
  last_palms[side] = palm.center

func _lean(skel: Skeleton3D) -> void:
 var to_skel := skel.global_basis.orthonormalized().inverse() * frame.global_basis.orthonormalized()
 var turns: Array = []
 for name_: String in ["Spine", "Spine2"]:
  var bone := DialoguePose.bone_of(skel, name_)
  if bone < 0: continue
  var parent := skel.get_bone_parent(bone)
  turns.append([bone, skel.get_bone_global_pose(parent).basis.orthonormalized()])
 for entry: Array in turns:
  skel.set_bone_pose_rotation(entry[0], DialoguePose.local_turn(skel.get_bone_pose_rotation(entry[0]), entry[1], to_skel, Vector3(lean * .5 * weight, 0, 0)))

func _fingers(skel: Skeleton3D, side: String, axis: Vector3) -> void:
 var angles: Array = settings.get("doigts_deg", [])
 for finger: String in ["Index", "Middle", "Ring", "Pinky"]:
  for joint in mini(3, angles.size()):
   var bone := DialoguePose.bone_of(skel, side + "Hand" + finger + str(joint + 1))
   if bone < 0: continue
   var pose := skel.get_bone_global_pose(bone)
   pose.basis = skel.global_basis.inverse() * Basis(axis, deg_to_rad(float(angles[joint])) * weight) * skel.global_basis * pose.basis
   skel.set_bone_global_pose(bone, pose)
