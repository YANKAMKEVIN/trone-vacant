extends SkeletonModifier3D
## Atelier : points d’appui de tête, talons et tissu, avec leurs vrais poids de skinning.
var model: Node3D
var place: Place
var requested:=false
var result: Dictionary={}
func _process_modification_with_delta(_delta: float) -> void:
 if not requested:return
 requested=false;result={"groups":{},"missing":0}
 var skel:=get_skeleton()
 for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
  if mesh.skin==null or mesh.mesh==null:continue
  var bones: Array[int]=[]
  for bind in mesh.skin.get_bind_count():
   var bone:=mesh.skin.get_bind_bone(bind)
   if bone<0:bone=skel.find_bone(str(mesh.skin.get_bind_name(bind)))
   bones.append(bone)
  for surface in mesh.mesh.get_surface_count():
   var arrays:=mesh.mesh.surface_get_arrays(surface)
   var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
   var joints: PackedInt32Array=arrays[Mesh.ARRAY_BONES]
   var weights: PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
   if vertices.is_empty() or joints.is_empty():continue
   var count:=int(joints.size()/vertices.size())
   for vertex in vertices.size():
    var strongest:=-1.;var dominant:=-1
    for part in count:
     var slot:=vertex*count+part
     if weights[slot]>strongest:strongest=weights[slot];dominant=bones[joints[slot]]
    if dominant<0:continue
    var label:=skel.get_bone_name(dominant);var group:=""
    if label.contains("Head"):group="tete"
    elif label.contains("LeftFoot") or label.contains("LeftToe"):group="Left"
    elif label.contains("RightFoot") or label.contains("RightToe"):group="Right"
    elif label.contains("Leg"):group="jambes"
    if group.is_empty():continue
    var current:=Vector3.ZERO;var bindings: Array=[]
    for part in count:
     var slot:=vertex*count+part;var weight:=weights[slot]
     if weight<=0.:continue
     var bind:=joints[slot];var bone:=bones[bind]
     if bone<0:result.missing+=1;continue
     var local:=mesh.skin.get_bind_pose(bind)*vertices[vertex]
     current+=(skel.get_bone_global_pose(bone)*local)*weight
     bindings.append({"os":skel.get_bone_name(bone),"point":[local.x,local.y,local.z],"poids":weight})
    var world:=place.to_local(skel.global_transform*current)
    var height:=world.y-place.layout.ground_y(world.x,world.z)
    if not result.groups.has(group):result.groups[group]={"minimum":INF,"points":[]}
    var patch: Dictionary=result.groups[group];patch.minimum=minf(float(patch.minimum),height)
    if patch.points.size()<4 or height<float(patch.points[-1].hauteur):
     patch.points.append({"hauteur":height,"liaisons":bindings});patch.points.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return float(a.hauteur)<float(b.hauteur));patch.points.resize(mini(4,patch.points.size()))
