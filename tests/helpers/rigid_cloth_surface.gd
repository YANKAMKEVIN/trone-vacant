extends RefCounted
## Lire les sommets vraiment affichés d’une pièce rigide avec correctif de forme.
static func read(mesh: MeshInstance3D) -> Dictionary:
 var result:={"points":[],"triangles":[],"vertices":0,"cloth_vertices":0}
 for surface in mesh.mesh.get_surface_count():
  var arrays:=mesh.mesh.surface_get_arrays(surface)
  var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
  var colors: PackedColorArray=arrays[Mesh.ARRAY_COLOR]
  var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
  var shapes: Array=mesh.mesh.surface_get_blend_shape_arrays(surface)
  var world: Array[Vector3]=[];var fabric: Array[bool]=[]
  var total:=0.
  for shape in mesh.mesh.get_blend_shape_count():total+=mesh.get_blend_shape_value(shape)
  var normalized: bool=mesh.mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_NORMALIZED
  for index in vertices.size():
   var point:=vertices[index]*(1.-total) if normalized else vertices[index]
   for shape in mesh.mesh.get_blend_shape_count():point+=shapes[shape][Mesh.ARRAY_VERTEX][index]*mesh.get_blend_shape_value(shape)
   world.append(mesh.to_global(point));fabric.append(colors[index].r>colors[index].g*1.3)
   result.vertices+=1
   if fabric[-1]:result.points.append(world[-1]);result.cloth_vertices+=1
  for index in range(0,indices.size(),3):
   var a:=indices[index];var b:=indices[index+1];var c:=indices[index+2]
   if fabric[a] and fabric[b] and fabric[c]:result.triangles.append([world[a],world[b],world[c]])
 return result
