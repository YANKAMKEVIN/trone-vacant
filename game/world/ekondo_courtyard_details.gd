class_name EkondoCourtyardDetails
extends RefCounted
## Habillage modelé : ferrures, gravures, assemblages, lanternes et poteries.
## Les détails restent aux bords ; les lots partagent leurs matières avec l'architecture.


static func build(spec: Dictionary, root: Node3D, materials: Dictionary) -> void:
	_gate(spec.porte, root, materials)
	_gallery(spec.galerie, spec.details, root, materials)
	_footings(spec.details, root, materials)
	var probe := ReflectionProbe.new()
	probe.name = "RefletsBronze"
	probe.position = Vector3(0, 2.5, 0)
	probe.size = Vector3(22, 8, 22)
	probe.max_distance = 28
	probe.intensity = float(spec.details.reflets)
	# Le métal reçoit le reflet, les surfaces mates conservent l'ambiance du ciel.
	probe.ambient_mode = ReflectionProbe.AMBIENT_ENVIRONMENT
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.enable_shadows = false
	probe.add_to_group(RoomReflections.GROUP)
	probe.visible = bool(Graphics.settings().get("reflets", false))
	root.add_child(probe)


static func _kit(root: Node3D, label: String, materials: Dictionary,
		at: Array) -> EkondoMesh:
	var parent := Node3D.new()
	parent.name = label
	parent.position = Vector3(at[0], at[1], at[2])
	root.add_child(parent)
	return EkondoMesh.new(parent, materials)


static func _gate(s: Dictionary, root: Node3D, m: Dictionary) -> void:
	var k := _kit(root, "FerruresPorte", m, s.position)
	var w := float(s.largeur)
	var h := float(s.hauteur)
	var gap := float(s.passage)
	k.root.position.z += (float(s.profondeur) - 1.1) / 2
	# Vantaux entrouverts : bois et gravures suivent la même vraie épaisseur et rotation.
	for side: int in [-1, 1]:
		var leaf := _kit(k.root, "Vantail%d" % side, m, [side * (gap / 2 + 0.53), 0, 0.68])
		leaf.root.rotation.y = side * 0.18
		leaf.block(Vector3(0.85, 2.9, 0.15), Vector3(0, 1.48, 0), "bois", Vector3.ZERO, true)
		for edge: float in [-0.46, 0.46]:
			leaf.block(Vector3(0.055, 2.98, 0.08), Vector3(edge, 1.5, 0.11), "bronze")
		for row in 4:
			var y := 0.43 + row * 0.66
			for inset in [0.0, 0.13]:
				_chevron(leaf, Vector3(0, y, 0.13), 0.36 - inset, "bois_clair")
		for y in [0.13, 0.64, 1.22, 1.84, 2.45, 2.88]:
			for edge in [-0.46, 0.46]:
				leaf.cylinder(0.024, 0.04, Vector3(edge, y + 0.1, 0.17), "bronze", Vector3(PI / 2, 0, 0))
		leaf.finish()
		for row in 3:
			k.block(Vector3(1.7, 0.018, 0.018), Vector3(side * (w + gap) / 4, 0.12 + row * 0.22, 0.662), "joint")
		# Tentures tissées : la tringle et les attaches sont dans le volume.
		var bx := side * (w / 2 - 0.26)
		k.block(Vector3(0.64, 0.045, 0.07), Vector3(bx, h - 0.1, 0.65), "bronze")
		var cloth := WallHangings.place({"id": "Tenture%d" % side,
			"texture": "res://assets/decor/prologue/textures/cour_natte.jpg",
			"position": [bx, h - 1.0, 0.67], "size": [0.52, 1.65], "sway": 0.035})
		k.root.add_child(cloth)
	# Toiture cerclée, ajours, consoles et petite charpente sous l'auvent.
	for z in [-0.95, 1.05]:
		k.beam(Vector3(-w / 2 - 0.42, h + 0.4, z), Vector3(w / 2 - 0.35, h + 0.63, z), 0.13, "bronze")
		k.beam(Vector3(w / 2 - 0.35, h + 0.63, z), Vector3(w / 2 + 0.45, h + 0.3, z), 0.13, "bronze")
	for x in [-2.5, -1.5, 0.0, 1.5, 2.5]:
		k.beam(Vector3(x, h + 0.06, 0.5), Vector3(x + 0.3, h + 0.4, 0.98), 0.075, "bronze")
	# Roue à trois niveaux, boulons et noyau : remplace le grand disque turquoise.
	var hub := Vector3(w / 2 - 0.45, 1.95, 1.04)
	k.cylinder(0.44, 0.12, hub, "joint", Vector3(PI / 2, 0, 0))
	k.ring(0.45, 0.065, hub + Vector3(0, 0, 0.09), "bronze", Vector3(PI / 2, 0, 0))
	k.cylinder(0.22, 0.18, hub + Vector3(0, 0, 0.13), "bronze", Vector3(PI / 2, 0, 0))
	k.ring(0.145, 0.018, hub + Vector3(0, 0, 0.24), "energie", Vector3(PI / 2, 0, 0))
	for i in 8:
		var angle := TAU * i / 8.0
		var delta := Vector3(cos(angle), sin(angle), 0)
		k.cylinder(0.027, 0.045, hub + delta * 0.4 + Vector3(0, 0, 0.15), "bronze", Vector3(PI / 2, 0, 0))
		k.beam(hub + delta * 0.22 + Vector3(0, 0, 0.1),
			hub + delta * 0.34 + Vector3(0, 0, 0.1), 0.035, "bronze")
	# Fourreau de céramique, sections de bronze et attaches visibles.
	var conduit := Vector3(hub.x, 3.45, 0.72)
	k.block(Vector3(0.19, 1.62, 0.18), conduit, "ceramique", Vector3.ZERO, true)
	k.block(Vector3(0.035, 1.56, 0.025), conduit + Vector3(0, 0, 0.105), "energie")
	for y in [2.78, 3.25, 3.83, 4.12]:
		k.block(Vector3(0.25, 0.055, 0.23), Vector3(hub.x, y, 0.72), "bronze")
	k.finish()


