extends SceneTree
## Accessoires originaux du soin : linge sans insigne et marque cutanée sans sang.
func _init():_build.call_deferred()
func _build():
 var root:=Node3D.new();root.name="LingeMbanda"
 var cloth:=SurfaceTool.new();cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 12:
  for i in 16:
   var u:=i/8.-1.;var v:=j/6.-1.
   var a:=_cloth(u,v);var b:=_cloth(u+.125,v);var c:=_cloth(u+.125,v+1./6.);var d:=_cloth(u,v+1./6.)
   for p:Vector3 in [a,c,b,a,d,c]:cloth.add_vertex(p)
 cloth.generate_normals();cloth.index()
 var material:=StandardMaterial3D.new();material.albedo_color=Color("b8c2b9");material.roughness=.68;material.metallic_specular=.18;material.cull_mode=BaseMaterial3D.CULL_DISABLED
 var mesh:=cloth.commit();mesh.surface_set_material(0,material)
 var node:=MeshInstance3D.new();node.name="LingeHumide";node.mesh=mesh;root.add_child(node);node.owner=root
 for name:String in ["Prise","PriseReception"]:
  var grip:=Marker3D.new();grip.name=name;grip.position=_cloth(-1.,-1. if name=="Prise" else 1.);root.add_child(grip);grip.owner=root
 _save(root,"res://assets/decor/recit/linge_mbanda.tscn")
 for suffix:String in ["","_haut"]:_burn(suffix)
 quit(0)
func _burn(suffix:String):
 var raw:Array=JSON.parse_string(FileAccess.get_file_as_string("res://tools/assets/fixtures/mbanda_forearm_surface%s.json"%suffix))
 var triangles:Array=[]
 for triangle:Array in raw:
  var verts:Array[Vector3]=[]
  for p:Array in triangle:verts.append(Vector3(p[0],p[1],p[2]))
  triangles.append(verts)
 var burn:=SurfaceTool.new();burn.begin(Mesh.PRIMITIVE_TRIANGLES)
 var center:=Vector2(10.965,9.69);var origin:=Vector3(11.5,RoomLayout.load_place("lacs_region").ground_y(11.5,9.3),9.3)
 for ring in 3:
  for i in 32:
   var a:=i*TAU/32.;var b:=(i+1)*TAU/32.
   var points:Array[Vector2]=[]
   for spec:Vector2 in [Vector2(a,ring/3.),Vector2(b,(ring+1)/3.),Vector2(a,(ring+1)/3.),Vector2(a,ring/3.),Vector2(b,ring/3.),Vector2(b,(ring+1)/3.)]:
    var radius:=spec.y*(1.+.08*sin(spec.x*5.))
    points.append(center+Vector2(cos(spec.x)*.065,sin(spec.x)*.028)*radius)
   var vertices:Array[Vector3]=[]
   for p:Vector2 in points:vertices.append(_surface(p,triangles))
   for v:Vector3 in vertices:assert(v.is_finite(),"Surface du bras absente : regénérer l’échantillon")
   for n in vertices.size():
    var edge:float=(points[n]-center).length()/.065
    var color:=Color("291510");color.a=clampf((1.-edge)*.95,.04,.85)
    burn.set_color(color);burn.add_vertex(vertices[n]+Vector3.UP*.0045-origin)
 burn.generate_normals();burn.index()
 var skin:=StandardMaterial3D.new();skin.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;skin.vertex_color_use_as_albedo=true;skin.vertex_color_is_srgb=true;skin.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;skin.roughness=.94;skin.metallic_specular=.08;skin.cull_mode=BaseMaterial3D.CULL_DISABLED
 var mark:=burn.commit();mark.surface_set_material(0,skin)
 var wound:=Node3D.new();wound.name="MarqueBrulureMbanda"
 var patch:=MeshInstance3D.new();patch.name="PeauMarquee";patch.mesh=mark;patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;wound.add_child(patch);patch.owner=wound
 _save(wound,"res://assets/decor/recit/brulure_mbanda%s.tscn"%suffix)
func _cloth(u:float,v:float)->Vector3:return Vector3(u*.14,.018+.009*sin(u*6.+v*2.)+.004*cos(v*7.),v*.105)
func _surface(p:Vector2,triangles:Array)->Vector3:
 var top:=Vector3.INF
 for triangle:Array in triangles:
  var hit:Variant=Geometry3D.segment_intersects_triangle(Vector3(p.x,2.1,p.y),Vector3(p.x,1.6,p.y),triangle[0],triangle[1],triangle[2])
  if hit!=null and (top==Vector3.INF or (hit as Vector3).y>top.y):top=hit
 return top
func _save(root:Node3D,path:String):
 var previous:=FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
 var packed:=PackedScene.new();assert(packed.pack(root)==OK);assert(ResourceSaver.save(packed,path)==OK);root.free()
 var text:=FileAccess.get_file_as_string(path);var ids:=RegEx.new();assert(ids.compile(" unique_id=[0-9]+") == OK)
 var stable:=ids.sub(text,"",true)
 # Les repères se retrouvent par nom : conserver le fichier existant si seuls ses identifiants générés diffèrent.
 if not previous.is_empty() and ids.sub(previous,"",true)==stable:stable=previous
 FileAccess.open(path,FileAccess.WRITE).store_string(stable)
 print("MBANDA_ASSET ",path)
