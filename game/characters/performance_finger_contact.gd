extends RefCounted
## Point de pulpe mesuré dans le vrai maillage dérivé ; les deux dernières phalanges restent des charnières.
const PATH := "res://data/personnages/contacts_doigts.json"
static var _data: Dictionary={}
static func solve(skel: Skeleton3D, side: String, finger: String, pad: Dictionary, target: Vector3, weight: float) -> void:
 if weight<=0. or not target.is_finite():return
 if _data.is_empty():_data=DataFile.load_dict(PATH,false)
 var chain: Array[int]=[]
 var before: Array[Quaternion]=[]
 for joint in range(1,4):
  var bone:=DialoguePose.bone_of(skel,side+"Hand"+finger+str(joint))
  if bone<0:return
  chain.append(bone)
  before.append(skel.get_bone_pose_rotation(bone))
 var total: Array[float]=[0.,0.,0.]
 var iterations:=clampi(int(pad.get("iterations",_data.iterations)),1,32)
 var amplitude:=clampf(float(pad.get("amplitude_charniere_rad",_data.amplitude_charniere_rad)),0.,PI*.5)
 for iteration in iterations:
  for index in [2,1,0]:
   var bone:=chain[index]
   var frame:=skel.global_transform*skel.get_bone_global_pose(bone)
   var tip: Vector3=_point(skel,pad)
   var from:=tip-frame.origin
   var to:=target-frame.origin
   if from.length_squared()<1e-8 or to.length_squared()<1e-8:continue
   var turn:=Quaternion.IDENTITY
   if index==0:
    turn=Quaternion(from.normalized(),to.normalized())
    if turn.get_angle()>float(_data.pas_racine_rad):turn=Quaternion.IDENTITY.slerp(turn,float(_data.pas_racine_rad)/turn.get_angle())
   else:
    var axis:=frame.basis.x.normalized()
    var a:=from-axis*axis.dot(from)
    var b:=to-axis*axis.dot(to)
    var angle:=atan2(axis.dot(a.cross(b)),a.dot(b))
    angle=clampf(angle,maxf(-float(_data.pas_charniere_rad),-amplitude-total[index]),minf(float(_data.pas_charniere_rad),amplitude-total[index]))
    total[index]+=angle
    turn=Quaternion(axis,angle)
   var pose:=skel.get_bone_global_pose(bone)
   pose.basis=skel.global_basis.inverse()*Basis(turn)*skel.global_basis*pose.basis
   skel.set_bone_global_pose(bone,pose)
 for index in 3:
  var solved:=skel.get_bone_pose_rotation(chain[index])
  skel.set_bone_pose_rotation(chain[index],before[index].slerp(solved,clampf(weight,0.,1.)))

static func _point(skel: Skeleton3D, pad: Dictionary) -> Vector3:
 var result:=Vector3.ZERO
 for part: Dictionary in pad.liaisons:
  var bone:=skel.find_bone(str(part.os))
  if bone<0:continue
  var p: Array=part.point
  result+=(skel.global_transform*skel.get_bone_global_pose(bone)*Vector3(p[0],p[1],p[2]))*float(part.poids)
 return result
