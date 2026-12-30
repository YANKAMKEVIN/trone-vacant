extends RefCounted
## Une prise souple : flexion des phalanges vers la paume, après le contact du poignet.
## Les angles sont des degrés propres au geste ; les os absents ne sont pas inventés.
static func apply(skel: Skeleton3D, angles: Dictionary, targets: Dictionary = {}, weight: float = 1., contact_factors: Dictionary = {}) -> Dictionary:
 var points := {}
 for side: String in ["Left", "Right"]:
  # Une main offerte quitte progressivement les doigts courbés de l’idle ; repos réel du rig.
  var relaxed: Array=angles.get("_doigts_repos_"+side,[])
  if not relaxed.is_empty():
   for finger: String in ["Index","Middle","Ring","Pinky"]:
    for joint in range(1,4):
     var bone:=DialoguePose.bone_of(skel,side+"Hand"+finger+str(joint))
     if bone>=0:skel.set_bone_pose_rotation(bone,skel.get_bone_pose_rotation(bone).slerp(skel.get_bone_rest(bone).basis.get_rotation_quaternion(),clampf(float(relaxed[0]),0.,1.)))
  var thumb: Array=angles.get("_pouce_"+side,[])
  if not thumb.is_empty():_open_thumb(skel,side,float(thumb[0]))
  var curl: Array = angles.get("_prise_" + side, [])
  var specific:=false
  for finger: String in ["Index","Middle","Ring","Pinky"]:
   if angles.has("_prise_"+side+"_"+finger):specific=true
  if curl.is_empty() and not specific:continue
  var palm := PerformanceReach.palm(skel, side + "Hand", false)
  if palm.is_empty(): continue
  var axis: Vector3 = (palm.basis as Basis).x
  for finger: String in ["Index", "Middle", "Ring", "Pinky"]:
   var flex: Array=angles.get("_prise_"+side+"_"+finger,curl)
   if flex.is_empty():continue
   for joint in 3:
    var bone := DialoguePose.bone_of(skel, side + "Hand" + finger + str(joint + 1))
    if bone < 0: continue
    var parent := skel.get_bone_parent(bone)
    var basis := skel.global_basis * skel.get_bone_global_pose(parent).basis
    var local := (basis.inverse() * axis).normalized()
    skel.set_bone_pose_rotation(bone, Quaternion(local, deg_to_rad(float(flex[joint]))) * skel.get_bone_pose_rotation(bone))

  if not targets.is_empty():
   var pads: Dictionary=preload("res://game/characters/performance_palm.gd")._entry(skel,side+"Hand").get("points_doigts",{})
   for finger: String in pads:
    if not targets.has(side+"_"+finger):continue
    var solver:=preload("res://game/characters/performance_finger_contact.gd")
    solver.solve(skel,side,finger,pads[finger],targets[side+"_"+finger],weight*float(contact_factors.get(side,1.)))
    points[side+"_"+finger]=solver._point(skel,pads[finger])

  var tip := DialoguePose.bone_of(skel,side+"HandIndex4")
  if tip < 0:tip = DialoguePose.bone_of(skel,side+"HandIndex3")
  if tip >= 0:points[side] = PerformanceReach.point(skel,tip)
 return points


## Écarter le pouce vers l’extérieur de la paume, uniquement avec les os réellement présents.
static func _open_thumb(skel: Skeleton3D, side: String, degrees: float) -> void:
 if degrees<=0.:return
 var root:=DialoguePose.bone_of(skel,side+"HandThumb1")
 var tip:=DialoguePose.bone_of(skel,side+"HandThumb3")
 if root<0 or tip<0:return
 var palm:=PerformanceReach.palm(skel,side+"Hand",false)
 if palm.is_empty():return
 var normal: Vector3=(palm.basis as Basis).y
 var lever:=PerformanceReach.point(skel,tip)-PerformanceReach.point(skel,root)
 var axis:=lever.cross(normal).normalized()
 if axis.length_squared()<.5:axis=(palm.basis as Basis).x
 var parent:=skel.get_bone_parent(root)
 if parent<0:return
 var basis:=skel.global_basis*skel.get_bone_global_pose(parent).basis
 var local: Vector3=(basis.inverse()*axis).normalized()
 skel.set_bone_pose_rotation(root,Quaternion(local,deg_to_rad(clampf(degrees,0.,60.)))*skel.get_bone_pose_rotation(root))
