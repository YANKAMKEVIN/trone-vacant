extends SkeletonModifier3D
## Mesurer avant que Godot ne restaure les poses précédant les modificateurs.
var weapon:Node3D
var requested:=false
var report:Dictionary={}
func _process_modification_with_delta(_delta:float):
 if not requested or not is_instance_valid(weapon):return
 requested=false;report={"paumes":{},"erreur_os":0.,"echelle":weapon.global_basis.get_scale()}
 var skel:=get_skeleton();var along:=weapon.global_basis.y.normalized()
 for side:String in ["Left","Right"]:
  var palm:=PerformanceReach.palm(skel,side+"Hand",false)
  var delta:Vector3=palm.center-weapon.global_position
  report.paumes[side]=(delta-along*delta.dot(along)).length()
  for parts:Array in [["Arm","ForeArm"],["ForeArm","Hand"]]:
   var a:=DialoguePose.bone_of(skel,side+str(parts[0]));var b:=DialoguePose.bone_of(skel,side+str(parts[1]))
   var actual:=PerformanceReach.point(skel,a).distance_to(PerformanceReach.point(skel,b))
   var rest_a:=skel.global_transform*skel.get_bone_global_rest(a).origin
   var rest_b:=skel.global_transform*skel.get_bone_global_rest(b).origin
   report.erreur_os=maxf(float(report.erreur_os),absf(actual-rest_a.distance_to(rest_b)))
