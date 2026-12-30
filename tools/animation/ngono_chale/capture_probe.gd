extends SkeletonModifier3D
var model: Node3D
var place: Place
var performance: PerformancePose
var destination: String
var floor_y: float
var requested:=true
var done:=false
func _v(p: Vector3) -> Array:return [p.x,p.y,p.z]
func _t(t: Transform3D) -> Array:return [_v(t.basis.x),_v(t.basis.y),_v(t.basis.z),_v(t.origin)]
func _process_modification_with_delta(_delta: float) -> void:
 if not requested:return
 requested=false
 var skel:=get_skeleton()
 var output:={"meshes":[],"floor_y":floor_y,"source_interpretation_sha256":FileAccess.get_sha256("res://data/recit/interpretation_3d.json"),"bones":{},"angles":performance.angles.duplicate(true)}
 for b in skel.get_bone_count():output.bones[skel.get_bone_name(b)]=_t(skel.global_transform*skel.get_bone_global_pose(b))
 for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
  if mesh.skin==null or mesh.mesh==null or not String(mesh.name).to_lower().contains("unamed"):continue
  var skin:=mesh.skin
  var bone_ids: Array[int]=[]
  var bone_names: Array[String]=[]
  for b in skin.get_bind_count():
   var bone:=skin.get_bind_bone(b)
   if bone<0:bone=skel.find_bone(str(skin.get_bind_name(b)))
   bone_ids.append(bone)
   bone_names.append(skel.get_bone_name(bone))
  for surface in mesh.mesh.get_surface_count():
   var a:=mesh.mesh.surface_get_arrays(surface)
   var vertices: PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   var joints: PackedInt32Array=a[Mesh.ARRAY_BONES]
   var weights: PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
   var uv: PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
   var normals: PackedVector3Array=a[Mesh.ARRAY_NORMAL]
   var count:=int(joints.size()/vertices.size())
   var row:={"name":String(mesh.name),"surface":surface,"vertices":[],"uv":[],"normals":[],"posed":[],"skinning":[],"ground":[],"joints":[],"weights":[],"bone_names":bone_names,"indices":Array(a[Mesh.ARRAY_INDEX]),"transform":_t(mesh.global_transform)}
   for v in vertices.size():
    var matrix:=Transform3D(Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO),Vector3.ZERO)
    var j: Array=[]
    var w: Array=[]
    for i in count:
     var slot:=v*count+i
     j.append(joints[slot]);w.append(weights[slot])
     if weights[slot]<=0.:continue
     var part:=skel.global_transform*skel.get_bone_global_pose(bone_ids[joints[slot]])*skin.get_bind_pose(joints[slot])
     matrix.basis.x+=part.basis.x*weights[slot];matrix.basis.y+=part.basis.y*weights[slot];matrix.basis.z+=part.basis.z*weights[slot];matrix.origin+=part.origin*weights[slot]
    var local:=place.to_local(matrix*vertices[v])
    row.ground.append(place.to_global(Vector3(local.x,place.layout.ground_y(local.x,local.z),local.z)).y)
    row.vertices.append(_v(vertices[v]));row.normals.append(_v(normals[v]));row.uv.append([uv[v].x,uv[v].y]);row.posed.append(_v(matrix*vertices[v]));row.skinning.append(_t(matrix));row.joints.append(j);row.weights.append(w)
   output.meshes.append(row)
 output.accessories=[]
 for holder: Node in skel.get_children():
  if not str(holder.name).begins_with("Accessoire_chale"):continue
  var bone:=DialoguePose.bone_of(skel,"Spine2")
  for mesh: MeshInstance3D in holder.find_children("*","MeshInstance3D",true,false):
   if mesh.mesh==null:continue
   var world:=skel.global_transform*skel.get_bone_global_pose(bone)*CharacterOutfit._relative(mesh,holder as Node3D)
   for surface in mesh.mesh.get_surface_count():
    var a:=mesh.mesh.surface_get_arrays(surface)
    var row:={"name":str(mesh.name),"world":_t(world),"vertices":[],"colors":[],"indices":Array(a[Mesh.ARRAY_INDEX])}
    for point: Vector3 in a[Mesh.ARRAY_VERTEX]:row.vertices.append(_v(point))
    for color: Color in a[Mesh.ARRAY_COLOR]:row.colors.append([color.r,color.g,color.b,color.a])
    output.accessories.append(row)
 FileAccess.open(destination,FileAccess.WRITE).store_string(JSON.stringify(output))
 print("NGONO_CLOTH_DUMP_COMPLETE ",destination," ",output.meshes.size())
 done=true
