extends RefCounted
## Canalisation optionnelle : de vraies paumes vers le malade, sans simuler un toucher.
## Aucun rayon ne subsiste au passage rapide, avant le déblocage ou après le soin.
static func update(take:ScenePerformance,entry:Dictionary,spec:Dictionary,weight:float,at:float) -> void:
 if not spec.has("depuis"):return
 var root:Node3D=entry.node
 var thread:=root.get_node_or_null("Canal") as MeshInstance3D
 if thread==null:
  thread=MeshInstance3D.new();thread.name="Canal"
  thread.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var material:=StandardMaterial3D.new()
  material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  material.cull_mode=BaseMaterial3D.CULL_DISABLED
  material.vertex_color_use_as_albedo=true
  material.albedo_color=Color(str(spec.get("couleur_canal","70d5c8")))
  thread.material_override=material;root.add_child(thread)
 thread.visible=weight>.001
 if not thread.visible:return
 var source:Dictionary=spec.depuis
 var body:=StagingCast.find(take.place,take.place.story.cast,str(source.get("acteur","")))
 var skeleton:=body.get("skeleton") as Skeleton3D
 if skeleton==null:thread.visible=false;return
 var palm:=PerformanceReach.palm(skeleton,str(source.get("os","RightHand")),true)
 if palm.is_empty():thread.visible=false;return
 var origin:Vector3=palm.center
 var end:=root.global_position
 if origin.distance_to(end)>.9 or origin.distance_to(end)<.04:thread.visible=false;return
 var points:=PackedVector3Array()
 var along:Vector3=(end-origin).normalized()
 var side:=along.cross(Vector3.RIGHT).normalized()
 if side.length()<.1:side=along.cross(Vector3.UP).normalized()
 var other:=along.cross(side).normalized()
 for i in 25:
  var t:=i/24.
  var phase:=t*TAU*1.5-at*2.
  var curl:Vector3=(side*cos(phase)+other*sin(phase))*.018*sin(PI*t)
  points.append(root.to_local(origin.lerp(end,t)+curl))
 var eye:=take.get_viewport().get_camera_3d()
 var camera:=root.to_local(eye.global_position) if eye!=null else Vector3(0,0,4)
 thread.mesh=FxMeshes.ribbon(points,clampf(float(spec.get("epaisseur_canal",.006)),.001,.015), camera,true)
 var color:Color=(thread.material_override as StandardMaterial3D).albedo_color
 color.a=clampf(weight*.8,0.,.8)
 (thread.material_override as StandardMaterial3D).albedo_color=color
 thread.set_meta("debut_monde",origin);thread.set_meta("fin_monde",end)
