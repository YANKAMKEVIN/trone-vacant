class_name EkondoCourtyard
extends RefCounted
## Cour d'armes : architecture originale, terre/bronze/céramique, géométrie réelle.
## Le repère de fabrication a la porte au nord ; la rotation l'aligne sur la sortie du lieu.


static func build(spec: Dictionary, surfaces: Dictionary, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "CourEkondo"
	root.rotation_degrees.y = float(spec.rotation_deg)
	parent.add_child(root)
	var materials := {}
	for key: String in spec.matieres:
		var entry: Dictionary = spec.matieres[key]
		var material := SurfaceMaterial.build(surfaces.get(entry.get("surface", ""), {}),
			str(entry.couleur), float(entry.get("metal", 0)), float(entry.get("rugosite", 0.85)))
		material.albedo_color = Color(str(entry.couleur))
		material.vertex_color_use_as_albedo = true
		if entry.has("emission"):
			material.emission_enabled = true
			material.emission = Color(str(entry.couleur))
			material.emission_energy_multiplier = float(entry.emission)
		materials[key] = material
	_floor(spec.sol, root, materials)
	_gate(spec.porte, root, materials)
	_gallery(spec.galerie, root, materials)
	_walls(spec.enceinte, root, materials)
	EkondoCourtyardDetails.build(spec, root, materials)
	EkondoVegetation.build(spec.vegetation, root, materials.bois,
		SurfaceMaterial.build(surfaces.floor, "886c56"))
	EkondoGrounding.build(spec.raccord_sol, spec.enceinte, spec.vegetation, surfaces, root)
	return root


static func _atelier(parent: Node3D, label: String, materials: Dictionary,
		at := Vector3.ZERO) -> EkondoMesh:
	var root := Node3D.new()
	root.name = label
	root.position = at
	parent.add_child(root)
	return EkondoMesh.new(root, materials)


static func _floor(s: Dictionary, parent: Node3D, m: Dictionary) -> void:
	var kit := _atelier(parent, "Dallage", m)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(s.graine)
	var radius := float(s.rayon)
	var bands := int(s.anneaux)
	for row in bands:
		var inner := float(row) / bands * radius
		var outer := float(row + 1) / bands * radius - float(s.joint)
		var count := maxi(8, int(TAU * outer / float(s.largeur_dalle)))
		for i in count:
			var a := TAU * (float(i) / count + float(row % 2) / count / 2.0)
			var b := a + TAU / count - float(s.joint) / maxf(outer, 1.0)
			var points := [Vector3(sin(a) * inner, 0.012, cos(a) * inner),
				Vector3(sin(b) * inner, 0.012, cos(b) * inner),
				Vector3(sin(a) * outer, 0.012, cos(a) * outer),
				Vector3(sin(b) * outer, 0.012, cos(b) * outer)]
			var tint := Color.WHITE * rng.randf_range(0.86, 1.0)
			tint.a = 1.0
			# Godot : face avant dans le sens horaire, normale éclairée vers le haut.
			for index in [0, 1, 2, 1, 3, 2]:
				var p: Vector3 = points[index]
				st.set_normal(Vector3.UP)
				st.set_color(tint)
				st.set_uv(Vector2(p.x, p.z))
				st.add_vertex(p)
	var mesh := MeshInstance3D.new()
	mesh.name = "DallesJointoyees"
	mesh.mesh = st.commit()
	mesh.material_override = m.dalle
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kit.root.add_child(mesh)
	for r: float in s.filets:
		kit.ring(r, 0.035, Vector3(0, 0.018, 0), "bronze")
	kit.finish()


static func _gate(s: Dictionary, parent: Node3D, m: Dictionary) -> void:
	var p: Array = s.position
	var kit := _atelier(parent, "Porte", m, Vector3(p[0], p[1], p[2]))
	kit.bevel = float(s.biseau)
	kit.block(Vector3(12, 0.18, 10), Vector3(0, -0.1, -4.2), "pierre")
	var w := float(s.largeur)
	var h := float(s.hauteur)
	var gap := float(s.passage)
	var spring := h - 0.65
	var depth := float(s.profondeur)
	for side: int in [-1, 1]:
		var profile := PackedVector2Array([Vector2(side * gap / 2, 0),
			Vector2(side * (w / 2 + 0.24), 0), Vector2(side * w / 2, spring),
			Vector2(side * gap / 2, spring)])
		kit.put(EkondoForms.extrude(profile, depth, float(s.biseau)), "terre", Vector3.ZERO)
		var width := (w - gap) / 2 + 0.24
		var x := side * (gap / 2 + width / 2)
		kit.solid(Vector3(width, spring, depth), Vector3(x, spring / 2, 0), "PiedPorte%d" % side)
		kit.block(Vector3(width + 0.1, 0.65, depth + 0.12), Vector3(x, 0.325, 0), "pierre", Vector3.ZERO, true)
		kit.block(Vector3(0.13, spring, 0.16), Vector3(side * (gap / 2 + 0.07), spring / 2, depth / 2 + 0.02), "bronze")
	var cap := PackedVector2Array([Vector2(-w / 2, spring), Vector2(-gap / 2, spring),
		Vector2(-gap / 2 + 0.25, spring + 0.25), Vector2(gap / 2 - 0.25, spring + 0.25),
		Vector2(gap / 2, spring), Vector2(w / 2, spring), Vector2(w / 2, h), Vector2(-w / 2, h)])
	kit.put(EkondoForms.extrude(cap, depth, 0.07), "terre", Vector3.ZERO)
	var roof := PackedVector2Array([Vector2(-w / 2 - 0.42, h + 0.34),
		Vector2(w / 2 - 0.35, h + 0.57), Vector2(w / 2 + 0.45, h + 0.24),
		Vector2(w / 2 + 0.45, h + 0.39), Vector2(w / 2 - 0.35, h + 0.72),
		Vector2(-w / 2 - 0.42, h + 0.49)])
	kit.put(EkondoForms.extrude(roof, 2.3, 0.025), "bois", Vector3.ZERO)
	var lock := Vector3(w / 2 - 0.45, 1.95, depth / 2 + 0.33)
	kit.cylinder(0.52, 0.22, lock, "bronze", Vector3(PI / 2, 0, 0))
	kit.finish()


static func _gallery(s: Dictionary, parent: Node3D, m: Dictionary) -> void:
	var p: Array = s.position
	var kit := _atelier(parent, "Galerie", m, Vector3(p[0], p[1], p[2]))
	kit.root.rotation_degrees.y = float(s.rotation_deg)
	var w := float(s.largeur)
	var d := float(s.profondeur)
	var h := float(s.hauteur)
	kit.block(Vector3(w, 0.18, d), Vector3(0, 0.09, 0), "pierre", Vector3.ZERO, true)
	for x: float in [-w / 2 + 0.2, 0.0, w / 2 - 0.2]:
		for z: float in [-d / 2 + 0.2, d / 2 - 0.2]:
			var foot := PackedVector2Array([Vector2(-0.33, 0), Vector2(0.33, 0),
				Vector2(0.24, 0.85), Vector2(-0.24, 0.85)])
			kit.put(EkondoForms.extrude(foot, 0.64, 0.06), "terre", Vector3(x, 0, z))
			kit.frustum(0.105, 0.15, h - 0.55, Vector3(x, (h + 0.55) / 2, z), "bois")
			kit.solid(Vector3(0.58, h, 0.58), Vector3(x, h / 2, z), "Pilier")
			for y in [0.85, h - 0.3]:
				kit.ring(0.17, 0.04, Vector3(x, y, z), "bronze")
			for side: int in [-1, 1]:
				var curve := PackedVector3Array([Vector3(x, h - 0.9, z),
					Vector3(x + side * 0.15, h - 0.43, z),
					Vector3(x + side * 0.55, h - 0.13, z), Vector3(x + side * 0.85, h - 0.08, z)])
				kit.put(EkondoForms.tube(curve, 0.11, 0.06, 10), "bois", Vector3.ZERO)
	for z: float in [-d / 2 + 0.2, d / 2 - 0.45]:
		kit.block(Vector3(w + 0.35, 0.24, 0.22), Vector3(0, h - 0.06, z), "bois", Vector3.ZERO, true)
	var roof: Dictionary = s.toit
	for layer in int(roof.couches):
		var inset := layer * 0.1
		var mesh := KitShapes.thatch_roof(Vector3(w - inset, float(roof.hauteur), d - inset),
			float(roof.debord), float(roof.retombe), 0.018, 117 + layer, 22)
		kit.put(mesh, "chaume", Vector3(0, h + layer * 0.055, 0))
	for x: float in [-w / 2 + 0.3, 0.0, w / 2 - 0.3]:
		var points := PackedVector3Array()
		for i in 17:
			var z := lerpf(-d / 2 - float(roof.debord), d / 2 + float(roof.debord), i / 16.0)
			points.append(EkondoForms.roof_point(x, z, w, d, roof) + Vector3.UP * (h + 0.16))
		kit.put(EkondoForms.tube(points, 0.055, 0.055, 8), "bronze", Vector3.ZERO)
	for x in range(-int(w / 0.6), int(w / 0.6)):
		var px := x * 0.3
		if absf(px) > w / 2 - 0.5:
			continue
		for row in 3:
			var y := 0.7 + row * 0.55
			for direction in [-1, 1]:
				kit.beam(Vector3(px - 0.3, y, -d / 2 + 0.15),
					Vector3(px + 0.3, y + direction * 0.5, -d / 2 + 0.15), 0.045, "bois")
	kit.block(Vector3(w - 1.0, 0.18, 0.48), Vector3(0, 0.6, -d / 2 + 0.7), "bois")
	kit.solid(Vector3(w - 1.0, 0.18, 0.48), Vector3(0, 0.6, -d / 2 + 0.7), "Banc")
	kit.finish()


static func _walls(s: Dictionary, parent: Node3D, m: Dictionary) -> void:
	var kit := _atelier(parent, "Enceinte", m)
	var reach := float(s.demi_largeur)
	for side: int in [-1, 1]:
		# Façade de part et d'autre de la porte, sans fermer son passage.
		var span := reach - float(s.demi_porte)
		var x := side * (reach + float(s.demi_porte)) / 2
		kit.block(Vector3(span, 1.05, 0.55), Vector3(x, 0.52, -reach), "pierre", Vector3.ZERO, true)
		kit.solid(Vector3(span, 1.05, 0.55), Vector3(x, 0.52, -reach), "MurFacade%d" % side)
		kit.block(Vector3(span, 0.1, 0.7), Vector3(x, 1.08, -reach), "terre")
		kit.block(Vector3(span, 0.11, 0.12), Vector3(x, 1.55, -reach), "bronze")
		kit.block(Vector3(span, 0.08, 0.12), Vector3(x, 1.16, -reach), "bois")
		kit.block(Vector3(span, 0.065, 0.07), Vector3(x, 0.8, -reach + 0.31), "energie")
		for step in int(span / 0.45):
			var u := side * (float(s.demi_porte) + 0.25 + step * 0.45)
			kit.beam(Vector3(u - 0.17, 1.19, -reach), Vector3(u + 0.17, 1.51, -reach), 0.045, "bois")
			kit.beam(Vector3(u + 0.17, 1.19, -reach), Vector3(u - 0.17, 1.51, -reach), 0.045, "bois")
		# Retours bas : ils n'enferment pas la caméra dans une boîte.
		kit.block(Vector3(0.5, 0.85, reach * 2), Vector3(side * reach, 0.42, 0), "pierre", Vector3.ZERO, true)
		kit.solid(Vector3(0.5, 0.85, reach * 2), Vector3(side * reach, 0.42, 0), "MurLateral%d" % side)
		for z: float in [-reach, -reach / 2, 0, reach / 2]:
			var at := Vector3(side * reach, 0, z)
			kit.block(Vector3(0.65, 1.45, 0.65), at + Vector3.UP * 0.72, "terre", Vector3.ZERO, true)
			kit.block(Vector3(0.8, 0.12, 0.8), at + Vector3.UP * 1.47, "bronze")
		var device := Vector3(side * (reach - 1.1), 0.0, -reach + 0.5)
		kit.cylinder(0.34, 1.05, device + Vector3.UP * 0.53, "ceramique")
		for h in [0.15, 0.75, 1.0]:
			kit.ring(0.37, 0.06, device + Vector3.UP * h, "bronze")
		kit.ring(0.36, 0.025, device + Vector3.UP * 0.82, "energie")
	kit.finish()
