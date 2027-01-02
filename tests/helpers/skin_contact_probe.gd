extends SkeletonModifier3D
var model: Node3D
var visible_only:=false
var side := ""
## Région osseuse optionnelle pour mesurer aussi les visages sans changer le corps cible.
var region := ""
## Filtre optionnel des triangles ; les anciens contrôles gardent leur sélection complète.
var triangle_region := ""
var triangle_exclude: PackedStringArray=[]
var points: Array = []
var triangles: Array = []
var groups: Array[String] = []
var rest_error := 0.
var frame := -1
var requested := false
var capture_bindings := false
var bindings: Array = []
var missing_bindings := 0
func _process_modification_with_delta(_delta: float):
 if not requested:return
 requested=false
 points=[]
 triangles=[]
 groups=[]
 bindings=[]
 missing_bindings=0
 rest_error=0.
 frame=Engine.get_process_frames()
 var skeleton:=get_skeleton()
 for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
  if mesh.skin==null or mesh.mesh==null:continue
  if visible_only and not mesh.is_visible_in_tree():continue
  var skin:=mesh.skin
  var bones: Array[int]=[]
  for i in skin.get_bind_count():
   var bone:=skin.get_bind_bone(i)
   if bone<0:bone=skeleton.find_bone(str(skin.get_bind_name(i)))
   bones.append(bone)
  for surface in mesh.mesh.get_surface_count():
   var arrays:=mesh.mesh.surface_get_arrays(surface)
   var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
   var joints: PackedInt32Array=arrays[Mesh.ARRAY_BONES]
   var weights: PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
   var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
   if vertices.is_empty() or joints.is_empty():continue
   var morphs:Array=[];var total:=0.;var normalized:=false
   if mesh.mesh is ArrayMesh and mesh.mesh.get_blend_shape_count()>0:
    normalized=(mesh.mesh as ArrayMesh).blend_shape_mode==Mesh.BLEND_SHAPE_MODE_NORMALIZED
    var shapes:Array=(mesh.mesh as ArrayMesh).surface_get_blend_shape_arrays(surface)
    for index in mesh.mesh.get_blend_shape_count():
     var value:=mesh.get_blend_shape_value(index)
     if absf(value)<.000001:continue
     morphs.append({"weight":value,"vertices":shapes[index][Mesh.ARRAY_VERTEX]});total+=value
   var influences:=int(joints.size()/vertices.size())
   var world: Array[Vector3]=[]
   var labels: Array[String]=[]
   for v in vertices.size():
    var source:=vertices[v]*(1.-total) if normalized else vertices[v]
    for morph:Dictionary in morphs:source+=(morph.vertices as PackedVector3Array)[v]*float(morph.weight)
    var current:=Vector3.ZERO
    var original:=Vector3.ZERO
    var largest:=-1.
    var name_:=""
    for i in influences:
     var slot:=v*influences+i
     if weights[slot]<=0.:continue
     var bind:=joints[slot]
     var bone:=bones[bind]
     if bone<0:
      missing_bindings+=1
      continue
     var part:=skeleton.get_bone_global_pose(bone)*skin.get_bind_pose(bind)
     current+=(part*source)*weights[slot]
     original+=(skeleton.get_bone_global_rest(bone)*skin.get_bind_pose(bind)*vertices[v])*weights[slot]
     if weights[slot]>largest:
      largest=weights[slot]
      name_=skeleton.get_bone_name(bone)
    rest_error=maxf(rest_error,(skeleton.global_transform*original).distance_to(mesh.global_transform*vertices[v]))
    var rendered:=skeleton.global_transform*current
    world.append(rendered)
    labels.append(name_)
    if (side!="" and name_.contains(side+"Hand")) or (region!="" and name_.contains(region)):
     points.append(rendered)
     groups.append(name_)
     if capture_bindings:
      var links:Array=[]
      for influence in influences:
       var slot:=v*influences+influence
       if weights[slot]<=0.:continue
       var bind:=joints[slot];var bone:=bones[bind]
       if bone<0:continue
       var local:Vector3=skin.get_bind_pose(bind)*source
       links.append({"os":skeleton.get_bone_name(bone),"poids":weights[slot],"point":[local.x,local.y,local.z]})
      bindings.append({"liaisons":links})
   if indices.is_empty():
    for i in world.size():indices.append(i)
   for i in range(0,indices.size()-2,3):
    var a:=indices[i]
    var b:=indices[i+1]
    var c:=indices[i+2]
    if side!="" and not (labels[a].contains(side+"Hand") or labels[b].contains(side+"Hand") or labels[c].contains(side+"Hand")):continue
    if triangle_region!="" and not (labels[a].contains(triangle_region) or labels[b].contains(triangle_region) or labels[c].contains(triangle_region)):continue
    var excluded:=false
    for key: String in triangle_exclude:
     if labels[a].contains(key) or labels[b].contains(key) or labels[c].contains(key):excluded=true;break
    if excluded:continue
    triangles.append([world[a],world[b],world[c]])
