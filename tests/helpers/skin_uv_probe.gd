extends SkeletonModifier3D
## Repères UV de la vraie peinture, interpolés sur la géométrie réellement déformée.
var mesh: MeshInstance3D
var uvs: Array[Vector2]=[]
var points: Array[Vector3]=[]
var normals: Array[Vector3]=[]
var triangles: Array=[]
var triangle_normals: Array[Vector3]=[]
var requested:=false
var rest_error:=0.
var missing_bindings:=0
var frame:=-1

func _process_modification_with_delta(_delta: float) -> void:
 if not requested:return
 requested=false
 frame=Engine.get_process_frames()
 points.clear()
 normals.clear()
 triangles.clear()
 triangle_normals.clear()
 for uv in uvs:
  points.append(Vector3.INF)
  normals.append(Vector3.INF)
 if mesh==null or mesh.mesh==null or mesh.skin==null:return
 var skel:=get_skeleton()
 var skin:=mesh.skin
 var bones: Array[int]=[]
 for i in skin.get_bind_count():
  var bone:=skin.get_bind_bone(i)
  if bone<0:bone=skel.find_bone(str(skin.get_bind_name(i)))
  bones.append(bone)
 for surface in mesh.mesh.get_surface_count():
  var a:=mesh.mesh.surface_get_arrays(surface)
  var vertices: PackedVector3Array=a[Mesh.ARRAY_VERTEX]
  var tex: PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
  var source_normals: PackedVector3Array=a[Mesh.ARRAY_NORMAL]
  var joints: PackedInt32Array=a[Mesh.ARRAY_BONES]
  var weights: PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
  var indices: PackedInt32Array=a[Mesh.ARRAY_INDEX]
  if vertices.is_empty() or joints.is_empty() or tex.size()!=vertices.size():continue
  var influences:=int(joints.size()/vertices.size())
  var world: Array[Vector3]=[]
  var outward: Array[Vector3]=[]
  for v in vertices.size():
   var current:=Vector3.ZERO
   var original:=Vector3.ZERO
   var n:=Vector3.ZERO
   for j in influences:
    var slot:=v*influences+j
    if weights[slot]<=0.:continue
    var bone:=bones[joints[slot]]
    if bone<0:missing_bindings+=1;continue
    current+=(skel.get_bone_global_pose(bone)*skin.get_bind_pose(joints[slot])*vertices[v])*weights[slot]
    if source_normals.size()==vertices.size():n+=(skel.get_bone_global_pose(bone).basis*skin.get_bind_pose(joints[slot]).basis*source_normals[v])*weights[slot]
    original+=(skel.get_bone_global_rest(bone)*skin.get_bind_pose(joints[slot])*vertices[v])*weights[slot]
   world.append(skel.global_transform*current)
   outward.append((skel.global_basis*n).normalized())
   rest_error=maxf(rest_error,(skel.global_transform*original).distance_to(mesh.global_transform*vertices[v]))
  if indices.is_empty():
   for i in vertices.size():indices.append(i)
  for i in range(0,indices.size()-2,3):
   var ia:=indices[i]
   var ib:=indices[i+1]
   var ic:=indices[i+2]
   triangles.append([world[ia],world[ib],world[ic]])
   var normal: Vector3=(world[ib]-world[ia]).cross(world[ic]-world[ia]).normalized()
   if normal.dot(outward[ia])<0.:normal=-normal
   triangle_normals.append(normal)
   for goal in uvs.size():
    if points[goal].is_finite():continue
    var w:=barycentric(uvs[goal],tex[ia],tex[ib],tex[ic])
    if w.is_finite():
     points[goal]=world[ia]*w.x+world[ib]*w.y+world[ic]*w.z
     normals[goal]=normal

static func barycentric(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> Vector3:
 var ab:=b-a
 var ac:=c-a
 var q:=p-a
 var det:=ab.cross(ac)
 if absf(det)<1e-12:return Vector3.INF
 var y:=q.cross(ac)/det
 var z:=ab.cross(q)/det
 var x:=1.-y-z
 return Vector3(x,y,z) if minf(x,minf(y,z))>=-.00001 else Vector3.INF
