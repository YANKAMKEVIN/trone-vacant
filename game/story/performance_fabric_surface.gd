extends RefCounted
## Correctif local de l'étoffe : le pli s'aplatit sous la paume, le reste garde sa chute.
## Les maillages du PackedScene restent intacts ; seule cette instance reçoit les sommets corrigés.
static func prepare(root:Node3D) -> Array:
 if root.has_meta("tissu_surfaces_base"):return root.get_meta("tissu_surfaces_base")
 var entries:Array=[]
 for node:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
  if node.mesh==null:continue
  var entry:={"node":node,"relative":root.global_transform.affine_inverse()*node.global_transform,"surfaces":[],"materials":[]}
  for index in node.mesh.get_surface_count():
   entry.surfaces.append(node.mesh.surface_get_arrays(index).duplicate(true))
   entry.materials.append(node.mesh.surface_get_material(index))
  entries.append(entry)
 root.set_meta("tissu_surfaces_base",entries)
 return entries

static func reset(root:Node3D):
 if not root.has_meta("tissu_surfaces_base"):return
 for entry:Dictionary in root.get_meta("tissu_surfaces_base"):
  var mesh:=ArrayMesh.new()
  for index in entry.surfaces.size():
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,entry.surfaces[index])
   mesh.surface_set_material(index,entry.materials[index])
  (entry.node as MeshInstance3D).mesh=mesh

static func update(root:Node3D,desired:Transform3D,own:Dictionary,place:Place,skeleton:Skeleton3D,hand:String,previous:Dictionary={}):
 var supports:Array[Dictionary]=[]
 if not own.is_empty():supports.append(own)
 if not previous.is_empty():supports.append(previous)
 for node:Node in place.get_children():
  if not node is ScenePerformance:continue
  var bodies:Array=node.actors.values()
  if not node.hero.is_empty():bodies.append(node.hero)
  for actor:Dictionary in bodies:
   var pose:=actor.get("pose") as PerformancePose
   if not is_instance_valid(pose) or pose.contact_weight<=0.:continue
   for side:String in pose.contacts:
    if pose.get_skeleton()==skeleton and side+"Hand"==hand:continue
    var marker:=pose.contacts[side].get("node") as Node3D
    if not is_instance_valid(marker) and pose.contacts[side].get("point") is Vector3:
     var nearest:=root.find_child("Prise",true,false) as Node3D
     if nearest!=null and nearest.global_position.distance_to(pose.contacts[side].point)<.04:marker=nearest
    if not is_instance_valid(marker) or not root.is_ancestor_of(marker):continue
    var normal:Vector3=pose.contacts[side].get("normale",Vector3.UP)
    var point:Vector3=desired*root.to_local(marker.global_position)
    var palm:=PerformanceReach.palm(pose.get_skeleton(),side+"Hand",true)
    var near:=1.-smoothstep(.02,.05,(palm.center as Vector3).distance_to(point)) if not palm.is_empty() else 0.
    supports.append({"point":point,"normal":normal.normalized(),"weight":pose.contact_weight*near})
 for entry:Dictionary in prepare(root):
  var mesh:=ArrayMesh.new();var transform:Transform3D=desired*entry.relative;var inverse:=transform.affine_inverse()
  for index in entry.surfaces.size():
   var arrays:Array=entry.surfaces[index].duplicate(true)
   var vertices:PackedVector3Array=(arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
   for v in vertices.size():
    var point:=transform*vertices[v]
    for support:Dictionary in supports:
     var delta:Vector3=point-support.point
     var weight:=float(support.get("weight",1.))*(1.-smoothstep(.15,.23,delta.length()))
     point-=support.normal*delta.dot(support.normal)*weight
    vertices[v]=inverse*point
   arrays[Mesh.ARRAY_VERTEX]=vertices
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
   mesh.surface_set_material(index,entry.materials[index])
  (entry.node as MeshInstance3D).mesh=mesh
