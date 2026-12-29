extends SkeletonModifier3D
## Vraies surfaces des pieds : les couleurs brunes distinguent peau / chaussures du tissu blanc et bleu.
var model: Node3D
var place: Place
var texture_path: String
var requested:=false
var done:=false
var result: Dictionary={}
var image: Image
func _process_modification_with_delta(_delta: float) -> void:
 if not requested:return
 requested=false
 if image==null:
  image=Image.new()
  var bytes:=FileAccess.get_file_as_bytes(texture_path)
  var error:=image.load_jpg_from_buffer(bytes)
  if error!=OK:
   result={"error":"texture de contrôle illisible"};done=true;return
 result={"sides":{"Left":{"minimum":INF,"vertices":0},"Right":{"minimum":INF,"vertices":0}},"rest_error":0.,"missing_bindings":0,"frame":Engine.get_process_frames(),"error":""}
 var patches: Dictionary={"Left":{},"Right":{}}
 var lows: Dictionary={"Left":[],"Right":[]}
 var skel:=get_skeleton()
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
   var uvs: PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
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
   for v in vertices.size():
    var strongest:=-1.;var dominant:=-1
    for i in count:
     var slot:=v*count+i
     if weights[slot]>strongest:strongest=weights[slot];dominant=bone_ids[joints[slot]]
    if dominant<0:continue
    var group:=skel.get_bone_name(dominant)
    if not (group.contains("Foot") or group.contains("Toe")):continue
    var uv:=uvs[v].clamp(Vector2.ZERO,Vector2.ONE*.999999)
    var color:=image.get_pixel(int(uv.x*image.get_width()),int(uv.y*image.get_height()))
    if color.r<=color.b*1.35 or color.g<=color.b*.9:continue
    var side: String="Left" if group.contains("Left") else "Right"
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
    var height:=local.y-place.layout.ground_y(local.x,local.z)
    result.sides[side].minimum=minf(float(result.sides[side].minimum),height)
    result.sides[side].vertices+=1
    if height>=-.003 and height<=.012:patches[side][local.snapped(Vector3.ONE*.001)]=true
    if (lows[side] as Array).size()<4 or height<float(lows[side][-1].height):
     var parts: Array=[]
     for i in count:
      var slot:=v*count+i
      if weights[slot]<=0.:continue
      var bind:=joints[slot];var bone:=bone_ids[bind]
      var point: Vector3=skin.get_bind_pose(bind)*vertices[v]
      parts.append({"os":skel.get_bone_name(bone),"poids":weights[slot],"point":[point.x,point.y,point.z]})
     var key:=JSON.stringify(parts)
     var duplicate:=false
     for row: Dictionary in lows[side]:
      if str(row.key)==key:duplicate=true
     if not duplicate:
      lows[side].append({"height":height,"key":key,"liaisons":parts})
      lows[side].sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return float(a.height)<float(b.height))
      if lows[side].size()>4:lows[side].resize(4)
 for side: String in patches:
  result.sides[side].contacts=(patches[side] as Dictionary).size()
  result.sides[side].lowest_points=lows[side]
 done=true
