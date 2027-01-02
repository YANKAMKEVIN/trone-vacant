extends SkeletonModifier3D
## Atelier : points exacts de peau et de tissu du corps entier pour la chute de Pa Eboa.
var model: Node3D
var ground_mesh:TriangleMesh
var place: Place
var requested:=false
var done:=false
var result: Dictionary={}
func _process_modification_with_delta(_delta: float) -> void:
 if not requested:return
 requested=false
 result={"minimum":INF,"vertices":0,"rest_error":0.,"missing_bindings":0,"active_shapes":{},"group_minima":{},"support_foot":{},"bones":{},"lowest_points":[]}
 var skel:=get_skeleton()
 var patches: Dictionary={}
 for name_: String in ["Hips","LeftLeg","RightLeg","LeftFoot","RightFoot","Head"]:
  var bone:=DialoguePose.bone_of(skel,name_)
  if bone>=0:
   var p: Vector3=(skel.global_transform*skel.get_bone_global_pose(bone)).origin
   result.bones[name_]=[p.x,p.y,p.z]
 for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
  if mesh.skin==null or mesh.mesh==null:continue
  var skin:=mesh.skin
  var bone_ids: Array[int]=[]
  for b in skin.get_bind_count():
   var bone:=skin.get_bind_bone(b)
   if bone<0:bone=skel.find_bone(str(skin.get_bind_name(b)))
   bone_ids.append(bone)
  for surface in mesh.mesh.get_surface_count():
   var a:=mesh.mesh.surface_get_arrays(surface)
   var vertices: PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var joints: PackedInt32Array=a[Mesh.ARRAY_BONES]
   var weights: PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
   if vertices.is_empty() or joints.is_empty():continue
   var count:=int(joints.size()/vertices.size())
   var morphs: Array=[]
   var total:=0.
   var normalized:=false
   if mesh.mesh is ArrayMesh and mesh.mesh.get_blend_shape_count()>0:
    normalized=(mesh.mesh as ArrayMesh).blend_shape_mode==Mesh.BLEND_SHAPE_MODE_NORMALIZED
    var arrays: Array=(mesh.mesh as ArrayMesh).surface_get_blend_shape_arrays(surface)
    for index in mesh.mesh.get_blend_shape_count():
     var value:=mesh.get_blend_shape_value(index)
     if absf(value)<.000001:continue
     morphs.append({"weight":value,"vertices":arrays[index][Mesh.ARRAY_VERTEX]})
     total+=value
     result.active_shapes[str(mesh.mesh.get_blend_shape_name(index))]=value
   for v in vertices.size():
    var strongest:=-1.;var dominant:=-1
    for i in count:
     var slot:=v*count+i
     if weights[slot]>strongest:strongest=weights[slot];dominant=bone_ids[joints[slot]]
    if dominant<0:continue
    var group:=skel.get_bone_name(dominant)
    var original:=Vector3.ZERO
    var current:=Vector3.ZERO
    var source:=vertices[v]*(1.-total) if normalized else vertices[v]
    for morph: Dictionary in morphs:source+=(morph.vertices as PackedVector3Array)[v]*float(morph.weight)
    for i in count:
     var slot:=v*count+i
     if weights[slot]<=0.:continue
     var bind:=joints[slot];var bone:=bone_ids[bind]
     if bone<0:result.missing_bindings+=1;continue
     original+=(skel.get_bone_global_rest(bone)*skin.get_bind_pose(bind)*vertices[v])*weights[slot]
     current+=(skel.get_bone_global_pose(bone)*skin.get_bind_pose(bind)*source)*weights[slot]
    result.rest_error=maxf(float(result.rest_error),(skel.global_transform*original).distance_to(mesh.global_transform*vertices[v]))
    var local:=place.to_local(skel.global_transform*current)
    var floor_y:=place.layout.ground_y(local.x,local.z)
    if ground_mesh!=null:
     var world:=skel.global_transform*current
     var hit:=ground_mesh.intersect_segment(world+Vector3.UP*4.,world-Vector3.UP*4.)
     if not hit.is_empty():floor_y=place.to_local(hit.position).y
    var height:=local.y-floor_y
    result.minimum=minf(float(result.minimum),height)
    result.group_minima[group]=minf(float(result.group_minima.get(group,INF)),height)
    if (group.contains("Foot") or group.contains("Toe")) and height>=-.003 and height<=.012:
     var side: String="Left" if group.contains("Left") else "Right"
     if not patches.has(side):patches[side]={}
     patches[side][local.snapped(Vector3.ONE*.001)]=true
    if (result.lowest_points as Array).size()<4 or height<float(result.lowest_points[-1].height):
     var parts: Array=[]
     for i in count:
      var slot:=v*count+i
      if weights[slot]<=0.:continue
      var bind:=joints[slot];var bone:=bone_ids[bind]
      var point: Vector3=skin.get_bind_pose(bind)*vertices[v]
      parts.append({"os":skel.get_bone_name(bone),"poids":weights[slot],"point":[point.x,point.y,point.z]})
     var key:=JSON.stringify(parts);var duplicate:=false
     for row: Dictionary in result.lowest_points:
      if str(row.key)==key:duplicate=true
     if not duplicate:
      result.lowest_points.append({"height":height,"key":key,"liaisons":parts})
      result.lowest_points.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return float(a.height)<float(b.height))
      if result.lowest_points.size()>4:result.lowest_points.resize(4)
    result.vertices+=1
 for side: String in patches:result.support_foot[side]=(patches[side] as Dictionary).size()
 done=true
