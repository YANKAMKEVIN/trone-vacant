extends RefCounted
## Une révélation subjective de Sika, limitée au tableau du récit ; aucun nouvel asset ni pouvoir.

static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
 if take.place.player.hero != "sika" or not bool(take.place.state.flags.get("deblocage.voie.vision", false)): return
 var spec: Dictionary = phases[0]
 var root: Node3D = take.objects.get(key, {}).get("node")
 if root == null:
  root = Node3D.new()
  root.name = "GlyphesVision"
  take.add_child(root)
  var p: Array = spec.centre
  root.position = Vector3(p[0], take.place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2])
  root.rotation.y = deg_to_rad(float(spec.get("orientation_deg", 0)))
  var materials: Array[ShaderMaterial] = []
  for glyph: Dictionary in spec.glyphes:
   var points := PackedVector3Array()
   for point: Array in glyph.points: points.append(Vector3(point[0], point[1], 0))
   var mesh := MeshInstance3D.new()
   mesh.name = "Glyphe"
   mesh.mesh = FxMeshes.ribbon(points, float(glyph.get("epaisseur", .012)), Vector3(0, 0, 4), false)
   mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   var material := ShaderMaterial.new()
   material.shader = load("res://game/story/performance_glyph.gdshader")
   material.set_shader_parameter("teinte", Color(str(glyph.couleur)))
   material.set_shader_parameter("energie", float(spec.get("energie", 1.8)))
   mesh.material_override = material
   root.add_child(mesh)
   materials.append(material)
  take.objects[key] = {"node":root, "materials":materials}
 var reduced := Settings.values.switch("mouvements_reduits") or take.instant or not take.playing
 var reveal := 1.0 if reduced else smoothstep(float(spec.get("debut", .3)), float(spec.get("plein", 2.4)), at)
 for material: ShaderMaterial in take.objects[key].materials:
  material.set_shader_parameter("revelation", reveal)
