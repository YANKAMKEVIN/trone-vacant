extends RefCounted
## Enveloppe de vrais sommets skinnés : semelles par défaut, corps couché sur demande.
const PATH := "res://data/personnages/appuis_surface.json"
static var _data: Dictionary={}
var _skel: Skeleton3D
var _frame: Node3D
var _place: Node3D
var _points: Array=[]
var _bones: Array[int]=[]
var _surface:Node3D
var _mesh:TriangleMesh
var _margin:=0.
var _missing:=0

func _init(skel: Skeleton3D,frame: Node3D, group: String="pieds",surface:Node3D=null) -> void:
 _skel=skel;_frame=frame;_surface=surface
 if is_instance_valid(_surface):
  var faces:=PackedVector3Array()
  for mesh:MeshInstance3D in _surface.find_children("*","MeshInstance3D",true,false):
   if mesh.mesh==null:continue
   var transform:=_surface.global_transform.affine_inverse()*mesh.global_transform
   for point:Vector3 in mesh.mesh.get_faces():faces.append(transform*point)
  if not faces.is_empty():
   _mesh=TriangleMesh.new();_mesh.create_from_faces(faces)
 if _data.is_empty():_data=DataFile.load_dict(PATH,false)
 _margin=float(_data.get("marge_m",0.))
 var key: String=""
 if frame is KameModel:key=str(frame.player.get_meta("figure_originale",""))
 elif frame is CharacterModel:key=str(frame.entry.get("corps",frame.id))
 var entry: Dictionary=_data.get("modeles",{}).get(key,{})
 for side: String in entry.get(group,{}):
  for point: Dictionary in entry[group][side]:
   var parts: Array=[]
   for part: Dictionary in point.liaisons:
    var bone:=skel.find_bone(str(part.os))
    if bone<0:_missing+=1;continue
    var p: Array=part.point
    parts.append({"bone":bone,"point":Vector3(p[0],p[1],p[2]),"weight":float(part.poids)})
    if not bone in _bones:_bones.append(bone)
   if parts.size()==point.liaisons.size():_points.append(parts)
 var node: Node=frame
 while node!=null:
  if node is Place:_place=node;break
  node=node.get_parent()

func measure() -> Dictionary:
 var result:={"minimum":INF,"lift":0.,"points":_points.size(),"missing":_missing}
 if _points.is_empty() or _missing>0:return result
 var transforms: Dictionary={}
 for bone: int in _bones:transforms[bone]=_skel.get_bone_global_pose(bone)
 for parts: Array in _points:
  var local:=Vector3.ZERO
  for part: Dictionary in parts:local+=(transforms[int(part.bone)] as Transform3D)*(part.point as Vector3)*float(part.weight)
  var world:=_skel.global_transform*local
  var floor_y: float=_frame.global_position.y
  if is_instance_valid(_place):
   var at:=_place.to_local(world)
   floor_y=_place.to_global(Vector3(at.x,float(_place.layout.ground_y(at.x,at.z)),at.z)).y
  if _mesh!=null:
   var point:=_surface.to_local(world)
   var hit:=_mesh.intersect_segment(point+Vector3.UP*4.,point-Vector3.UP*4.)
   if not hit.is_empty():floor_y=_surface.to_global(hit.position).y
  result.minimum=minf(float(result.minimum),world.y-floor_y)
 if float(result.minimum)<0.:result.lift=-float(result.minimum)+_margin
 return result
