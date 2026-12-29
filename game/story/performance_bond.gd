extends RefCounted
## Deux filaments autour des mains ; le contact reste visible, la lumière ne le remplace pas.
static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
 var spec: Dictionary = phases[0]
 var a := _palm(take,str(spec.premier),str(spec.main_premier))
 var b := _palm(take,str(spec.second),str(spec.main_second))
 var root := take.objects.get(key,{}).get("node") as Node3D
 if not is_instance_valid(root):
  root = _build(spec)
  take.add_child(root)
  take.objects[key] = {"node":root,"phase":0}
 root.visible = not a.is_empty() and not b.is_empty() and (a.center as Vector3).distance_to(b.center) <= float(spec.get("distance_contact",.02))
 var light := root.get_node("Lueur") as OmniLight3D
 if not root.visible:
  light.light_energy = 0.
  return
 root.global_transform = Transform3D(a.basis,(a.center as Vector3).lerp(b.center,.5))
 var weight := smoothstep(float(spec.get("debut",.15)),float(spec.get("debut",.15))+float(spec.get("montee",1.2)),at)
 if take.instant: weight *= .35
 root.scale = Vector3.ONE * weight
 light.light_energy = float(spec.get("lumiere",.09))*weight

static func _palm(take: ScenePerformance, who: String, hand: String) -> Dictionary:
 var body := StagingCast.find(take.place,take.place.story.cast,who)
 var skeleton := body.get("skeleton") as Skeleton3D
 return PerformanceReach.palm(skeleton,hand) if skeleton != null else {}

static func _build(spec: Dictionary) -> Node3D:
 var root := Node3D.new()
 root.name = "LienDesJumeaux"
 var colors: Array = spec.get("couleurs",["e7b65f","63c8cf"])
 for i in 2:
  var fil := MeshInstance3D.new()
  fil.name = "Fil"+str(i)
  fil.mesh = _strand(spec,PI*i)
  var material := StandardMaterial3D.new()
  material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  material.albedo_color = Color(str(colors[i]))
  material.emission_enabled = true
  material.emission = material.albedo_color
  material.emission_energy_multiplier = .15
  fil.material_override = material
  fil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  root.add_child(fil)
 var light := OmniLight3D.new()
 light.name = "Lueur"
 light.light_color = Color(str(colors[1]))
 light.omni_range = .35
 light.light_specular = 0.
 light.shadow_enabled = false
 root.add_child(light)
 return root

static func _strand(spec: Dictionary, offset: float) -> ArrayMesh:
 var tool := SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 var radius := float(spec.get("rayon",.055))
 var length := float(spec.get("longueur",.14))
 var thickness := float(spec.get("epaisseur",.0015))
 for segment in 32:
  for side in 6:
   for corner: Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
    var t := (segment+corner.x)/32.0
    var angle := t*TAU*.8+offset
    var normal := Vector3(cos(angle),sin(angle),0)
    var center := normal*radius + Vector3(0,0,(t-.5)*length)
    var ring := (side+corner.y)/6.0*TAU
    var taper := sin(PI*t)
    tool.add_vertex(center+(normal*cos(ring)+Vector3.FORWARD*sin(ring))*thickness*taper)
 tool.generate_normals()
 return tool.commit()
