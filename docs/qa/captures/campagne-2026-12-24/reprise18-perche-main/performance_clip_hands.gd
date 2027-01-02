extends RefCounted
## Raccord optatif d’une main libre depuis sa dernière pose réellement jouée, après les retouches du corps.
static func prepare(pose:Node,sample:Dictionary,clip:String):
 if pose==null:return
 var sides:Array=sample.get("clip_hands",[])
 var duration:=maxf(0.,float(sample.get("clip_blend",0.)))
 var elapsed:=float(sample.get("clip_time",0.))
 if clip.is_empty() or sides.is_empty() or duration<=0. or elapsed>=duration or bool(sample.get("clip_end",false)):
  pose.clip_hands.clear();return
 var state:Dictionary=pose.clip_hands
 if str(state.get("clip",""))!=clip or elapsed<float(state.get("elapsed",-1.)):
  var sources:Dictionary={}
  for side:String in sides:
   if pose.last_palm_frames.has(side):
    var elbow:Vector3=pose.last_points.get(side+"ForeArm",Vector3.ZERO)
    var shoulder:Vector3=pose.last_points.get(side+"Arm",elbow)
    sources[side]={"hand":pose.last_palm_frames[side],"pole":elbow-shoulder}
  state={"clip":clip,"sources":sources}
 state.elapsed=elapsed;state.duration=duration;pose.clip_hands=state
static func apply(pose:Node,skel:Skeleton3D,frame:Node3D):
 var state:Dictionary=pose.clip_hands
 if state.is_empty():return
 var weight:=smoothstep(0.,float(state.duration),float(state.elapsed))
 for side:String in state.sources:
  var bone:=DialoguePose.bone_of(skel,side+"Hand")
  if bone<0:continue
  var source:Dictionary=state.sources[side]
  var before:Transform3D=source.hand
  var current:=skel.global_transform*skel.get_bone_global_pose(bone)
  var shoulder:=DialoguePose.bone_of(skel,side+"Arm");var elbow:=DialoguePose.bone_of(skel,side+"ForeArm")
  var current_pole:=PerformanceReach.point(skel,elbow)-PerformanceReach.point(skel,shoulder)
  var pole:Vector3=(source.pole as Vector3).lerp(current_pole,weight)
  pole=frame.global_basis.orthonormalized().inverse()*pole
  PerformanceReach.arm(skel,frame,side,before.origin.lerp(current.origin,weight),1.,false,pole)
  var wanted:=Basis(before.basis.orthonormalized().get_rotation_quaternion().slerp(current.basis.orthonormalized().get_rotation_quaternion(),weight))*Basis.from_scale(current.basis.get_scale())
  var hand:=skel.get_bone_global_pose(bone)
  hand.basis=skel.global_basis.inverse()*wanted;skel.set_bone_global_pose(bone,hand)
  var tip:=DialoguePose.bone_of(skel,side+"HandIndex4")
  if tip<0:tip=DialoguePose.bone_of(skel,side+"HandIndex3")
  if tip>=0:pose.last_fingers[side]=PerformanceReach.point(skel,tip)
