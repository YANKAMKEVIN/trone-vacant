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
			var tint := Color.WHITE * rng.randf_range(0.72, 1.0)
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
	# Parvis au-delà du portail : raccord de terrain réel avant la mer de nuages.
	kit.block(Vector3(12, 0.18, 8), Vector3(0, -0.1, -3.2), "pierre")
	var width := float(s.largeur)
	var height := float(s.hauteur)
	var gap := float(s.passage)
	for side: int in [-1, 1]:
		var x := side * (width + gap) / 4.0
		var size := Vector3((width - gap) / 2.0, height, 1.1)
		kit.block(size, Vector3(x, height / 2, 0), "terre", Vector3.ZERO, true)
		kit.solid(size, Vector3(x, height / 2, 0), "PiedPorte%d" % side)
		kit.block(Vector3(size.x + 0.16, 0.7, 1.3), Vector3(x, 0.35, 0), "pierre", Vector3.ZERO, true)
		kit.block(Vector3(0.16, height - 0.4, 0.2), Vector3(side * (gap / 2 + 0.06), height / 2, 0.63), "bronze")
		# Battants ouverts sur les piédroits : le passage du chapitre reste libre.
		kit.block(Vector3(0.85, 2.9, 0.15), Vector3(side * (gap / 2 + 0.48), 1.48, 0.68), "bois")
		for row in 5:
			var y := 0.5 + row * 0.52
			var centre := Vector3(side * (gap / 2 + 0.48), y, 0.78)
			for direction in [-1, 1]:
				kit.block(Vector3(0.065, 0.47, 0.04), centre,
					"bronze", Vector3(0, 0, direction * 0.65))
	kit.block(Vector3(width + 0.25, 0.65, 1.25), Vector3(0, height, 0), "terre", Vector3.ZERO, true)
	kit.block(Vector3(width + 1.0, 0.16, 2.3), Vector3(0, height + 0.5, 0), "bronze", Vector3(-0.09, 0, 0))
	kit.block(Vector3(width + 0.7, 0.18, 2.1), Vector3(0, height + 0.38, 0), "bois", Vector3(-0.09, 0, 0))
	# Mécanisme sur un piédroit, pas une barre en travers de la sortie.
	var lock := Vector3(width / 2 - 0.45, 1.95, 0.88)
	kit.cylinder(0.52, 0.22, lock, "bronze", Vector3(PI / 2, 0, 0))
	kit.cylinder(0.39, 0.24, lock + Vector3(0, 0, 0.03), "ceramique", Vector3(PI / 2, 0, 0))
	kit.ring(0.32, 0.035, lock + Vector3(0, 0, 0.17), "energie", Vector3(PI / 2, 0, 0))
	kit.block(Vector3(0.09, height - 1.9, 0.09), Vector3(lock.x, (height + 1.9) / 2, 0.82), "energie")
	kit.finish()


static func _gallery(s: Dictionary, parent: Node3D, m: Dictionary) -> void:
	var p: Array = s.position
	var kit := _atelier(parent, "Galerie", m, Vector3(p[0], p[1], p[2]))
	kit.root.rotation_degrees.y = float(s.rotation_deg)
	var width := float(s.largeur)
	var depth := float(s.profondeur)
	var height := float(s.hauteur)
	kit.block(Vector3(width, 0.18, depth), Vector3(0, 0.09, 0), "pierre", Vector3.ZERO, true)
	for x: float in [-width / 2 + 0.2, 0.0, width / 2 - 0.2]:
		for z: float in [-depth / 2 + 0.2, depth / 2 - 0.2]:
			kit.block(Vector3(0.46, 0.85, 0.46), Vector3(x, 0.42, z), "terre", Vector3.ZERO, true)
			kit.block(Vector3(0.19, height - 0.5, 0.19), Vector3(x, height / 2 + 0.25, z), "bois")
			kit.solid(Vector3(0.44, height, 0.44), Vector3(x, height / 2, z), "Pilier")
			for y in [0.85, height - 0.4]:
				kit.block(Vector3(0.26, 0.08, 0.26), Vector3(x, y, z), "bronze")
			kit.beam(Vector3(x, height - 0.7, z), Vector3(x + (0.65 if x <= 0 else -0.65), height - 0.1, z), 0.11, "bronze")
	var roof := KitShapes.thatch_roof(Vector3(width, 1.15, depth), 0.6, 0.12, 0.025, 117)
	kit.put(roof, "chaume", Vector3(0, height, 0))
	for z: float in [-depth / 2 - 0.32, depth / 2 + 0.32]:
		kit.block(Vector3(width + 0.8, 0.12, 0.12), Vector3(0, height, z), "bronze")
	for x: float in [-width / 2, 0, width / 2]:
		kit.beam(Vector3(x, height, depth / 2 + 0.5), Vector3(x, height + 1.15, 0), 0.12, "bronze")
		kit.beam(Vector3(x, height + 1.15, 0), Vector3(x, height, -depth / 2 - 0.5), 0.12, "bronze")
	# Claustra au fond : diagonales découpées, pas une texture opaque plaquée.
	for x in range(-int(width / 0.6), int(width / 0.6)):
		var px := x * 0.3
		if absf(px) > width / 2 - 0.5:
			continue
		for row in 3:
			var y := 0.7 + row * 0.65
			for direction in [-1, 1]:
				kit.beam(Vector3(px - 0.3, y, -depth / 2),
					Vector3(px + 0.3, y + direction * 0.6, -depth / 2), 0.055, "bois")
	kit.block(Vector3(width - 1.0, 0.18, 0.48), Vector3(0, 0.6, -depth / 2 + 0.7), "bois")
	kit.solid(Vector3(width - 1.0, 0.18, 0.48), Vector3(0, 0.6, -depth / 2 + 0.7), "Banc")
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
