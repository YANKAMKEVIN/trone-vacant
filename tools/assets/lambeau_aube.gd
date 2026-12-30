extends SceneTree
## Étoffe originale : plis irréguliers, lisière effilochée, broderie d'or pâle non émissive.
var cloth:=SurfaceTool.new()
var stitch:=SurfaceTool.new()
func _init():_build.call_deferred()
func _point(u:float,v:float) -> Vector3:
 var edge:=1.+.035*sin(v*21.)+.018*cos(v*37.)
 return Vector3(u*.19*edge,.028+.017*sin(u*7.+v*2.)+.012*cos(v*8.)+.009*sin(u*14.-v*5.),v*.145)
func _triangle(tool:SurfaceTool,a:Vector3,b:Vector3,c:Vector3):
 for p:Vector3 in [a,b,c]:tool.add_vertex(p)
func _thread(a:Vector2,b:Vector2,width:float=.009):
 var perpendicular:=(b-a).orthogonal().normalized()*width
 var points:Array[Vector3]=[]
 for p:Vector2 in [a-perpendicular,a+perpendicular,b+perpendicular,b-perpendicular]:points.append(_point(p.x,p.y)+Vector3.UP*.0035)
 _triangle(stitch,points[0],points[2],points[1]);_triangle(stitch,points[0],points[3],points[2])
func _mesh(root:Node3D,tool:SurfaceTool,name:String,color:String):
 tool.generate_normals();tool.index()
 var material:=StandardMaterial3D.new();material.albedo_color=Color(color);material.roughness=.91;material.metallic_specular=.18;material.cull_mode=BaseMaterial3D.CULL_DISABLED
 var mesh:=tool.commit();mesh.surface_set_material(0,material)
 var node:=MeshInstance3D.new();node.name=name;node.mesh=mesh;root.add_child(node);node.owner=root
func _build():
 cloth.begin(Mesh.PRIMITIVE_TRIANGLES);cloth.set_smooth_group(0);stitch.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 20:
  for i in 26:
   var u:=i/13.-1.;var v:=j/10.-1.
   var a:=_point(u,v);var b:=_point(u+1./13.,v);var c:=_point(u+1./13.,v+.1);var d:=_point(u,v+.1)
   _triangle(cloth,a,c,b);_triangle(cloth,a,d,c)
 # Deux coutures discontinues et une petite rosace géométrique originale.
 for side:float in [-1.,1.]:
  for i in 22:
   var u:float=-.9+i*.08
   _thread(Vector2(u,side*.8),Vector2(u+.045,side*.8))
 for i in 16:
  var a:=Vector2(cos(i*TAU/16.)*.3,sin(i*TAU/16.)*.3)
  var b:=Vector2(cos((i+1)*TAU/16.)*.3,sin((i+1)*TAU/16.)*.3)
  _thread(a,b,.012)
 for i in 8:
  var axis:=Vector2(cos(i*TAU/8.),sin(i*TAU/8.))
  _thread(axis*.08,axis*.24,.012)
 var root:=Node3D.new();root.name="LambeauAube"
 _mesh(root,cloth,"Indigo","4b5994");_mesh(root,stitch,"Broderie","c9b88e")
 var grip:=Marker3D.new();grip.name="Prise";grip.position=_point(-1.,-1.);root.add_child(grip);grip.owner=root
 var receiver:=Marker3D.new();receiver.name="PriseReception";receiver.position=_point(-1.,1.);root.add_child(receiver);receiver.owner=root
 var bounds:=AABB();var first:=true
 for node:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
  bounds=node.mesh.get_aabb() if first else bounds.merge(node.mesh.get_aabb());first=false
 var factor:=.075/bounds.size.y;var origin:=Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
 var point:Vector3=(grip.position-origin)*factor
 FileAccess.open("res://build/lambeau-reperes.json",FileAccess.WRITE).store_string(JSON.stringify({"prise_normalisee":[point.x,point.y,point.z],"facteur":factor},"  "))
 var packed:=PackedScene.new();var error:=packed.pack(root)
 if error==OK:error=ResourceSaver.save(packed,"res://assets/decor/recit/lambeau_aube.tscn")
 print("LAMBEAU_AUBE ",error);root.free();quit(0 if error==OK else 1)
