extends SceneTree
## Petit appui-tête original : deux nappes bombées et une couture, sans la natte d’un siège de sol.
var surface:=SurfaceTool.new()
func _init():_build.call_deferred()
func _point(u:float,v:float,side:float) -> Vector3:
 var puff:=maxf((1.-pow(u,4))*(1.-pow(v,4)),0.)
 var x:=u*.135*(1.-.07*(1.-absf(u))*pow(absf(v),6))
 var z:=v*.16*(1.-.07*(1.-absf(v))*pow(absf(u),6))
 return Vector3(x,.0334+side*(.0045+.0289*pow(puff,.6)),z)
func _triangle(a:Vector3,b:Vector3,c:Vector3):
 for point:Vector3 in [a,b,c]:
  var shade:=.88+.12*clampf(point.y/.0668,0.,1.)
  surface.set_color(Color(shade,shade,shade,1));surface.add_vertex(point)
func _build():
 surface.begin(Mesh.PRIMITIVE_TRIANGLES);surface.set_smooth_group(0)
 for side:float in [1.,-1.]:
  for j in 8:
   for i in 8:
    var u:float=i/4.-1.;var v:float=j/4.-1.
    var a:=_point(u,v,side);var b:=_point(u+.25,v,side);var c:=_point(u+.25,v+.25,side);var d:=_point(u,v+.25,side)
    if side>0.:_triangle(a,c,b);_triangle(a,d,c)
    else:_triangle(a,b,c);_triangle(a,c,d)
 var corners:Array[Vector2]=[Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1),Vector2(-1,-1)]
 for edge in 4:
  for step in 8:
   var a:=corners[edge].lerp(corners[edge+1],step/8.);var b:=corners[edge].lerp(corners[edge+1],(step+1)/8.)
   _triangle(_point(a.x,a.y,1),_point(b.x,b.y,1),_point(b.x,b.y,-1))
   _triangle(_point(a.x,a.y,1),_point(b.x,b.y,-1),_point(a.x,a.y,-1))
 surface.generate_normals();surface.index()
 var material:=StandardMaterial3D.new();material.albedo_color=Color("745236");material.vertex_color_use_as_albedo=true;material.roughness=.88;material.metallic_specular=.2
 var mesh:=surface.commit();mesh.surface_set_material(0,material)
 var root:=Node3D.new();root.name="CoussinChevet"
 var model:=MeshInstance3D.new();model.name="Coussin";model.mesh=mesh;root.add_child(model);model.owner=root
 var packed:=PackedScene.new();var error:=packed.pack(root)
 if error==OK:error=ResourceSaver.save(packed,"res://assets/decor/recit/coussin_chevet.tscn")
 print("COUSSIN_CHEVET ",error," ",mesh.get_aabb());root.free();quit(0 if error==OK else 1)