static func _chevron(k: EkondoMesh, at: Vector3, size: float, key: String) -> void:
	k.beam(at + Vector3(-size, 0, 0), at + Vector3(0, size, 0), 0.025, key)
	k.beam(at + Vector3(0, size, 0), at + Vector3(size, 0, 0), 0.025, key)


static func _gallery(s: Dictionary, details: Dictionary, root: Node3D, m: Dictionary) -> void:
	var k := _kit(root, "AssemblagesGalerie", m, s.position)
	k.root.rotation_degrees.y = float(s.rotation_deg)
	var w := float(s.largeur)
	var d := float(s.profondeur)
	var h := float(s.hauteur)
	for x: float in [-w / 2 + 0.2, 0.0, w / 2 - 0.2]:
		for z: float in [-d / 2 + 0.2, d / 2 - 0.2]:
			for edge in [-1, 1]:
				k.beam(Vector3(x, h - 0.48, z), Vector3(x + edge * 0.57, h - 0.04, z), 0.085, "bronze")
			for row in 3:
				_chevron(k, Vector3(x, 0.24 + row * 0.18, z + 0.24), 0.15, "bois_clair")
	# Les ligatures suivent la nouvelle courbe du chaume, y compris les croupes.
	var roof: Dictionary = s.toit
	for index in 12:
		var x := lerpf(-w / 2, w / 2, float(index) / 11)
		for side: int in [-1, 1]:
			var points := PackedVector3Array()
			for j in 13:
				var z := side * (d / 2 + float(roof.debord)) * j / 12
				points.append(EkondoForms.roof_point(x, z, w, d, roof) + Vector3.UP * (h + 0.15))
			k.put(EkondoForms.tube(points, 0.018, 0.018, 6), "bois_clair", Vector3.ZERO)
	# Deux lanternes à cage, suspendues aux poutres, sans ombre dynamique supplémentaire.
	for x: float in [-w / 4, w / 4]:
		var at := Vector3(x, h - 0.6, d / 2 - 0.45)
		k.cylinder(0.018, 0.4, at + Vector3.UP * 0.39, "bronze")
		k.frustum(0.12, 0.18, 0.38, at, "lampe")
		for height in [-0.19, -0.02, 0.19]:
			k.ring(0.18 - (height + 0.19) * 0.15, 0.015, at + Vector3.UP * height, "bronze")
		for i in 12:
			var angle := TAU * i / 12
			var v := Vector3(sin(angle), 0, cos(angle))
			k.beam(at + v * 0.18 - Vector3.UP * 0.19,
				at + v * 0.12 + Vector3.UP * 0.19, 0.012, "bronze")
		var light := OmniLight3D.new()
		light.name = "Lanterne"
		light.position = at
		light.light_color = Color(str(details.lampe.couleur))
		light.light_energy = float(details.lampe.energie)
		light.omni_range = float(details.lampe.portee)
		light.shadow_enabled = false
		k.root.add_child(light)
	k.finish()


static func _footings(details: Dictionary, root: Node3D, m: Dictionary) -> void:
	var k := _kit(root, "PoteriesEtAppuis", m, [0, 0, 0])
	for p: Array in details.poteries:
		var at := Vector3(p[0], 0.29, p[1])
		k.frustum(0.24, 0.17, 0.55, at, "ceramique")
		k.solid(Vector3(0.48, 0.55, 0.48), at, "Poterie")
		k.ring(0.26, 0.04, at + Vector3.UP * 0.28, "bronze")
		k.ring(0.22, 0.02, at - Vector3.UP * 0.1, "bronze")
	# Petits blocs au pied de la galerie : raccord au sol, sans semis dans le duel.
	for i in 16:
		var x := -9.1 + (i % 4) * 0.36
		var z := -5.2 + floorf(float(i) / 4) * 0.7
		k.block(Vector3(0.2, 0.075, 0.15), Vector3(x, 0.035, z), "pierre", Vector3(0, i * 0.8, 0), true)
	k.finish()
