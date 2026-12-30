extends RefCounted
## Prototype de correctifs de robe : deux formes actives au plus, géométrie au repos intacte.
var meshes: Array[MeshInstance3D]=[]
var owner_id: int
var curves: Dictionary
var names: Array[String]=[]

func _init(frame: Node3D,owner: Node,curve_path: String="res://data/personnages/tissu_soin_sika.json") -> void:
 owner_id=owner.get_instance_id()
 curves=DataFile.load_dict(curve_path,false)
 for mesh: MeshInstance3D in frame.find_children("*","MeshInstance3D",true,false):
  if mesh.mesh==null:continue
  var found:=false
  for index in mesh.mesh.get_blend_shape_count():
   var key:=str(mesh.mesh.get_blend_shape_name(index))
   if key.begins_with(str(curves.get("prefixe","RobeTamo_"))):
    found=true
    if not key in names:names.append(key)
  if found:meshes.append(mesh)

func apply(raw: Array) -> void:
 var a:=clampf(float(raw[0]),0.,1.)
 var b:=clampf(float(raw[1]),0.,1.)
 var knots: Array
 var at: float
 if a>0.00001 and b>0.00001:
  knots=curves.appui
  at=b/maxf(a+b,0.00001)
 elif b>0.00001:
  knots=curves.releve
  at=1.-b
 else:
  knots=curves.descente
  at=a
 var left: Dictionary=knots[0]
 var right: Dictionary=knots[-1]
 for index in range(1,knots.size()):
  if at<=float(knots[index].t):
   left=knots[index-1]
   right=knots[index]
   break
 var blend:=clampf((at-float(left.t))/maxf(float(right.t)-float(left.t),.000001),0.,1.)
 var values: Dictionary={}
 if not str(left.forme).is_empty():values[str(left.forme)]=1.-blend
 if not str(right.forme).is_empty():values[str(right.forme)]=blend
 for mesh: MeshInstance3D in meshes:
  if not is_instance_valid(mesh):continue
  mesh.set_meta("robe_pose_owner",owner_id)
  for name_: String in names:
   var index:=mesh.find_blend_shape_by_name(name_)
   if index>=0:mesh.set_blend_shape_value(index,float(values.get(name_,0.)))

func release() -> void:
 for mesh: MeshInstance3D in meshes:
  if not is_instance_valid(mesh) or int(mesh.get_meta("robe_pose_owner",-1))!=owner_id:continue
  for name_: String in names:
   var index:=mesh.find_blend_shape_by_name(name_)
   if index>=0:mesh.set_blend_shape_value(index,0.)
  mesh.remove_meta("robe_pose_owner")
 meshes.clear()
