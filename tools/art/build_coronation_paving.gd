extends SceneTree
## Dérive la mosaïque existante : seules les faces supérieures, au niveau des vrais appuis.
## Aucun matériau ou motif importé de l’extérieur ; exécution headless reproductible.
func _init() -> void: build.call_deferred()
func build() -> void:
 var source := load("res://assets/decor/monts/dallage_monts_haut.glb") as PackedScene
 var model := source.instantiate() as Node3D
 root.add_child(model)
 await process_frame
 var box := AABB()
 var first := true
 for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
  var local := model.global_transform.affine_inverse()*mesh.global_transform
  var bounds: AABB = local*mesh.get_aabb()
  box = bounds if first else box.merge(bounds)
  first = false
 var factor := 30.0/box.size.x
 var result := ArrayMesh.new()
 var triangles := 0
 for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
  var xform := model.global_transform.affine_inverse()*mesh.global_transform
  for surface in mesh.mesh.get_surface_count():
   var arrays := mesh.mesh.surface_get_arrays(surface)
   var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
   var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
   var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
   var tool := SurfaceTool.new()
   tool.begin(Mesh.PRIMITIVE_TRIANGLES)
   var count := 0
   for face in range(0,indices.size(),3):
    var ids := [indices[face],indices[face+1],indices[face+2]]
    var normal := (normals[ids[0]]+normals[ids[1]]+normals[ids[2]])/3.0
    if absf((xform.basis*normal).normalized().y) < .7:continue
    var height := ((xform*positions[ids[0]]).y+(xform*positions[ids[1]]).y+(xform*positions[ids[2]]).y)/3.0
    if height <= box.position.y+.005:continue
    for id: int in ids:
     var point := xform*positions[id]
     tool.set_normal(Vector3.UP)
     if arrays[Mesh.ARRAY_TEX_UV] != null:tool.set_uv(arrays[Mesh.ARRAY_TEX_UV][id])
     if arrays[Mesh.ARRAY_COLOR] != null:tool.set_color(arrays[Mesh.ARRAY_COLOR][id])
     tool.add_vertex(Vector3((point.x-box.get_center().x)*factor,.0805,(point.z-box.get_center().z)*factor))
    count += 1
   if count == 0:continue
   tool.index()
   var material := StandardMaterial3D.new()
   material.vertex_color_use_as_albedo = true
   material.vertex_color_is_srgb = true
   material.roughness = .88
   material.cull_mode = BaseMaterial3D.CULL_DISABLED
   tool.set_material(material)
   tool.commit(result)
   triangles += count
 var code := ResourceSaver.save(result,"res://assets/decor/recit/mosaique_couronnement.res")
 print("CORONATION_PAVING ",JSON.stringify({"triangles":triangles,"surfaces":result.get_surface_count(),"code":code}))
 model.queue_free()
 await process_frame
 quit(0 if code == OK and triangles > 0 else 1)
